# 🍅 Fruit Focus

[🇺🇸 English](README.md) | 🇧🇷 **Português**

🌐 **Página Oficial:** https://franbs2.github.io/fruit_focus/ · 🐛 [Reportar Bug / Sugerir Ideia](https://github.com/franbs2/fruit_focus/issues/new) · ☕ [Apoiar o Projeto](#-apoie-o-projeto-doação)

Um timer **Pomodoro** desktop para **Linux**, minimalista e 100% offline, com widget flutuante transparente (*always on top*) e frutas cortadas desenhadas vetorialmente em Flutter (`CustomPainter`).

![Fruit Focus](web/og-banner.png)

---

## ✨ Funcionalidades

- **24 Frutas Cortadas em `CustomPainter`:**
  Tomate, Laranja, Morango, Kiwi, Limão, Melancia, Pitaia, Carambola, Maracujá, Abacaxi, Figo, Pepino, Abacate, Maçã, Coco, Toranja, Goiaba, Banana, Açaí, Cupuaçu, Guaraná, Cacau, Pupunha e Bacuri — cada uma com anel de progresso harmônico e categoria própria editável.
- **Modo Widget Flutuante Transparente:**
  - Transparência real no compositor Linux (GDK RGBA visual).
  - Janela compacta, sem bordas, *always on top* e livremente arrastável para qualquer canto da tela.
  - **Tamanhos P / M / G** (`130px`, `190px`, `250px`).
  - **Cronômetro inteligente no hover:** durante a contagem, exibe apenas a fruta girando; ao passar o mouse, revela suavemente o tempo (`MM:SS`) e os controles de pausar, pular pausa e cancelar.
  - **Pulso visual nos últimos 10 segundos** no anel externo de progresso.
- **Ciclos Completos de Foco e Pausas:**
  - Configuração independente de **Tempo de Foco**, **Pausa Curta**, **Pausa Longa**, **Ciclos até Pausa Longa** e **Auto-iniciar intervalos**.
- **Aba de Estatísticas e Histórico Local:**
  - Persistência 100% local via `SharedPreferences` (sem backend).
  - Cards de resumo (*Pomodoros*, *Tempo Total*, *Foco Hoje*), barra proporcional por categoria/fruta e lista detalhada de tarefas concluídas.
- **Interface Bilíngue (PT / EN):**
  - Alterne entre Português e Inglês diretamente na barra superior do aplicativo.
- **Notificações Nativas e Som:**
  - Notificações desktop no Linux via `notify-send` e alerta sonoro suave ao concluir cada ciclo (com botão de mudo na barra superior).

---

## 📦 Instalação pelo Terminal (Linux)

Baixe o pacote desejado na aba **Releases** do repositório e instale conforme o formato:

### 1. Debian / Ubuntu / Mint (`.deb`)
```bash
sudo apt install ./fruit-focus-amd64.deb
# Execute pelo menu de aplicativos ou pelo terminal:
fruit-focus
```
Para desinstalar:
```bash
sudo apt remove fruit-focus
```

### 2. AppImage (qualquer distro Linux)
```bash
chmod +x FruitFocus-x86_64.AppImage
./FruitFocus-x86_64.AppImage
```

### 3. Arquivo compactado (`.tar.gz`)
```bash
tar -xzf fruit-focus-linux-x86_64.tar.gz
cd fruit-focus-*
./fruit_focus
```

### Dependências opcionais para notificações e som
```bash
sudo apt install libnotify-bin pulseaudio-utils
```

---

## 🚀 Como executar localmente

### Pré-requisitos
- Flutter SDK instalado com suporte a **Linux Desktop**
- Dependências de desenvolvimento GTK/Linux (`clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`)

### Rodando o projeto
```bash
flutter pub get
flutter run -d linux
```

### Testes e análise estática
```bash
flutter analyze
flutter test
```

### Gerar pacotes Linux (`.AppImage`, `.deb` e `.tar.gz`)
```bash
chmod +x scripts/build_releases.sh
./scripts/build_releases.sh
```
Os artefatos gerados ficam disponíveis em `dist/`.

---

## ☕ Apoie o projeto (Doação)

O **Fruit Focus** é gratuito e de código aberto. Se ele ajuda no seu foco diário e você quiser apoiar o desenvolvimento, considere pagar um café:

[![Pix](https://img.shields.io/badge/Pix-Apoiar_via_Pix-32BCAD?style=for-the-badge&logo=pix&logoColor=white)](#-chave-pix)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-Pagar_um_Café-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/franbs)
[![GitHub Sponsors](https://img.shields.io/badge/GitHub_Sponsors-Patrocinar-EA4AAA?style=for-the-badge&logo=github-sponsors&logoColor=white)](https://github.com/sponsors/franbs2)

#### 💠 Chave Pix
```text
franciellensousaaraujo@gmail.com
```

Qualquer contribuição, estrela no repositório ou sugestão de melhoria já ajuda muito! 💚

---

![Fruit Focus Footer](web/footer-fruits.png)
