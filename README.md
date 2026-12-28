# Omarchy Shader Screensavers

Five native Qt 6 GLSL shader screensavers for **Omarchy** in one repository — **Aether**, **Prism**, **Eclipse**, **Topograph**, and **Monolith**.

![Omarchy Shader Screensavers Preview](docs/preview.gif)

Every scene reads your active Omarchy theme live: velvety obsidian and molten light in dark themes, warm archival cotton paper, sumi-ink, and drafted cobalt contours in light themes. Zero video loops — pure analytical shaders at native HiDPI 60fps, plus a 1:1 59fps pure-CPU fallback for GPU-less machines.

## The Five Screensavers

1. **Aether** — 3D-layered folded obsidian & liquid-gold optical silk waves (sumi-ink folds & cobalt contours in light themes)
2. **Prism** — Continuously rotating 3D faceted obsidian octahedron (sculpted sumi-ink facets & drafted diamond echo in light themes)
3. **Eclipse** — Celestial syzygy solar corona with polar harmonic radiance
4. **Topograph** — Elevation contour cartography
5. **Monolith** — Fluted architectural glass refraction

---

## Install on Omarchy `4.6` Stable (Plugin — All 5 Bundled)

```bash
omarchy plugin add https://github.com/aristotelianay/omarchy-shader-screensavers --enable
omarchy restart shell
```

- Automatically triggers on your configured Omarchy idle timer (`Service.qml`) and suppresses the stock terminal screensaver while active.
- Dismisses immediately when the screen locks or unlocks.
- **Live controls** while active:
  - `1`–`5`: Switch between **Aether**, **Prism**, **Eclipse**, **Topograph**, and **Monolith** (persisted as your default)
  - `S`: 5-up live showcase
  - `F`: Toggle 1:1 59fps pure-CPU fallback
  - `Esc` / click / mouse move: Dismiss

---

## Install on Omarchy `edge` (Native `Screensaver.qml`)

### Option A — Single All-in-One Showcase (Cycles All 5 Automatically)

```bash
omarchy screensaver install https://github.com/aristotelianay/omarchy-shader-screensavers
```

Installs the root `Screensaver.qml` as `shader-screensavers` and smoothly dissolves through all 5 shaders every 45 seconds.

### Option B — Install All 5 Individually in `Style → Screensaver`

```bash
curl -fsSL https://raw.githubusercontent.com/aristotelianay/omarchy-shader-screensavers/main/install-edge.sh | bash
```

Installs `aether`, `prism`, `eclipse`, `topograph`, and `monolith` as separate native scenes in `~/.config/omarchy/screensavers/` so you can pick any individual scene from **Style → Screensaver** or via CLI:

```bash
omarchy screensaver set aether     # or: prism, eclipse, topograph, monolith
```

---

## Repository Layout

- `manifest.json`, `Overlay.qml`, `Service.qml`, `ShaderScene.qml`, `Cpu*.qml`, `shaders/*.frag.qsb` — Omarchy `4.6` stable shell plugin (GPU + 59fps CPU fallback)
- `Screensaver.qml` — Omarchy `edge` root entry point (cycles all 5 shaders)
- `screensavers/{aether,prism,eclipse,topograph,monolith}/` — Individual Omarchy `edge` `Screensaver.qml` + `.frag` shader pairs
- `install-edge.sh` — Installs all 5 individual `edge` scenes into `~/.config/omarchy/screensavers/`
