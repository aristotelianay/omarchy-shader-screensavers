# Shader Trio — Omarchy Screensavers (`TOPOGRAPH` · `MONOLITH` · `ECLIPSE`)

![Shader Trio — TOPOGRAPH, MONOLITH, ECLIPSE](docs/preview.gif)


Three theme-reactive Qt 6 GLSL shader screensavers that adapt automatically to every Omarchy dark and light theme — plus a 1:1 59 FPS pure-CPU fallback when there is no GPU.

Compatible with **both Omarchy `4.6` (`stable`)** and **Omarchy `edge` (`Screensaver.qml`)**.

---

## Omarchy `4.6` (`stable`) — Fullscreen Overlay Plugin

Install and enable all three screensavers as one plugin:
```bash
omarchy plugin add https://github.com/aristotelianay/omarchy-shader-screensavers --enable
```

### Launch & Pick a Screensaver
Toggle anytime from a terminal:
```bash
omarchy-shell shell toggle aristotelianay.shader-trio "{}"
```

While open, pick which screensaver is shown:
- `1` — **Topograph** (procedural elevation contours & Swiss light-mode hill-shading)
- `2` — **Monolith** (fluted architectural glass & Tadao Ando sunlit gallery light edition)
- `3` — **Eclipse** (orbital solar corona & Bauhaus sumi-ink light edition)
- `S` — **Tri-view** (all three side by side)
- `F` — **Toggle 1:1 59 FPS pure-CPU fallback** (zero shaders required)
- `Esc` / `Space` / `Enter` / Click — Dismiss

*(The corner clock follows your Omarchy bar clock format / system locale automatically, and a Wayland `IdleInhibitor` suppresses the default idle screensaver while open.)*

### Optional Hotkey (`~/.config/hypr/bindings.lua`)
Bind a single shortcut to toggle the overlay from anywhere:
```lua
o.bind("SUPER + ALT + S", "Shader Screensaver", { panel = "aristotelianay.shader-trio" })
```

---

## Omarchy `edge` — Native Idle `Screensaver.qml` Packages

On Omarchy `edge`, install any or all of the standalone packages so Omarchy runs your pick automatically on idle:
```bash
omarchy screensaver install https://github.com/aristotelianay/omarchy-topograph-screensaver
omarchy screensaver install https://github.com/aristotelianay/omarchy-monolith-screensaver
omarchy screensaver install https://github.com/aristotelianay/omarchy-eclipse-screensaver
```

List and pick your active idle screensaver anytime:
```bash
omarchy screensaver list
omarchy screensaver set topograph   # or: monolith / eclipse
omarchy screensaver current
omarchy launch screensaver force
```
Or pick from the Omarchy menu: **Style → Screensaver**.
