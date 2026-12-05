# 🍅 Fruit Focus

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=flat-square)](LICENSE)
[![Platform: Linux](https://img.shields.io/badge/Platform-Linux-FCC624?style=flat-square&logo=linux&logoColor=black)](https://github.com/franbs2/fruit_focus/releases/latest)
[![Built with Flutter](https://img.shields.io/badge/Built_with-Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Latest Release](https://img.shields.io/github/v/release/franbs2/fruit_focus?style=flat-square&color=E53935)](https://github.com/franbs2/fruit_focus/releases/latest)
[![Website](https://img.shields.io/badge/Website-Live_Demo-D93829?style=flat-square)](https://franbs2.github.io/fruit_focus/)

🇺🇸 **English** | [🇧🇷 Português](README.pt-BR.md)

🌐 **Official Website & Interactive Preview:** https://franbs2.github.io/fruit_focus/

> **Fruit Focus** is a lightweight, 100% offline **Pomodoro timer** for **Linux Desktop** built with Flutter. It floats discreetly over any window with true GTK/X11 transparency, hides the clock until you hover, and stores all your focus history locally.

![Fruit Focus](web/og-banner.png)

---

## ✨ Why Fruit Focus?

- **100% Transparent Floating Window:** Uses native Linux GDK RGBA visual transparency — zero black borders or heavy window frames. Drag it anywhere on your screen in **S / M / L** sizes (`130px`, `190px`, `250px`).
- **Hover-Only Clock (Zero Visual Clutter):** While focusing, only the gently spinning sliced fruit and its outer progress ring are visible. Hover over the fruit (`MouseRegion`) to smoothly reveal the `MM:SS` countdown and pause/skip/cancel controls.
- **24 Custom-Painted Sliced Fruits with Editable Labels:** Choose between **Tomato, Orange, Strawberry, Kiwi, Lime, Watermelon, Dragon Fruit, Starfruit, Passion Fruit, Pineapple, Fig, Cucumber, Avocado, Apple, Coconut, Grapefruit, Guava, Banana, Açaí, Cupuaçu, Guaraná, Cacao, Peach Palm, and Bacuri** — each with a matching progress ring and customizable task category (*Study*, *Work*, *Projects*, *Reading*, etc.).
- **Complete Focus & Break Cycles:** Independent timers for **Focus**, **Short Break**, and **Long Break**, cycle indicator dots, auto-start breaks, and a subtle visual pulse during the final 10 seconds.
- **Light & Dark Themes + Bilingual UI (EN / PT):** Switch seamlessly between Light and Dark palettes and English or Portuguese directly inside the app.
- **100% Local & Private:** No account, no cloud, no telemetry. Summary cards, category distribution bar, and completed task history are persisted locally via `SharedPreferences`.
- **Native Linux Notifications & Soft Chime:** Desktop alerts via `notify-send` and a gentle completion sound with a quick mute toggle.

---

## ⚡ Quick Install on Linux

### AppImage (Universal — works on any Linux distro)
```bash
curl -L -o FruitFocus-x86_64.AppImage https://github.com/franbs2/fruit_focus/releases/latest/download/FruitFocus-x86_64.AppImage && chmod +x FruitFocus-x86_64.AppImage && ./FruitFocus-x86_64.AppImage
```

### Debian / Ubuntu / Linux Mint (`.deb`)
```bash
curl -L -o fruit-focus-amd64.deb https://github.com/franbs2/fruit_focus/releases/latest/download/fruit-focus-amd64.deb && sudo apt install -y ./fruit-focus-amd64.deb
```

### Compressed Archive (`.tar.gz`)
```bash
curl -L -o fruit-focus-linux-x86_64.tar.gz https://github.com/franbs2/fruit_focus/releases/latest/download/fruit-focus-linux-x86_64.tar.gz && tar -xzf fruit-focus-linux-x86_64.tar.gz && ./fruit-focus-*/fruit_focus
```

> **Optional runtime packages** for native desktop notifications & audio chime: `sudo apt install libnotify-bin pulseaudio-utils`

<details>
<summary>🛠️ Building from Source & Running Tests</summary>

```bash
flutter pub get
flutter run -d linux
flutter analyze
flutter test
```

To package `.AppImage`, `.deb`, and `.tar.gz` locally into `dist/`:
```bash
chmod +x scripts/build_releases.sh
./scripts/build_releases.sh
```

</details>

---

## 🐛 Feedback & Issues

Found a bug on your Linux compositor or have an idea for a new fruit or feature?  
👉 **[Open an Issue on GitHub](https://github.com/franbs2/fruit_focus/issues/new)**

---

## ☕ Support the Project

**Fruit Focus** is free and open source under the **MIT License**. If it helps your daily focus, consider buying a coffee:

[![Pix](https://img.shields.io/badge/Pix-Support_via_Pix-32BCAD?style=for-the-badge&logo=pix&logoColor=white)](#-pix-key)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-Buy_a_Coffee-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/franbs)
[![GitHub Sponsors](https://img.shields.io/badge/GitHub_Sponsors-Sponsor-EA4AAA?style=for-the-badge&logo=github-sponsors&logoColor=white)](https://github.com/sponsors/franbs2)

#### 💠 Pix Key
```text
franciellensousaaraujo@gmail.com
```

---

<details>
<summary>🇧🇷 Resumo em Português (ou leia o <a href="README.pt-BR.md">README.pt-BR.md completo</a>)</summary>

O **Fruit Focus** é um timer Pomodoro leve e 100% offline para **Linux Desktop**, com widget flutuante transparente (*always on top*), 24 frutas cortadas desenhadas em `CustomPainter`, relógio revelado apenas no hover, ciclos de pausa curta/longa, temas Claro e Escuro, suporte a PT/EN e estatísticas locais.

- **Página Oficial:** https://franbs2.github.io/fruit_focus/
- **Instalar AppImage:** `curl -L -o FruitFocus-x86_64.AppImage https://github.com/franbs2/fruit_focus/releases/latest/download/FruitFocus-x86_64.AppImage && chmod +x FruitFocus-x86_64.AppImage && ./FruitFocus-x86_64.AppImage`
- **Instalar `.deb`:** `curl -L -o fruit-focus-amd64.deb https://github.com/franbs2/fruit_focus/releases/latest/download/fruit-focus-amd64.deb && sudo apt install -y ./fruit-focus-amd64.deb`

</details>

---

![Fruit Focus Footer](web/footer-fruits.png)
