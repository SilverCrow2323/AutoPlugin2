#!/usr/bin/env python3
"""RG Screen Studio — scrcpy crop/profile launcher for Linux."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import tkinter as tk
from tkinter import ttk, messagebox
from pathlib import Path
from typing import Optional

try:
    from PIL import Image, ImageTk
except ImportError:
    raise SystemExit("Pillow is required. Install it with: sudo apt install python3-pil")

APP_DIR = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")) / "rg-screen-studio"
PROFILE_FILE = APP_DIR / "profiles.json"
RATIOS = {"Original": None, "4:3": 4 / 3, "16:9": 16 / 9, "1:1": 1.0, "Free": -1}
QUALITY = {
    "Quality (H.265 · 32 Mbps)": ("h265", "32M"),
    "Balanced (H.264 · 16 Mbps)": ("h264", "16M"),
    "Low latency (H.264 · 16 Mbps)": ("h264", "16M"),
}


def command_output(args: list[str], timeout: int = 12) -> str:
    result = subprocess.run(args, check=True, stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, timeout=timeout)
    return result.stdout.decode("utf-8", "replace").strip()


class RGScreenStudio:
    def __init__(self, root: tk.Tk):
        self.root = root
        self.root.title("RG Screen Studio")
        self.root.geometry("1120x780")
        self.root.minsize(850, 620)
        self.root.configure(bg="#11151d")
        self.device = tk.StringVar()
        self.status = tk.StringVar(value="Connect the RG Cube by USB, then refresh devices.")
        self.ratio = tk.StringVar(value="16:9")
        self.quality = tk.StringVar(value="Quality (H.265 · 32 Mbps)")
        self.profile_name = tk.StringVar()
        self.max_fps = tk.IntVar(value=60)
        self.image: Optional[Image.Image] = None
        self.tk_image = None
        self.canvas_image_id = None
        self.canvas_scale = 1.0
        self.canvas_offset = (0, 0)
        self.crop = None  # source pixels: (x, y, w, h)
        self.drag_start = None
        self.rect_id = None
        self.scrcpy_process: Optional[subprocess.Popen] = None
        self.profiles = self.load_profiles()
        self.build_ui()
        self.refresh_devices()
        self.root.protocol("WM_DELETE_WINDOW", self.on_close)
        self.root.after(500, self.poll_process)

    def load_profiles(self):
        try:
            return json.loads(PROFILE_FILE.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            return {}

    def save_profiles(self):
        APP_DIR.mkdir(parents=True, exist_ok=True)
        PROFILE_FILE.write_text(json.dumps(self.profiles, indent=2, ensure_ascii=False), encoding="utf-8")

    def build_ui(self):
        style = ttk.Style()
        style.theme_use("clam")
        style.configure("TFrame", background="#11151d")
        style.configure("TLabel", background="#11151d", foreground="#e7edf7")
        style.configure("Header.TLabel", font=("DejaVu Sans", 18, "bold"), foreground="#ffffff")
        style.configure("Sub.TLabel", foreground="#9aa8bb")
        style.configure("TButton", padding=7)
        style.configure("TCombobox", padding=5)
        outer = ttk.Frame(self.root, padding=16)
        outer.pack(fill="both", expand=True)
        ttk.Label(outer, text="RG SCREEN STUDIO", style="Header.TLabel").pack(anchor="w")
        ttk.Label(outer, text="ADB + scrcpy · crop editor · per-game profiles", style="Sub.TLabel").pack(anchor="w", pady=(2, 12))

        top = ttk.Frame(outer)
        top.pack(fill="x", pady=(0, 10))
        ttk.Label(top, text="Device").pack(side="left")
        self.device_combo = ttk.Combobox(top, textvariable=self.device, state="readonly", width=34)
        self.device_combo.pack(side="left", padx=8)
        ttk.Button(top, text="Refresh device", command=self.refresh_devices).pack(side="left")
        ttk.Button(top, text="Capture screen", command=self.capture_screen).pack(side="left", padx=8)
        ttk.Label(top, textvariable=self.status, style="Sub.TLabel").pack(side="left", padx=12)

        body = ttk.Frame(outer)
        body.pack(fill="both", expand=True)
        left = ttk.Frame(body)
        left.pack(side="left", fill="both", expand=True)
        right = ttk.Frame(body, padding=(16, 0, 0, 0), width=270)
        right.pack(side="right", fill="y")
        right.pack_propagate(False)

        self.canvas = tk.Canvas(left, bg="#080b10", highlightthickness=1, highlightbackground="#303a49")
        self.canvas.pack(fill="both", expand=True)
        self.canvas.bind("<Configure>", lambda _e: self.redraw())
        self.canvas.bind("<ButtonPress-1>", self.begin_crop)
        self.canvas.bind("<B1-Motion>", self.update_crop)
        self.canvas.bind("<ButtonRelease-1>", self.end_crop)

        ttk.Label(right, text="DISPLAY FORMAT", font=("DejaVu Sans", 10, "bold")).pack(anchor="w", pady=(0, 6))
        self.ratio_combo = ttk.Combobox(right, textvariable=self.ratio, values=list(RATIOS), state="readonly")
        self.ratio_combo.pack(fill="x")
        self.ratio_combo.bind("<<ComboboxSelected>>", self.change_ratio)
        ttk.Label(right, text="Drag on the screenshot to select the exact gameplay area.", style="Sub.TLabel", wraplength=245).pack(anchor="w", pady=(6, 14))

        ttk.Separator(right).pack(fill="x", pady=8)
        ttk.Label(right, text="GAME PROFILE", font=("DejaVu Sans", 10, "bold")).pack(anchor="w")
        ttk.Label(right, text="Game / profile name").pack(anchor="w", pady=(8, 3))
        ttk.Entry(right, textvariable=self.profile_name).pack(fill="x")
        ttk.Button(right, text="Save current profile", command=self.save_profile).pack(fill="x", pady=(6, 4))
        self.profile_combo = ttk.Combobox(right, values=sorted(self.profiles), state="readonly")
        self.profile_combo.pack(fill="x", pady=3)
        ttk.Button(right, text="Load selected profile", command=self.load_profile).pack(fill="x")

        ttk.Separator(right).pack(fill="x", pady=12)
        ttk.Label(right, text="STREAM QUALITY", font=("DejaVu Sans", 10, "bold")).pack(anchor="w")
        self.quality_combo = ttk.Combobox(right, textvariable=self.quality, values=list(QUALITY), state="readonly")
        self.quality_combo.pack(fill="x", pady=(7, 5))
        ttk.Label(right, text="FPS limit").pack(anchor="w")
        ttk.Spinbox(right, from_=30, to=120, increment=30, textvariable=self.max_fps, width=8).pack(anchor="w", pady=3)
        ttk.Label(right, text="Quality preset uses full source resolution; scrcpy crops before streaming.", style="Sub.TLabel", wraplength=245).pack(anchor="w", pady=(5, 10))

        ttk.Button(right, text="▶  START MIRROR", command=self.start_mirror).pack(fill="x", pady=(8, 5))
        ttk.Button(right, text="■  STOP MIRROR", command=self.stop_mirror).pack(fill="x")
        ttk.Label(right, text="The crop is applied by scrcpy on the device stream. No stretching.", style="Sub.TLabel", wraplength=245).pack(anchor="w", pady=(12, 0))

        footer = ttk.Frame(outer)
        footer.pack(fill="x", pady=(10, 0))
        ttk.Label(footer, text="Tip: capture while the game is open, then save one profile per game.", style="Sub.TLabel").pack(side="left")

    def adb(self, *args, timeout=15):
        serial = self.device.get().strip()
        cmd = ["adb"]
        if serial:
            cmd += ["-s", serial]
        return command_output(cmd + list(args), timeout=timeout)

    def refresh_devices(self):
        if not shutil.which("adb"):
            self.status.set("ADB not found — install android-platform-tools.")
            return
        try:
            lines = command_output(["adb", "devices"], timeout=8).splitlines()[1:]
            devices = [line.split()[0] for line in lines if line.strip().endswith("device") and len(line.split()) >= 2]
            self.device_combo["values"] = devices
            if devices:
                if self.device.get() not in devices:
                    self.device.set(devices[0])
                self.status.set(f"{len(devices)} device(s) ready.")
            else:
                self.device.set("")
                self.status.set("No authorized device. Check USB debugging and the RSA prompt.")
        except Exception as exc:
            self.status.set(f"ADB error: {exc}")

    def capture_screen(self):
        if not self.device.get():
            self.refresh_devices()
        if not self.device.get():
            messagebox.showwarning("No device", "Connect and authorize the RG Cube first.")
            return
        try:
            serial = self.device.get()
            result = subprocess.run(["adb", "-s", serial, "exec-out", "screencap", "-p"],
                                    check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=20)
            from io import BytesIO
            self.image = Image.open(BytesIO(result.stdout)).convert("RGB")
            w, h = self.image.size
            self.crop = self.default_crop()
            self.status.set(f"Captured {w} × {h}. Drag to frame gameplay.")
            self.redraw()
        except Exception as exc:
            messagebox.showerror("Capture failed", str(exc))

    def default_crop(self):
        if self.image is None:
            return None
        ratio = RATIOS.get(self.ratio.get())
        w, h = self.image.size
        if ratio is None or ratio == -1:
            return (0, 0, w, h)
        if w / h > ratio:
            ch, cw = h, int(h * ratio)
        else:
            cw, ch = w, int(w / ratio)
        return ((w - cw) // 2, (h - ch) // 2, cw, ch)

    def change_ratio(self, _event=None):
        if self.image:
            self.crop = self.default_crop()
            self.redraw()

    def redraw(self):
        self.canvas.delete("all")
        if self.image is None:
            self.canvas.create_text(350, 240, text="Capture the RG Cube screen to begin",
                                    fill="#8492a6", font=("DejaVu Sans", 15))
            return
        cw, ch = max(1, self.canvas.winfo_width()), max(1, self.canvas.winfo_height())
        iw, ih = self.image.size
        self.canvas_scale = min((cw - 24) / iw, (ch - 24) / ih)
        dw, dh = int(iw * self.canvas_scale), int(ih * self.canvas_scale)
        ox, oy = (cw - dw) // 2, (ch - dh) // 2
        self.canvas_offset = (ox, oy)
        preview = self.image.resize((dw, dh), Image.Resampling.LANCZOS)
        self.tk_image = ImageTk.PhotoImage(preview)
        self.canvas.create_image(ox, oy, image=self.tk_image, anchor="nw")
        self.canvas.create_rectangle(ox, oy, ox + dw, oy + dh, outline="#607086")
        if self.crop:
            x, y, w, h = self.crop
            x1, y1 = ox + x * self.canvas_scale, oy + y * self.canvas_scale
            x2, y2 = ox + (x + w) * self.canvas_scale, oy + (y + h) * self.canvas_scale
            self.canvas.create_rectangle(ox, oy, ox + dw, oy + dh, fill="#000000", stipple="gray50", outline="")
            self.canvas.create_rectangle(x1, y1, x2, y2, outline="#66e0a3", width=2)
            self.canvas.create_text(x1 + 8, y1 + 8, anchor="nw",
                                    text=f"{w} × {h}  ({w/h:.3f}:1)", fill="#ffffff",
                                    font=("DejaVu Sans", 9, "bold"))
            # Repaint the selected region without the dim overlay.
            selected = self.image.crop((x, y, x + w, y + h)).resize((max(1, int(w*self.canvas_scale)), max(1, int(h*self.canvas_scale))), Image.Resampling.LANCZOS)
            selected_tk = ImageTk.PhotoImage(selected)
            self._selected_tk = selected_tk
            self.canvas.create_image(x1, y1, image=selected_tk, anchor="nw")
            self.canvas.create_rectangle(x1, y1, x2, y2, outline="#66e0a3", width=2)
            self.canvas.create_text(x1 + 8, y1 + 8, anchor="nw",
                                    text=f"{w} × {h}", fill="#ffffff",
                                    font=("DejaVu Sans", 9, "bold"))

    def canvas_to_source(self, x, y):
        ox, oy = self.canvas_offset
        iw, ih = self.image.size
        sx = max(0, min(iw, int((x - ox) / self.canvas_scale)))
        sy = max(0, min(ih, int((y - oy) / self.canvas_scale)))
        return sx, sy

    def begin_crop(self, event):
        if not self.image:
            return
        x, y = self.canvas_to_source(event.x, event.y)
        self.drag_start = (x, y)

    def update_crop(self, event):
        if not self.image or not self.drag_start:
            return
        x0, y0 = self.drag_start
        x1, y1 = self.canvas_to_source(event.x, event.y)
        dx, dy = abs(x1-x0), abs(y1-y0)
        ratio = RATIOS.get(self.ratio.get())
        if ratio and ratio > 0:
            if dx / max(1, dy) > ratio:
                dy = int(dx / ratio)
            else:
                dx = int(dy * ratio)
        sx = 1 if x1 >= x0 else -1
        sy = 1 if y1 >= y0 else -1
        left = x0 if sx > 0 else x0 - dx
        top = y0 if sy > 0 else y0 - dy
        iw, ih = self.image.size
        left = max(0, min(iw-2, left))
        top = max(0, min(ih-2, top))
        dx, dy = min(dx, iw-left), min(dy, ih-top)
        if ratio and ratio > 0:
            if dx / max(1, dy) > ratio:
                dx = int(dy * ratio)
            else:
                dy = int(dx / ratio)
        if dx >= 2 and dy >= 2:
            self.crop = (left, top, dx, dy)
            self.redraw()

    def end_crop(self, _event):
        self.drag_start = None

    def save_profile(self):
        name = self.profile_name.get().strip()
        if not name or not self.crop:
            messagebox.showinfo("Profile", "Enter a profile name and capture/select a crop first.")
            return
        self.profiles[name] = {"device": self.device.get(), "ratio": self.ratio.get(), "crop": list(self.crop)}
        self.save_profiles()
        self.profile_combo["values"] = sorted(self.profiles)
        self.profile_combo.set(name)
        self.status.set(f"Saved profile: {name}")

    def load_profile(self):
        name = self.profile_combo.get()
        data = self.profiles.get(name)
        if not data:
            return
        self.profile_name.set(name)
        self.ratio.set(data.get("ratio", "Free"))
        crop = data.get("crop")
        if crop and len(crop) == 4:
            self.crop = tuple(int(v) for v in crop)
            if self.image:
                self.crop = self.clamp_crop(self.crop)
                self.redraw()
        self.status.set(f"Loaded profile: {name}. Capture the screen if no preview is visible.")

    def clamp_crop(self, crop):
        iw, ih = self.image.size
        x, y, w, h = crop
        x, y = max(0, min(iw-2, x)), max(0, min(ih-2, y))
        w, h = max(2, min(iw-x, w)), max(2, min(ih-y, h))
        return (x, y, w, h)

    def start_mirror(self):
        if not shutil.which("scrcpy"):
            messagebox.showerror("scrcpy missing", "Install scrcpy from your distribution package manager.")
            return
        if not self.device.get():
            self.refresh_devices()
        if not self.device.get():
            messagebox.showwarning("No device", "Connect and authorize the RG Cube first.")
            return
        if not self.crop:
            if not self.image:
                self.capture_screen()
            if not self.crop:
                return
        if self.scrcpy_process and self.scrcpy_process.poll() is None:
            messagebox.showinfo("Already running", "Stop the current mirror before starting another.")
            return
        x, y, w, h = self.clamp_crop(self.crop)
        # Video encoder dimensions generally require even alignment.
        x, y, w, h = x - (x % 2), y - (y % 2), w - (w % 2), h - (h % 2)
        codec, bitrate = QUALITY.get(self.quality.get(), ("h265", "32M"))
        title = f"RG Screen Studio — {self.profile_name.get().strip() or 'RG Cube'}"
        args = ["scrcpy", "--serial", self.device.get(), f"--crop={w}:{h}:{x}:{y}",
                "--max-size=0", f"--max-fps={int(self.max_fps.get())}",
                f"--video-bit-rate={bitrate}", f"--video-codec={codec}",
                f"--window-title={title}"]
        try:
            self.scrcpy_process = subprocess.Popen(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, text=True)
            self.status.set(f"Launching {codec.upper()} · {bitrate} · {w}×{h} crop.")
        except Exception as exc:
            messagebox.showerror("Could not start scrcpy", str(exc))

    def stop_mirror(self):
        if self.scrcpy_process and self.scrcpy_process.poll() is None:
            self.scrcpy_process.terminate()
            try:
                self.scrcpy_process.wait(timeout=3)
            except subprocess.TimeoutExpired:
                self.scrcpy_process.kill()
        self.scrcpy_process = None
        self.status.set("Mirror stopped.")

    def poll_process(self):
        if self.scrcpy_process and self.scrcpy_process.poll() is not None:
            code = self.scrcpy_process.returncode
            self.scrcpy_process = None
            self.status.set(f"scrcpy closed (exit {code}).")
        self.root.after(700, self.poll_process)

    def on_close(self):
        self.stop_mirror()
        self.root.destroy()


def main():
    if not shutil.which("adb") or not shutil.which("scrcpy"):
        missing = [name for name in ("adb", "scrcpy") if not shutil.which(name)]
        print("Missing dependencies:", ", ".join(missing))
        print("Install with: sudo apt install adb scrcpy python3-tk python3-pil")
    root = tk.Tk()
    RGScreenStudio(root)
    root.mainloop()


if __name__ == "__main__":
    main()
