# Shader Trio — Omarchy Overlay Plugin

Three theme-reactive Qt 6 GLSL shader screensavers (`TOPOGRAPH`, `MONOLITH`, `ECLIPSE`) packaged as a single fullscreen `omarchy-shell` overlay plugin, complete with bespoke dark/light editions and a 1:1 59 FPS pure-CPU fallback.

## Install

```bash
omarchy plugin add https://github.com/aristotelianay/omarchy-shader-screensavers --enable
```

## Scenes

- **TOPOGRAPH** (`1`) — Procedural quintic-Perlin elevation contours with directional light-theme hill-shading
- **MONOLITH** (`2`) — Architectural fluted-glass optical refraction across cylindrical vertical ribs
- **ECLIPSE** (`3`) — Orbital solar corona with branch-cut-free polar harmonics and Bauhaus light edition

## Controls

- `1` / `2` / `3` — Switch active scene
- `S` — Toggle 3-column triptych view
- `F` — Toggle 1:1 59 FPS pure-CPU fallback (zero shaders required)
- `Esc` / `Space` / `Enter` / Click — Dismiss overlay

## Standalone `Screensaver.qml` Packages (Omarchy `edge`)

- [omarchy-topograph-screensaver](https://github.com/aristotelianay/omarchy-topograph-screensaver)
- [omarchy-monolith-screensaver](https://github.com/aristotelianay/omarchy-monolith-screensaver)
- [omarchy-eclipse-screensaver](https://github.com/aristotelianay/omarchy-eclipse-screensaver)
