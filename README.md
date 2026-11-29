# my-arch-setup

Self-contained **Arch Linux + KDE Plasma 6 (Wayland) + SDDM + Terminal/Shell** ricing repository built around **Sweet Dark**, **Kvantum**, **candy-icons**, a custom **Cyberpunk Blue SDDM (`sddm-astronaut-theme`)** + matching **Win+L Lock Screen**, **Arch Simple Blue** splash screen, a **top-bar wallpaper toggle** (`arch_fill.png` ↔ `arch_outline.png`), and a unified **Ghostty + Tmux + Starship + Fastfetch + Eza + Micro** terminal setup.

---

## Screenshots

| Top-Bar Wallpaper Toggle Demo (`arch_fill.png` ↔ `arch_outline.png`) |
| :---: |
| ![Wallpaper Toggle Demo](docs/screenshots/wallpaper_toggle.gif) |

| Desktop (`arch_fill.png` + Top Global Menu + Bottom Dock) | Desktop (`arch_outline.png` toggled via top-bar button) |
| :---: | :---: |
| ![Desktop Filled](docs/screenshots/desktop_arch_filled.jpg) | ![Desktop Outlined](docs/screenshots/desktop_arch_outlined.jpg) |

| Start Menu (Kickoff Favorites + `candy-icons` over `arch_outline.png`) |
| :---: |
| ![Start Menu Preview](docs/screenshots/start_menu.jpg) |

| Dolphin (`Sweet` Kvantum + `Sweet-Dark-transparent` + `candy-icons` + Global Menu) | Ghostty (`arch-glow` + Slim `tabs.css` + `fastfetch`) |
| :---: | :---: |
| ![Dolphin Preview](docs/screenshots/dolphin.jpg) | ![Ghostty Preview](docs/screenshots/ghostty.jpg) |

| Starship (Pill Prompt: Arch + Path + Git + Venv + Duration) | Tmux (`osyx kyanite` Statusbar + `eza` Icons) |
| :---: | :---: |
| ![Starship Preview](docs/screenshots/starship.jpg) | ![Tmux Preview](docs/screenshots/tmux.jpg) |

| Lock Screen (`Win+L` Custom Cyberpunk QML) | SDDM Login (`sddm-astronaut-theme` `cyberpunk_blue`) |
| :---: | :---: |
| ![Lock Screen Preview](docs/screenshots/lockscreen_kde.jpg) | ![SDDM Preview](docs/screenshots/sddm.jpg) |

| Splash Screen (`archsimpleblue`) | Micro Editor (`material-tc` + `softwrap` + `Alt-z` toggle) |
| :---: | :---: |
| ![Splash Screen Preview](docs/screenshots/splash_screen.jpg) | ![Micro Editor Preview](docs/screenshots/micro_editor.jpg) |

---

## What's Inside & Tested Versions

Tested on **Arch Linux** with **KDE Plasma `6.8.0-1`** (`kwin_wayland`), **Qt `6.12.0-1` / `5.15.19`**, **SDDM `0.21.0-7`**, **Ghostty `1.3.1-2`**, **Tmux `3.8-1`**, and **Starship `1.27.0-1`**. See [VERSIONS.md](VERSIONS.md) for every pinned package, font, and plugin revision.

### Desktop & Login Stack
| Layer | Active Theme / Setup | Version / Upstream | Notes |
| :--- | :--- | :--- | :--- |
| **Global Theme** | `Sweet` | `0.1` ([EliverLara/Sweet](https://github.com/EliverLara/Sweet)) | Also set as `DefaultDarkLookAndFeel=Sweet` & `DefaultLightLookAndFeel=Sweet` so clicking the Brightness widget's Dark Mode toggle cannot corrupt the theme |
| **Color Scheme** | `Sweet` | — | Dark `#181b28` / `#161925`, magenta `#c50ed2`, cyan `#00c1e4` |
| **Application Style** | `kvantum` (`Sweet`) | `kvantum 1.1.8-1`, `kvantum-qt5 1.1.8-1`, `plasma5-integration 6.8.0-1` | Uniform translucency + blur across both Qt6 and Qt5 apps |
| **GTK 2 / 3 / 4** | `Breeze` + `kde-gtk-config` | `6.8.0-1` | Auto-synced `colors.css` + Sweet titlebar SVGs (`window_decorations.css`) |
| **Plasma Style** | `Sweet` | `1.0.0` (`X-Plasma-API=5.0`) | Panel & popup SVG styling |
| **Window Decorations** | `Sweet-Dark-transparent` | `1.0.0` (`org.kde.kwin.aurorae.v2`) | Left buttons `MES`, Night Light `3800K` constant, Overview top-left |
| **Icons & Cursors** | `candy-icons` + `Sweet-cursors` | EliverLara | `Sweet-cursors` installed in both `~/.icons/` and `/usr/share/icons/` for SDDM access |
| **System Sounds** | `ocean` (Plasma default) | `ocean-sound-theme 6.8.0-1` | Default Plasma 6 sound theme |
| **Splash Screen** | `archsimpleblue` | `archsimpleblue-kde6` | Minimal black + Arch logo QML splash |
| **SDDM Greeter** | `sddm-astronaut-theme` (`cyberpunk_blue`) | `1.4` ([Keyitdev/sddm-astronaut-theme](https://github.com/Keyitdev/sddm-astronaut-theme)) | Trimmed to `cyberpunk_blue.conf` + `cyberpunk_blue.png` + `KogniGear.ttf` on `kwin_wayland` (`DateFormat="M/dd 2077"`) |
| **Lock Screen (`Win+L`)** | Custom `LockScreenUi.qml` & `MainBlock.qml` | Plasma `6.8.0` base | Centered `FastBlur` glass panel, `KogniGear` clock/input matching SDDM |
| **Wallpapers & Toggle** | `arch_fill.png` ↔ `arch_outline.png` | `com.github.configurable_button 0.2.0` | Top-bar button switches wallpaper via `plasma-apply-wallpaperimage`; top panel includes Global Menu (`org.kde.plasma.appmenu`) |

### Terminal, Fonts & Shell CLI Tools
| Component | Package / Version | Highlights |
| :--- | :--- | :--- |
| **Ghostty** | `ghostty 1.3.1-2` | Custom `arch-glow` theme (`#0a0e16` bg, `#7fdcff` cyan), 93% opacity + blur, slim 28px `tabs.css`, `Hack` 14pt, optional `cursor_tail.glsl` shader |
| **Tmux** | `tmux 3.8-1` | `osyx: kyanite` cyan 2-line bottom statusbar, 50k scrollback, `tmux-resurrect`, `tmux-continuum`, `tmux-better-mouse-mode` via TPM |
| **Starship** | `starship 1.27.0-1` | Two-line rounded-pill prompt (`OS + user`, `directory`, `git_branch`, active-only `python` venv, `cmd_duration >= 100ms`) |
| **Fastfetch** | `fastfetch 2.70.0-1` | Arch logo + cyan keys, auto-launched via Ghostty `initial-command` |
| **Eza** | `eza 0.23.5-2` | Icon-enabled `ls` / `ll` / `la` / `lla` aliases (`--icons=always`) |
| **Micro** | `micro 2.0.15-3` | `material-tc` colorscheme, `mkparents`, `softwrap`/`wordwrap`, `Alt-z` wrap toggle, `EDITOR=micro` |
| **Fonts** | `ttf-hack 3.003-7`, `ttf-jetbrains-mono-nerd 3.5.1-2` | `Hack` for terminal text + **`JetBrainsMono Nerd Font`** fallback for Starship/Tmux/eza icons |
| **Bash Config** | [bashrc-tools.sh](terminal/bash/bashrc-tools.sh) & [bashrc](terminal/bash/bashrc) | Auto-configures `eza`, `EDITOR=micro`, `starship`, and 100k deduplicated history in `~/.bashrc` |

---

## Quick Start

### 1. Fresh Arch Linux Install
```bash
git clone https://github.com/abdul-m01z/my-arch-setup.git
cd my-arch-setup
./install.sh --dry-run   # preview changes
./install.sh --all       # install packages, KDE, SDDM, lockscreen, and terminal/CLI stack
./verify.sh              # audit everything
```
*(Add `--replace-bashrc` on a fresh machine if you want the clean `terminal/bash/bashrc` template instead of appending to the stock `~/.bashrc`.)*
Enable SDDM on a fresh system if needed (`sudo systemctl enable sddm`) and log out/reboot.

### 2. Modular Install & Post-Upgrade Repair (`pacman -Syu`)
- **Re-sync lockscreen after a `plasma-desktop` upgrade:**
  ```bash
  ./install.sh --restore-lockscreen && ./verify.sh
  ```
- **Restore SDDM + `Sweet-cursors` after an `sddm` upgrade:**
  ```bash
  ./install.sh --restore-sddm && ./verify.sh
  ```
- **Install/restore only KDE & SDDM (skip terminal configs):**
  ```bash
  ./install.sh --kde-only && ./verify.sh
  ```
- **Install/restore only Ghostty + Tmux + Starship + Fastfetch + Eza + Micro:**
  ```bash
  ./install.sh --terminal-only && ./verify.sh
  ```
- **Restore KDE theme settings without overwriting your panels/widgets:**
  ```bash
  ./install.sh --kde-only --user-only --keep-layout && ./verify.sh
  ```

### 3. Using With an AI Agent
Point your AI agent (Claude Code, Codex, Antigravity, etc.) at this directory and instruct it to read [AGENTS.md](AGENTS.md) before applying or repairing the setup.

---

## Repository Contents (Pick Only What You Need)

Every module is isolated so you (or an AI agent) can grab a single piece without installing everything else:

```text
my-arch-setup/
├── README.md                                  # Overview, versions, screenshots, quick start
├── AGENTS.md                                  # Full AI-agent installation & post-upgrade repair runbook
├── VERSIONS.md                                # Exact pacman, theme, font, shader & TPM plugin versions
├── install.sh                                 # Modular idempotent installer & restorer
├── verify.sh                                  # Non-destructive health & drift audit
├── docs/screenshots/                          # Desktop, Start Menu, Dolphin, Terminal, Lockscreen, SDDM, Splash & toggle GIF
├── assets/
│   ├── wallpapers/{arch_fill.png,arch_outline.png}
│   └── fonts/KogniGear.ttf                    # SDDM & lockscreen display font
├── kde/
│   ├── config/
│   │   ├── kdeglobals                         # Sweet colors, LookAndFeel=Sweet, Dark/Light pinned to Sweet
│   │   ├── kdedefaults/                       # Global Theme defaults (Kvantum, candy-icons, Sweet-cursors)
│   │   ├── Kvantum/{kvantum.kvconfig,Sweet/}  # Kvantum Sweet SVG theme & blur settings
│   │   ├── kwinrc.snippet                     # Sweet-Dark-transparent aurorae.v2, ButtonsOnLeft=MES, NightColor 3800K
│   │   ├── ksplashrc                          # Theme=archsimpleblue
│   │   ├── kscreenlockerrc                    # Autolock=false + cyberpunk_blue background
│   │   ├── plasmarc / plasmashellrc           # Wallpaper & top/bottom panel geometry
│   │   └── plasma-org.kde.plasma.desktop-appletsrc.tpl  # Sanitized panels, Global Menu, wallpaper toggle button
│   └── local/
│       ├── aurorae/{Sweet-Dark,Sweet-Dark-transparent}/
│       ├── color-schemes/Sweet.colors
│       ├── icons/{candy-icons,Sweet-cursors}/
│       └── plasma/
│           ├── desktoptheme/Sweet/
│           ├── look-and-feel/{Sweet,archsimpleblue}/
│           ├── lockscreen-override/{LockScreenUi.qml,MainBlock.qml}
│           └── plasmoids/com.github.configurable_button/
├── sddm/
│   ├── etc/sddm.conf.d/{10-wayland.conf,kde_settings.conf,virtualkbd.conf}
│   └── themes/sddm-astronaut-theme/           # Trimmed exclusively to cyberpunk_blue preset + core QML
└── terminal/
    ├── ghostty/{config,tabs.css,themes/arch-glow,shaders/cursor_tail.glsl}
    ├── tmux/tmux.conf                         # osyx kyanite cyan theme + TPM plugins
    ├── starship/starship.toml                 # Two-line pill prompt
    ├── fastfetch/config.jsonc                 # Arch logo + cyan keys
    ├── micro/{settings.json,bindings.json}    # material-tc theme, wrap settings & Alt-z toggle
    └── bash/{bashrc,bashrc-tools.sh}          # Full .bashrc template & modular eza/starship/EDITOR block
```

### Grabbing a Single Component Manually
- **Just Ghostty (`arch-glow` + slim cyan `tabs.css`):**
  ```bash
  sudo pacman -S --needed ghostty fastfetch ttf-hack ttf-jetbrains-mono-nerd
  mkdir -p ~/.config/ghostty/themes ~/.config/ghostty/shaders ~/.config/fastfetch
  cp -a terminal/ghostty/{config,tabs.css} ~/.config/ghostty/
  cp -a terminal/ghostty/themes/arch-glow ~/.config/ghostty/themes/
  cp -a terminal/ghostty/shaders/* ~/.config/ghostty/shaders/
  cp -a terminal/fastfetch/config.jsonc ~/.config/fastfetch/
  ghostty +validate-config
  ```
- **Just Tmux (`osyx kyanite` + TPM):**
  ```bash
  sudo pacman -S --needed tmux git ttf-jetbrains-mono-nerd
  cp -a terminal/tmux/tmux.conf ~/.tmux.conf
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm && ~/.tmux/plugins/tpm/bin/install_plugins
  ```
- **Just Starship + Eza + Bash styling:**
  ```bash
  sudo pacman -S --needed starship eza ttf-jetbrains-mono-nerd
  cp -a terminal/starship/starship.toml ~/.config/starship.toml
  cat terminal/bash/bashrc-tools.sh >> ~/.bashrc && source ~/.bashrc
  ```
- **Just Micro (`material-tc` + wrap keybind):**
  ```bash
  sudo pacman -S --needed micro
  mkdir -p ~/.config/micro
  cp -a terminal/micro/{settings.json,bindings.json} ~/.config/micro/
  ```
- **Just SDDM (`cyberpunk_blue`):** `./install.sh --restore-sddm`
- **Just Win+L Lockscreen:** `./install.sh --restore-lockscreen`

