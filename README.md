<p align="center">
  <img src="assets/icon-1024.png" width="112" height="112" alt="Ledge Custom icon" />
</p>

# Ledge Custom

<p>
  <a href="https://github.com/Siraj-134/ledge-custom/releases/latest">
    <img src="https://img.shields.io/badge/Download-v1.5.1%20DMG-blue?style=for-the-badge&logo=apple" alt="Download DMG" />
  </a>
  <a href="https://www.instagram.com/siraj.here4/">
    <img src="https://img.shields.io/badge/Instagram-@siraj.here4-E4405F?style=for-the-badge&logo=instagram&logoColor=white" alt="Instagram" />
  </a>
  <img src="https://img.shields.io/badge/macOS-14%2B-black?style=for-the-badge" alt="macOS 14+" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="MIT License" />
</p>

**A free, open-source macOS menu bar utility that turns your trackpad edges into smooth hardware controls with Apple Liquid Glass HUDs.**

Ledge Custom is built by **Siraj** ([@Siraj-134](https://github.com/Siraj-134)) on top of [CTAGRAM/ledge](https://github.com/CTAGRAM/ledge). It runs quietly in your menu bar (no Dock icon), replaces bulky overlays with a sleek `340 × 46 pt` Liquid Glass HUD, and adds Cleaning Mode, Paste (`⌘V`) double-taps, and per-app auto-pause.

---

## Why Ledge Custom?

- **Free & Open Source:** Full Swift source code under the MIT License—no paywalls or subscriptions.
- **100% Local & Private:** Runs completely offline on your Mac with zero telemetry or network calls.
- **Native Apple Liquid Glass:** Uses active `.clear` Liquid Glass (`340 × 46 pt`) for Display, Volume, and Keyboard Brightness, while keeping F10–F12 hardware keys untouched.
- **Zero Dock Clutter:** Lives strictly in the menu bar with native **Open at Login** support.

---

## How It Works

1. **Slide the edges** — Left, Right, and Top-Center edges control **Display Brightness**, **Volume**, and **Keyboard Brightness** (pick any control on any edge—they auto-swap with no duplicates).
2. **Double-tap corners & sections** — Top-Left, Top-Right, and bottom sections stay active for **Quick Mute**, **Play/Pause**, **Lock Screen**, **Paste (`⌘V`)**, shortcuts, or timers.
3. **Swipe the bottom strip** — Skip forward or backward across media tracks.
4. **Clean safely** — Click **Cleaning Mode** in the menu bar dropdown to lock both keyboard and trackpad with no timer; **hold `Esc` for 2 seconds** to unlock.
5. **Auto-Pause in Apps** — Add apps like Figma, Photoshop, or games in Settings so edge gestures pause automatically when they are frontmost.

---

## Quick Start

### Installation

1. Download **`Ledge-Custom.dmg`** (or **`Ledge-Custom.zip`**) from the [Releases page](https://github.com/Siraj-134/ledge-custom/releases/latest).
2. Open the DMG and drag **Ledge Custom** into **Applications**.
3. Launch **Ledge Custom** from Applications *(if macOS blocks an ad-hoc signed app, open **System Settings → Privacy & Security → Open Anyway**)*.
4. Click the **L** icon in the top menu bar → **Grant**, then enable **Ledge Custom** under **System Settings → Privacy & Security → Accessibility**.
5. *(Optional)* Turn on **Settings → General → Open at Login** to start automatically on boot.

---

## Screenshots

| Menu Bar (Dark) | Menu Bar (Light) |
| :---: | :---: |
| <img src="docs/images/menu-dark.png" width="320" alt="Menu Dark" /> | <img src="docs/images/menu-light.png" width="320" alt="Menu Light" /> |

| Settings (Dark) | Tap Sections |
| :---: | :---: |
| <img src="docs/images/settings-dark.png" width="320" alt="Settings Dark" /> | <img src="docs/images/sections-dark.png" width="320" alt="Tap Sections" /> |

---

## Development Setup

Requires **macOS 14+** and Xcode / Swift Command Line Tools:

```bash
git clone https://github.com/Siraj-134/ledge-custom.git
cd ledge-custom
swift test
./scripts/build-app.sh --install
```

Diagnostics & HUD preview:

```bash
"/Applications/Ledge Custom.app/Contents/MacOS/LedgeCustom" --diagnose
"/Applications/Ledge Custom.app/Contents/MacOS/LedgeCustom" --hud-test
```

---

## Author & License

- **Customized & Maintained by:** **Siraj** — [GitHub (@Siraj-134)](https://github.com/Siraj-134) · [Instagram (@siraj.here4)](https://www.instagram.com/siraj.here4/)
- **Based on:** [CTAGRAM/ledge](https://github.com/CTAGRAM/ledge)
- **License:** [MIT License](LICENSE)
