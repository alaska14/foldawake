<div align="center">
  <img src="docs/assets/FoldAwake-Cover-1280x720.png" alt="FoldAwake Banner" width="800">
  <br><br>
  
  [![Get it on Gumroad](https://img.shields.io/badge/Get_it_on_Gumroad-%242.99+-102039?style=for-the-badge&logo=gumroad&logoColor=white)](https://monolabapps.gumroad.com/l/foldawake)
  [![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey?style=for-the-badge)](LICENSE)
</div>

<br>

# FoldAwake

> **Run your MacBook with the lid closed. Zero bloat, zero heat buildup.**

macOS normally puts your laptop to sleep the moment you shut the lid unless you're plugged into power, an external display, and a mouse. 

**FoldAwake** gives you a lightning-fast, one-click toggle in your menu bar that lets your Mac keep running heavy downloads, 3D slicing, video renders, audio playback, and code tasks with the lid closed—on battery or wall power, with no external display needed.

---

## ✨ Key Features

- ⚡ **True Clamshell Mode:** Shut your MacBook lid while on battery or power without triggering sleep. Keeps tasks alive on the move.
- 🌙 **Smart Auto-Dimming (Screen & Keyboard):** When the lid shuts while active, FoldAwake automatically dims the built-in display and keyboard backlight down to 0%. This eliminates heat buildup and battery drain inside laptop sleeves and bags! Brightness is seamlessly restored the instant you open the lid.
- 🎯 **1-Click Menu Bar Control (Option 1 Design):**
  - **Crisp White Clamshell (100%):** Active (laptop stays awake and working with lid shut).
  - **Dimmed Gray Clamshell (35%):** Inactive (normal macOS sleep when closed).
- ⏏️ **1-Click Safe Disk Ejection:** Right-click the menu bar icon to safely unmount all external USB/Thunderbolt drives before packing your laptop into your bag.
- 🍃 **Native AppKit Engineering:** Written directly in native Objective-C. Event-driven (no polling while clamshell mode is off), ~0% CPU and under 15MB RAM.
- 🔒 **Fail-Safe:** Quitting FoldAwake always restores normal lid sleep, and your on/off choice is remembered across restarts.

---

## 🔔 Updates & Bug Reports

- **Check for Updates…** in the menu asks once a day whether a newer version exists, and says so when one does (a notification, at most once per version).
- **Report a Bug…** opens a pre-filled issue with your app version, macOS build and Mac model already in it, so a fix can start immediately.

## 📦 Installation

> **Downloads:** [Gumroad](https://monolabapps.gumroad.com/l/foldawake) is the canonical download. Each GitHub release also carries the same DMG next to a `.sha256` file — check it with `shasum -a 256 -c <name>.dmg.sha256`.


### Get FoldAwake on Gumroad (recommended)
**[monolabapps.gumroad.com/l/foldawake](https://monolabapps.gumroad.com/l/foldawake)** gives you the ready-to-use app as a DMG, plus future updates — or get all four utilities together in the **[MonoLab 4-App Bundle](https://monolabapps.gumroad.com/l/suite)**. Open the DMG and drag `FoldAwake.app` to `/Applications`.

> **First launch:** MonoLab apps are not notarized by Apple yet. If macOS says the app can't be verified, right-click the app → **Open** (or System Settings → Privacy & Security → **Open Anyway**) once.

### Build from source
FoldAwake is open source (MIT). If you prefer to build it yourself, you need Apple's Command Line Tools (`xcode-select --install`):
```bash
git clone https://github.com/alaska14/foldawake.git
cd foldawake
./build.sh          # creates build/FoldAwake.app
```

## 💬 Feedback & Feature Requests

Have a suggestion, found an edge case, or want to report a bug?
- **[Open an Issue](https://github.com/alaska14/foldawake/issues)** right here on GitHub.
- Bought it on Gumroad? Just reply to your receipt email.

## Part of the MonoLab Suite

Explore the full **[MonoLab](https://alaska14.github.io/monolab/)** native macOS utility suite — or get all four apps together in the **[MonoLab 4-App Bundle ($6.99, save 40%)](https://monolabapps.gumroad.com/l/suite)**, or install via **[Homebrew](https://github.com/alaska14/homebrew-monolab)** (`brew tap alaska14/monolab && brew trust alaska14/monolab`):

* **[ChargeWatts](https://github.com/alaska14/chargewatts)** ([page](https://alaska14.github.io/monolab/chargewatts.html) · [MacBase](https://macbase.app/apps/chargewatts)) — Native battery replacement showing live charging wattage and current draw.
* **[BrightKeys](https://github.com/alaska14/brightkeys)** ([page](https://alaska14.github.io/monolab/brightkeys.html) · [MacBase](https://macbase.app/apps/brightkeys)) — Restore F5/F6 keyboard backlight keys on Apple Silicon.
* **[FoldAwake](https://github.com/alaska14/foldawake)** ([page](https://alaska14.github.io/monolab/foldawake.html) · [MacBase](https://macbase.app/apps/foldawake)) — Keep your MacBook awake with the lid shut.
* **[CleanKeys](https://github.com/alaska14/cleankeys)** ([page](https://alaska14.github.io/monolab/cleankeys.html) · [MacBase](https://macbase.app/apps/cleankeys)) — Adjust volume & brightness without the on-screen HUD popups.

Crafted with care by **[MonoLab](https://alaska14.github.io/monolab/)** · [Gumroad](https://monolabapps.gumroad.com) · [Affiliates (30% / 50%)](https://monolabapps.gumroad.com/affiliates).
