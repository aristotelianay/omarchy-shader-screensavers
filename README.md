# Omarchy Shader Screensavers — Five-Pack Collection

![Aether, Prism, Eclipse, Topograph, and Monolith live theme morph](docs/preview.gif)

Five native, theme-reactive Qt 6 GLSL shader screensavers crafted for Omarchy:

1. **Aether** — 3D-layered folded obsidian & liquid-gold optical silk waves
2. **Prism** — Continuously rotating 3D faceted obsidian crystal octahedron
3. **Eclipse** — Celestial syzygy sphere with polar harmonic coronal silk
4. **Topograph** — Flowing elevation contour cartography & relief lines
5. **Monolith** — Fluted architectural glass refraction over luminous chambers

Every screensaver adapts live to your active Omarchy theme across both dark themes (velvety obsidian & molten light) and light themes (warm archival cotton paper, velvety sumi-ink forms, and drafted Prussian-cobalt contours), renders at native HiDPI 60fps, and includes a **1:1 ~59 FPS pure-CPU fallback** for GPU-less setups.

## Install on Omarchy `4.6` Stable (Recommended 5-Pack Bundle)

Includes automatic idle triggering (`Service.qml`, respecting your `~/.config/omarchy/shell.json` idle timer, stay-awake, and fullscreen/media inhibitors) plus a Wayland `IdleInhibitor` so the built-in Rust screensaver never interrupts while open:

```bash
omarchy plugin add https://github.com/aristotelianay/omarchy-shader-screensavers --enable
omarchy restart shell
```

### Pick & Control Anytime
- Launch / dismiss manually: `omarchy-shell shell toggle aristotelianay.shader-trio "{}"`
- Pick screensaver while open: **`1`** Aether · **`2`** Prism · **`3`** Eclipse · **`4`** Topograph · **`5`** Monolith
- Toggle 5-up showcase: **`S`**
- Toggle 59 FPS pure-CPU fallback: **`F`**
- Dismiss: `Esc` / `Space` / `Enter` or smooth mouse movement

## Install on Omarchy `edge` (Native `Screensaver.qml` Individual Repos)

On Omarchy `edge`, install any screensaver individually via the native screensaver picker (**Style → Screensaver**):

- **Aether:** `omarchy screensaver install https://github.com/aristotelianay/omarchy-aether-screensaver`
- **Prism:** `omarchy screensaver install https://github.com/aristotelianay/omarchy-prism-screensaver`
- **Eclipse:** `omarchy screensaver install https://github.com/aristotelianay/omarchy-eclipse-screensaver`
- **Topograph:** `omarchy screensaver install https://github.com/aristotelianay/omarchy-topograph-screensaver`
- **Monolith:** `omarchy screensaver install https://github.com/aristotelianay/omarchy-monolith-screensaver`

Switch anytime with `omarchy screensaver set <name>` and preview with `omarchy launch screensaver force`.
