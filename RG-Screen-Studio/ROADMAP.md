# RG Screen Studio — Roadmap

## Milestone 1 — Functional desktop MVP
- [x] ADB device discovery and screenshot capture
- [x] Interactive crop selection
- [x] 4:3, 16:9, 1:1, original and free crop modes
- [x] Per-game local profiles
- [x] Native scrcpy crop launch
- [x] Quality / balanced / low-latency presets
- [ ] Validate on physical RG Cube + MX Linux

## Milestone 2 — Better crop workflow
- [ ] Zoomable crop editor and numeric X/Y/W/H controls
- [ ] Preview of the exact crop before launch
- [ ] Optional automatic detection of black bars / letterboxing
- [ ] Profile import/export

## Milestone 3 — Gaming workflow
- [ ] Detect foreground Android package and suggest a profile
- [ ] Hotkeys to switch saved crop profiles
- [ ] Remember last-used profile per device/game
- [ ] Optional borderless/fullscreen mirror window

## Milestone 4 — Quality and diagnostics
- [ ] Show scrcpy version, ADB state, encoder list and device resolution
- [ ] Optional codec/encoder compatibility test
- [ ] Live FPS / bitrate diagnostics
- [ ] Audio forwarding and recording controls

## Design constraints
- Keep the project independent from AutoPlugin2 runtime and Vita code.
- Prefer scrcpy's native crop pipeline over desktop-side post-processing.
- Never stretch gameplay to force an aspect ratio.
- Keep profiles local to the PC; no app or root changes on the RG Cube.
