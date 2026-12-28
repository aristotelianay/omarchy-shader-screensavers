# Shader Trio — Omarchy Screensavers (`TOPOGRAPH` · `MONOLITH` · `ECLIPSE`)

Three theme-reactive Qt 6 GLSL shader screensavers for **Omarchy `4.6` (`stable`)**, packaged as a single fullscreen `omarchy-shell` overlay plugin. Adapts automatically to every dark and light Omarchy theme — plus a 1:1 59 FPS pure-CPU fallback when there is no GPU.

## Install

```bash
omarchy plugin add https://github.com/aristotelianay/omarchy-shader-screensavers --enable
```

*(If updating an existing install, run `omarchy plugin update aristotelianay.shader-trio && omarchy restart shell`.)*

## Launch & Pick a Screensaver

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

The subtle corner clock automatically matches your Omarchy bar clock format (`omarchy.clock`) and system locale.

## Optional Hotkey (`~/.config/hypr/bindings.lua`)

Bind a single shortcut to toggle the screensaver from anywhere:
```lua
o.bind("SUPER + ALT + S", "Shader Screensaver", { panel = "aristotelianay.shader-trio" })
```
