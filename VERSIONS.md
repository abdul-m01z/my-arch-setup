# Component & Package Versions Snapshot

Captured on **Arch Linux** (`2026-11-29`).

## Arch Packages (`pacman`)

### KDE Plasma, KWin, Kvantum & SDDM

| Package | Version | Role |
| :--- | :--- | :--- |
| `plasma-desktop` | `6.8.0-1` | KDE Plasma 6 desktop shell (`org.kde.plasma.desktop`) |
| `plasma-workspace` | `6.8.0-1` | Session, `kscreenlocker`, `plasma-apply-wallpaperimage`, `kcm_lookandfeel` |
| `kwin` | `6.8.0-1` | Wayland compositor (`kwin_wayland`), Night Light, Overview |
| `aurorae` | `6.8.0-1` | `org.kde.kwin.aurorae.v2` SVG window decoration engine |
| `breeze` | `6.8.0-1` | Base Breeze assets & fallback components |
| `breeze-gtk` | `6.8.0-1` | GTK 2/3/4 theme engine synced to KDE colors |
| `breeze-icons` | `6.31.0-1` | Fallback icon theme (`candy-icons` inherits `breeze-dark`) |
| `kde-gtk-config` | `6.8.0-1` | Auto-generates GTK `colors.css`, `window_decorations.css`, and `settings.ini` |
| `ocean-sound-theme` | `6.8.0-1` | Default Plasma 6 system sound theme (`ocean`) |
| `knighttime` | `6.8.0-1` | Day-Night cycle backend (disabled by default via static `Sweet`) |
| `kvantum` | `1.1.8-1` | Qt6 SVG widget theme engine (`libkvantum.so`) |
| `kvantum-qt5` | `1.1.8-1` | Qt5 SVG widget theme engine (`libkvantum.so`) |
| `plasma5-integration` | `6.8.0-1` | Qt5 Plasma platform theme (`KDEPlasmaPlatformTheme5.so`) |
| `sddm` | `0.21.0-7` | Login manager (configured with `kwin_wayland` greeter) |
| `sddm-kcm` | `6.8.0-1` | KDE System Settings Login Screen module |
| `qt6-multimedia` | `6.12.0-1` | Required by `sddm-astronaut-theme` `Main.qml` (`import QtMultimedia`) |
| `qt6-svg` | `6.12.0-1` | SVG rendering for themes & icons |
| `qt6-5compat` | `6.12.0-1` | `Qt5Compat.GraphicalEffects` (`FastBlur`, `DropShadow`) used by Lockscreen QML |
| `qt6-declarative` | `6.12.0-1` | Qt Quick / QML runtime |
| `qt6-virtualkeyboard` | `6.12.0-1` | SDDM virtual keyboard input method |
| `noto-fonts` | `1:2026.10.01-1` | `Noto Sans` UI font |
| `noto-fonts-cjk` | `20240730-1` | CJK fallback glyphs |
| `noto-fonts-emoji` | `1:2.051-1` | Color emoji font |

### Terminal, Shell & CLI Tools

| Package | Version | Role |
| :--- | :--- | :--- |
| `ghostty` | `1.3.1-2` | GPU-accelerated terminal emulator (`arch-glow` + `tabs.css`) |
| `tmux` | `3.8-1` | Terminal multiplexer (`osyx kyanite` cyan statusline) |
| `starship` | `1.27.0-1` | Two-line bubble-pill prompt (`~/.config/starship.toml`) |
| `fastfetch` | `2.70.0-1` | System summary auto-launched by Ghostty `initial-command` |
| `zoxide` | `0.10.0-1` | Smart `cd` replacement (`zoxide init --cmd cd bash` in `~/.bashrc`) |
| `eza` | `0.23.5-2` | Modern `ls` replacement with icons (`ls`/`ll`/`la`/`lla` aliases) |
| `fzf` | `0.74.5-1` | Fuzzy finder (`Ctrl+R` history + tab completion in `~/.bashrc`) |
| `micro` | `2.0.15-3` | Terminal editor (`material-tc`, `mkparents`, `softwrap`/`wordwrap`, `Alt-z` wrap toggle, `EDITOR=micro`) |
| `bat` *(optional)* | `0.26.1-3` | Syntax-highlighted `cat` alias if installed |
| `ttf-hack` | `3.003-7` | Primary Ghostty monospace font (`font-family = Hack`) |
| `ttf-jetbrains-mono-nerd` | `3.5.1-2` | Nerd Font (`JetBrainsMono Nerd Font`) providing Arch/git/pill/eza icons |
| `bash` | `5.3.20-1` | Interactive shell |
| `git` | `2.56.0-1` | Used by TPM to clone/update Tmux plugins |

## Vendored Themes, Plasmoids, Shaders & Plugins

| Component | Version / Ref | Author / Upstream | Repo Location |
| :--- | :--- | :--- | :--- |
| `Sweet` Global Theme | `0.1` | EliverLara (`Sweet`) | `kde/local/plasma/look-and-feel/Sweet/` |
| `Sweet` Plasma Desktop Theme | `1.0.0` (`X-Plasma-API=5.0`) | EliverLara (`Sweet`) | `kde/local/plasma/desktoptheme/Sweet/` |
| `Sweet` Color Scheme | — | EliverLara (`Sweet`) | `kde/local/color-schemes/Sweet.colors` |
| `Sweet` Kvantum Theme | — | EliverLara (`Sweet`) | `kde/config/Kvantum/Sweet/` |
| `Sweet-Dark-transparent` Aurorae | `1.0.0` | EliverLara (`Sweet`) | `kde/local/aurorae/Sweet-Dark-transparent/` |
| `Sweet-Dark` Aurorae | `1.0.0` | EliverLara (`Sweet`) | `kde/local/aurorae/Sweet-Dark/` |
| `candy-icons` | — | EliverLara (`candy-icons`) | `kde/local/icons/candy-icons/` |
| `Sweet-cursors` | — | EliverLara (`Sweet-cursors`) | `kde/local/icons/Sweet-cursors/` |
| `archsimpleblue` Splash | `archsimpleblue-kde6` | dancp / mrmaire / kraken-afk | `kde/local/plasma/look-and-feel/archsimpleblue/` |
| `sddm-astronaut-theme` (trimmed) | `1.4` (`Theme-API=2.0`, Qt6) | Keyitdev (`sddm-astronaut-theme`) + custom `cyberpunk_blue` | `sddm/themes/sddm-astronaut-theme/` |
| Custom Lockscreen QML Overlay | Plasma `6.8.0` base | Customized `LockScreenUi.qml` + `MainBlock.qml` | `kde/local/plasma/lockscreen-override/` |
| `com.github.configurable_button` | `0.2.0` (`Plasma >= 6.0`) | Piotr Markiewicz (`plasmoid-button`) | `kde/local/plasma/plasmoids/com.github.configurable_button/` |
| Wallpapers (`arch_fill.png`, `arch_outline.png`) | — | Custom Arch wallpapers | `assets/wallpapers/` |
| `KogniGear` Display Font | TTF | Bundled with `sddm-astronaut-theme` | `assets/fonts/KogniGear.ttf` |
| `arch-glow` Ghostty theme & `tabs.css` | — | Custom (`#0a0e16` bg, `#7fdcff` cyan) | `terminal/ghostty/` |
| `cursor_tail.glsl` (optional shader) | MIT License | Sahaj Bhatt | `terminal/ghostty/shaders/` |
| Bash config & tool hooks | — | `bashrc` + `bashrc-tools.sh` | `terminal/bash/` |
| `tmux-plugins/tpm` | `e261deb` | `https://github.com/tmux-plugins/tpm` | Bootstrapped by `install.sh` |
| `tmux-plugins/tmux-resurrect` | `cff343c` | `https://github.com/tmux-plugins/tmux-resurrect` | Installed via TPM |
| `tmux-plugins/tmux-continuum` | `0698e8f` | `https://github.com/tmux-plugins/tmux-continuum` | Installed via TPM |
| `nhdaly/tmux-better-mouse-mode` | `aa59077` | `https://github.com/nhdaly/tmux-better-mouse-mode` | Installed via TPM |
