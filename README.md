# Omarchy Shader Screensavers — Aether · Prism · Eclipse

![Aether, Prism, and Eclipse live theme morph](docs/preview.gif)

Three native, theme-reactive Qt 6 GLSL shader screensavers crafted for Omarchy—**Aether** (3D-layered folded obsidian & liquid-gold optical silk waves), **Prism** (continuously rotating faceted obsidian crystal octahedron), and **Eclipse** (celestial syzygy sphere with polar harmonic coronal silk).

Every screensaver adapts live to your active Omarchy theme across both dark themes (velvety obsidian & molten light) and light themes (warm archival cotton paper, velvety sumi-ink forms, and razor-fine Prussian-cobalt drafted contours), renders at native HiDPI resolution, and includes a **1:1 ~59 FPS pure-CPU fallback** for GPU-less setups.

## Install on Omarchy `4.6` Stable (Recommended Bundle)

Includes automatic idle triggering (`Service.qml`, respecting your `~/.config/omarchy/shell.json` idle timer, stay-awake, and fullscreen/media inhibitors) plus a Wayland `IdleInhibitor` so the built-in Rust screensaver never interrupts while open:

```bash
omarchy plugin add https://github.com/aristotelianay/omarchy-shader-screensavers --enable
omarchy restart shell
```

### Pick & Control Anytime
- Launch / dismiss manually: `omarchy-shell shell toggle aristotelianay.shader-trio "{}"`
- Pick screensaver while open: **`1`** Aether · **`2`** Prism · **`3`** Eclipse
- Toggle 3-up tri-view: **`S`**
- Toggle 59 FPS pure-CPU fallback: **`F`**
- Dismiss: any other key or smooth mouse movement (`Esc` immediately)

## Install on Omarchy `edge` (Native `Screensaver.qml` Individual Repos)

On Omarchy `edge`, install any screensaver individually via the native screensaver picker (**Style → Screensaver**):

- **Aether:** `omarchy screensaver install https://github.com/aristotelianay/omarchy-aether-screensaver`
- **Prism:** `omarchy screensaver install https://github.com/aristotelianay/omarchy-prism-screensaver`
- **Eclipse:** `omarchy screensaver install https://github.com/aristotelianay/omarchy-eclipse-screensaver`

Switch anytime with `omarchy screensaver set aether` / `prism` / `eclipse` and preview with `omarchy launch screensaver force`.
