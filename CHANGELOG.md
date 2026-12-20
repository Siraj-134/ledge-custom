## 1.5.1 — Ambient keyboard-light safety fix

- Auto ambient mode now has priority over the trackpad keyboard-brightness slider.
- In bright rooms, trackpad slider attempts cannot turn keyboard lighting on; the controller fades/reasserts it off and shows a brief explanation HUD.
- Manual trackpad adjustment remains available in a recently confirmed dark room, with a short settling override so the slider can be used naturally.
- If ambient sensor data is unavailable or stale, auto mode fails safe to keyboard backlight off instead of preserving a possibly lit state.
- Idle detection now tracks actual global keyboard/mouse activity, rather than treating a stationary cursor or sensor polling as activity; this lets idle dimming reliably engage.
- Turning automatic mode off cancels the auto fade cleanly and returns control to manual mode.

# Changelog — Ledge Custom (by Siraj)

All custom modifications and releases by **Siraj** (`@Siraj-134`) on top of [CTAGRAM/ledge](https://github.com/CTAGRAM/ledge).

## 1.5.0 (Build 6) — 2026-12-20 — by Siraj
### Added
- **Active Apple Liquid Glass HUD (`340 × 46 pt`):** Matching `vorssaint-utils`-style `.clear` glass (`Color.clear.glassEffect(.clear)` with `.environment(\.appearsActive, true)` & `.materialActiveAppearance(.active)` inside a shadowless `NSPanel`) with zero dark vignette.
- **Cleaning Mode (`CleaningModeController` + `PointerControl`):** Locks both keyboard and trackpad with no timer from the menu bar dropdown; **hold `Esc` for 2 seconds** to unlock.
- **Smart Auto Keyboard Light (`AmbientLightController`):** Reads live room lux from Apple Silicon's `IOHIDEventService` (`als` → `CurrentLux`) to smoothly fade keyboard backlight off in bright rooms, fade on in dark rooms, and dim when idle (`30s`).
- **Auto-Pause in Selected Apps:** Add/remove apps in Settings to automatically pause gestures while those apps are frontmost.
- **Tap Confirmation Pulse:** Matching `46 pt` Liquid Glass flash on double-taps and media swipes.
- **`by Siraj  v1.5.0`** branding in the menu dropdown, Settings footer, and About panel.
- **`Contact Us → Instagram`** dropdown menu linking directly to `@siraj.here4` with a custom SwiftUI Instagram icon.

### Kept
- Original Ledge tactile haptics (ticks every `1/16` in Smooth mode, every step in Stepped mode, firm bump at `0%` and `100%`).

## 1.4.0 (Build 5) — 2026-12-19 — by Siraj
- Interconnected 3-way edges (`Top Center`, `Left`, `Right`) with automatic swap.
- Preserved `Top-Left` and `Top-Right` corners (`Top-Center` tap unlocks when top slider is Off).
- **Paste (`⌘V`)** double-tap action available in all tap zones, plus optional **`Pasted`** toast.
- Smart **`Muted`** state and **Colorful / Monochrome** HUD toggle.

## 1.3.0 (Build 4) — 2026-12-19 — by Siraj
- Standalone **Ledge Custom** bundle (`app.ledge.siraj.custom`, binary `LedgeCustom`) keeping `/Applications/Ledge.app` untouched.
- Minimal pure-white icon with bold black **L**, `DMG` & `ZIP` packaging.
