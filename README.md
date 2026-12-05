# 🍅 Fruit Focus

🇺🇸 **English** | [🇧🇷 Português](README.pt-BR.md)

🌐 **Official Website:** https://franbs2.github.io/fruit_focus/ · 🐛 [Report Bug / Request Feature](https://github.com/franbs2/fruit_focus/issues/new) · ☕ [Support the Project](#-support-the-project)

A minimalist, 100% offline **Pomodoro** timer for **Linux Desktop**, featuring a transparent floating widget (*always on top*) and custom-painted sliced fruits built with Flutter (`CustomPainter`).

---

## ✨ Features

- **12 Custom-Painted Sliced Fruits:**
  Tomato, Orange, Strawberry, Kiwi, Lime, Watermelon, Dragon Fruit, Starfruit, Passion Fruit, Pineapple, Fig, and Cucumber — each with a matching progress ring and editable category tag.
- **Transparent Floating Widget Mode:**
  - True Linux compositor transparency (GDK RGBA visual).
  - Frameless, compact, *always on top*, and freely draggable anywhere on your monitor.
  - **S / M / L sizes** (`130px`, `190px`, `250px`).
  - **Smart Hover Clock:** while focusing, only the spinning fruit is shown; hovering reveals the `MM:SS` timer and pause/skip/cancel controls.
  - **Final 10-second pulse** on the outer progress ring.
- **Complete Focus & Break Cycles:**
  - Independent settings for **Focus Duration**, **Short Break**, **Long Break**, **Cycles to Long Break**, and **Auto-start breaks**.
- **Local Stats & History Tab:**
  - 100% local persistence via `SharedPreferences` (no account, no cloud, no backend).
  - Summary cards (*Pomodoros*, *Total Time*, *Focus Today*), proportional category bar, and completed tasks history.
- **Bilingual UI (EN / PT):**
  - Switch between English and Portuguese directly in the app's top bar.
- **Native Linux Notifications & Sound:**
  - Desktop notifications via `notify-send` and a soft completion chime with a mute toggle.

---

## 📦 Terminal Installation (Linux)

Download your preferred package from the repository's **Releases** tab and install:

### 1. Debian / Ubuntu / Linux Mint (`.deb`)
```bash
sudo apt install ./fruit-focus_*_amd64.deb
# Launch from your app menu or terminal:
fruit-focus
```
To uninstall:
```bash
sudo apt remove fruit-focus
```

### 2. AppImage (Universal Linux)
```bash
chmod +x Fruit_Focus-*-x86_64.AppImage
./Fruit_Focus-*-x86_64.AppImage
```

### 3. Compressed Archive (`.tar.gz`)
```bash
tar -xzf fruit-focus-*-linux-x64.tar.gz
cd fruit-focus-*
./pomodoro_tomate
```

### Optional runtime dependencies for notifications & sound
```bash
sudo apt install libnotify-bin pulseaudio-utils
```

---

## 🚀 Running from Source

### Prerequisites
- Flutter SDK with **Linux Desktop** support
- GTK/Linux build dependencies (`clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`)

### Run locally
```bash
flutter pub get
flutter run -d linux
```

### Tests & static analysis
```bash
flutter analyze
flutter test
```

### Build Linux release packages (`.AppImage`, `.deb`, `.tar.gz`)
```bash
chmod +x scripts/build_releases.sh
./scripts/build_releases.sh
```
Artifacts will be generated in `dist/`.

---

## ☕ Support the Project

**Fruit Focus** is free and open source (MIT). If it helps your daily focus and you'd like to support development, consider buying a coffee:

[![Pix](https://img.shields.io/badge/Pix-Support_via_Pix-32BCAD?style=for-the-badge&logo=pix&logoColor=white)](#-pix-key)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-Buy_a_Coffee-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/franbs)
[![GitHub Sponsors](https://img.shields.io/badge/GitHub_Sponsors-Sponsor-EA4AAA?style=for-the-badge&logo=github-sponsors&logoColor=white)](https://github.com/sponsors/franbs2)

#### 💠 Pix Key
```text
franciellensousaaraujo@gmail.com
```

Every contribution, GitHub star, or suggestion means a lot! 💚
