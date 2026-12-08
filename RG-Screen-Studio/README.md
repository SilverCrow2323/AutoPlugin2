# RG Screen Studio

A Linux desktop companion for mirroring Android handhelds (especially Anbernic RG Cube) with scrcpy.

RG Screen Studio adds a graphical workflow around ADB + scrcpy:
- detect connected Android devices;
- capture a fresh device screenshot;
- select the exact gameplay area with the mouse;
- lock the crop to 4:3, 16:9, 1:1, original, or free aspect;
- save named per-game profiles locally;
- launch scrcpy with a native device-side crop and high-quality streaming settings;
- stop the mirror from the application.

The application does not modify Android, install an APK, or alter AutoPlugin2. It lives in its own directory in this repository as a separate desktop project.

## Requirements

- Linux (developed for MX Linux / Debian-family desktops)
- Python 3.10+
- Tkinter
- ADB (Android platform-tools)
- scrcpy 2.0+ (scrcpy 3.x/5.x recommended)
- Pillow

On Debian / MX Linux:

```bash
sudo apt install adb scrcpy python3-tk python3-pil
```

If Pillow is not available as a system package in your environment:

```bash
python3 -m pip install --user Pillow
```

Enable USB debugging on the RG Cube, connect it by USB, accept the RSA prompt on the handheld, then run:

```bash
python3 rg_screen_studio.py
```

## Workflow

1. Connect the RG Cube and press **Refresh device**.
2. Press **Capture screen**. The app obtains a PNG screenshot through ADB.
3. Choose a ratio and drag over the gameplay area. The crop is represented in source-screen pixels, not desktop-window pixels.
4. Enter a profile name (for example, *Xenoblade Chronicles*), then save it.
5. Press **Start mirror**. The selected crop is passed to scrcpy using `--crop=W:H:X:Y`, so scrcpy streams only that region instead of asking the desktop to scale or mask the full screen.
6. Reopen the profile later to restore the same crop.

## Quality presets

- **Quality**: source resolution, 60 FPS cap, 32 Mbps, H.265.
- **Balanced**: source resolution, 60 FPS cap, 16 Mbps, H.264.
- **Low latency**: source resolution, 60 FPS cap, 16 Mbps, H.264.

The exact result depends on the RG Cube's Android encoder, USB connection, scrcpy build, and desktop decoder. H.265 can improve compression efficiency, while H.264 is a sensible compatibility/latency fallback. The app does not upscale the captured source.

## Crop behavior

The crop is applied by scrcpy before the stream is sent to the PC. This is the important distinction from simply resizing the scrcpy window: unwanted UI areas are not included in the mirrored video.

- **4:3 / 16:9 / 1:1**: dragging keeps the selected rectangle at that ratio.
- **Original**: uses the full screenshot.
- **Free**: allows any rectangle.
- The crop is clamped to the screenshot bounds and aligned to even pixel dimensions.

Changing the ratio after drawing recenters a crop of the largest possible size. Dragging a new rectangle replaces it.

## Known MVP limitations

- The app currently supports one selected ADB device at a time.
- The screenshot is a still frame; crop selection is manual and should be made while the game is showing the target display.
- Some games render gameplay inside a changing UI or letterboxed viewport. Save separate profiles when their framing differs.
- Audio forwarding and advanced scrcpy controls are not exposed in the first MVP.
- If the game changes orientation or Android display resolution, capture a new screenshot and adjust the profile.

## Project structure

- `rg_screen_studio.py` — desktop GUI and scrcpy controller
- `requirements.txt` — Python dependency
- `run.sh` — convenience launcher
- `ROADMAP.md` — implementation milestones

## Safety

The app only invokes `adb` and `scrcpy` commands. It does not run shell commands assembled from profile names, and it stores profiles under the user's XDG configuration directory.
