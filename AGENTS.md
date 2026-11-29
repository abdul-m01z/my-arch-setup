# AGENTS.md — AI Agent Runbook for `my-arch-setup`

This file is written for automated coding/system agents (Claude Code, Codex, Antigravity, etc.) tasked with installing, restoring, or repairing this Arch Linux + KDE Plasma 6 + Wayland + SDDM + Terminal/Shell setup.

---

## 1. Repository Contract & Safety Rules

- **Never delete user data** outside theme/config paths explicitly managed here; `install.sh` saves timestamped backups in `~/.local/share/my-arch-setup-backups/<timestamp>/` before overwriting user configs or `~/.bashrc`.
- **Run `./install.sh --dry-run` first** on live systems to review exact target paths.
- **Always run `./verify.sh` after applying changes** and report its full pass/warn/fail summary.
- **Do not hardcode usernames**—`install.sh` resolves `$HOME` dynamically and substitutes `__WALLPAPER_DIR__` inside `kde/config/plasma-org.kde.plasma.desktop-appletsrc.tpl` to `$HOME/.local/share/wallpapers/my-arch-setup`.
- **Keep `/etc/sddm.conf` deleted** when using `/etc/sddm.conf.d/kde_settings.conf`. SDDM reads `/etc/sddm.conf` *last*, silently overriding System Settings (`sddm-kcm`).
- **Keep `DefaultDarkLookAndFeel=Sweet` and `DefaultLightLookAndFeel=Sweet`** in `~/.config/kdeglobals` (`[KDE]`) so clicking the Brightness & Color widget's Dark Mode switch cannot switch the desktop to `Breeze` or `Breeze Dark`.

---

## 2. Repository Map & Component Index

Use this index when a user asks to inspect, apply, or extract a **single component** instead of the whole desktop:

- `install.sh` / `verify.sh` / `VERSIONS.md` — automation, health/drift audit, and exact package/theme versions.
- `assets/wallpapers/{arch_fill.png,arch_outline.png}` — toggled wallpapers; `assets/fonts/KogniGear.ttf` — SDDM + lockscreen display font.
- `kde/config/` — user KDE rc files (`kdeglobals`, `kdedefaults/`, `Kvantum/`, `kwinrc.snippet`, `ksplashrc`, `kscreenlockerrc`, `plasmarc`, `plasmashellrc`, `plasma-org.kde.plasma.desktop-appletsrc.tpl`).
- `kde/local/` — user theme assets (`Sweet` look-and-feel/desktoptheme/colors, `Sweet-Dark-transparent` & `Sweet-Dark` Aurorae, `candy-icons`, `Sweet-cursors`, `archsimpleblue` splash, `com.github.configurable_button` widget, and `lockscreen-override/{LockScreenUi.qml,MainBlock.qml}`).
- `sddm/` — `/etc/sddm.conf.d/*` (`10-wayland.conf`, `kde_settings.conf`, `virtualkbd.conf`) and trimmed `sddm-astronaut-theme` (`cyberpunk_blue`).
- `terminal/ghostty/` — `config`, `tabs.css`, `themes/arch-glow`, optional `shaders/cursor_tail.glsl`.
- `terminal/tmux/tmux.conf` — `osyx kyanite` theme + TPM plugin list.
- `terminal/starship/starship.toml` — two-line rounded-pill prompt.
- `terminal/fastfetch/config.jsonc` — Arch system summary invoked by Ghostty `initial-command`.
- `terminal/micro/{settings.json,bindings.json}` — `micro` editor config (`material-tc` theme, `mkparents`, `softwrap`/`wordwrap`, `Alt-z` wrap toggle).
- `terminal/bash/{bashrc,bashrc-tools.sh}` — standalone clean `.bashrc` template and idempotent snippet configuring `zoxide`, `eza`, `fzf`, `starship`, `EDITOR=micro`, and 100k deduplicated history.

*(To install only a subset: use `--kde-only`, `--terminal-only`, `--restore-lockscreen`, `--restore-sddm`, `--user-only`, `--keep-layout`, or copy the relevant subfolder directly as shown in `README.md`.)*

---

## 3. Architecture Overview

### Desktop (KDE Plasma 6 + Wayland + Kvantum + SDDM)
1. **Global Theme & `kdedefaults`:**
   - Plasma cascades `~/.config/` -> `~/.config/kdedefaults/` (via `XDG_CONFIG_DIRS`) -> `/etc/xdg/`.
   - `kde/config/kdedefaults/` sets `ColorScheme=Sweet`, `Icons=candy-icons`, `widgetStyle=kvantum`, `cursorTheme=Sweet-cursors`, and `plasmarc` `name=Sweet`.
   - `kde/config/kdeglobals` sets `LookAndFeelPackage=Sweet`, `DefaultDarkLookAndFeel=Sweet`, `DefaultLightLookAndFeel=Sweet`, `Sweet` RGB colors, and `TerminalApplication=/usr/bin/ghostty --gtk-single-instance=true`.
2. **Qt5 + Qt6 Uniformity:**
   - Qt6 uses `kvantum` (`/usr/lib/qt6/plugins/styles/libkvantum.so`) with `Sweet`.
   - Qt5 uses `kvantum-qt5` (`/usr/lib/qt/plugins/styles/libkvantum.so`) + `plasma5-integration` (`/usr/lib/qt/plugins/platformthemes/KDEPlasmaPlatformTheme5.so`) so Qt5 apps read KDE's `widgetStyle=kvantum` and `Sweet` colors automatically.
3. **GTK 2/3/4 Sync:**
   - Managed automatically on Plasma login by `kde-gtk-config` (`breeze-gtk` + generated `~/.config/gtk-3.0/colors.css` and `window_decorations.css` with `Sweet-Dark-transparent` SVGs). Do **not** overwrite `~/.config/gtk-3.0/` manually.
4. **KWin Decorations & Night Light:**
   - Merged non-destructively into `~/.config/kwinrc` via `kwriteconfig6`: `org.kde.kwin.aurorae.v2`, `__aurorae__svg__Sweet-Dark-transparent`, `ButtonsOnLeft=MES`, `NightColor` (`3800K` constant), `Effect-overview` (`BorderActivate=5`), `slideEnabled=false`.
5. **Splash Screen:** `~/.config/ksplashrc` sets `Theme=archsimpleblue` (inheriting `Engine=KSplashQML` from `kdedefaults/ksplashrc`).
6. **Lock Screen (`Win+L`) — Upgrade-Safe Overlay Pattern:**
   - Only the 2 customized QML files (`LockScreenUi.qml`, `MainBlock.qml`) live in `kde/local/plasma/lockscreen-override/`.
   - `install.sh` copies `/usr/share/plasma/shells/org.kde.plasma.desktop` from the **target machine's installed Plasma version** to `~/.local/share/plasma/shells/org.kde.plasma.desktop` and overlays only `contents/lockscreen/{LockScreenUi.qml,MainBlock.qml}`.
   - Background is set in `~/.config/kscreenlockerrc` (`Autolock=false`, `Timeout=0`, `Image=/usr/share/sddm/themes/sddm-astronaut-theme/Backgrounds/cyberpunk_blue.png`).
7. **SDDM Login Screen:**
   - Uses Wayland greeter (`sddm/etc/sddm.conf.d/10-wayland.conf`), `sddm-astronaut-theme` (`Themes/cyberpunk_blue.conf` with intentional `DateFormat="M/dd 2077"`), `KogniGear.ttf` in `/usr/share/fonts/`, and `Sweet-cursors` in `/usr/share/icons/Sweet-cursors/` (world-readable for the `sddm` UID).
8. **Wallpapers & Top-Bar Toggle:**
   - Installed to `~/.local/share/wallpapers/my-arch-setup/{arch_fill.png,arch_outline.png}`.
   - Top panel widget `com.github.configurable_button` toggles between them via `plasma-apply-wallpaperimage`.

### Terminal, Fonts & CLI Tools (`terminal/`)
1. **Required CLI & Font Packages:** `ghostty`, `tmux`, `starship`, `fastfetch`, `zoxide`, `eza`, `fzf`, `micro`, `ttf-hack`, `ttf-jetbrains-mono-nerd`, `git`.
2. **Fonts:** Ghostty uses `Hack` (`ttf-hack`), while `ttf-jetbrains-mono-nerd` (`JetBrainsMono Nerd Font`) provides Nerd Font glyph fallback for Starship (``, ``/``, ``, ``, ``), Tmux tabs, and `eza --icons=always`.
3. **Ghostty (`~/.config/ghostty/`):** `config` (`theme = arch-glow`, `gtk-titlebar-style = tabs`, `gtk-custom-css = ~/.config/ghostty/tabs.css`, 93% opacity + blur, `Hack` 14pt, `initial-command = fastfetch; exec $SHELL -l`), `themes/arch-glow`, `tabs.css`, and optional `shaders/cursor_tail.glsl`.
4. **Tmux (`~/.tmux.conf`):** `osyx: kyanite` cyan 2-line bottom statusline, 50k history, mouse enabled, TPM plugins (`tpm`, `tmux-resurrect`, `tmux-continuum`, `tmux-better-mouse-mode`).
5. **Starship (`~/.config/starship.toml`), Fastfetch (`~/.config/fastfetch/config.jsonc`) & Micro (`~/.config/micro/`):** Two-line pill prompt, Arch summary, and `micro` (`material-tc` colorscheme, `mkparents`, `softwrap`/`wordwrap`, `Alt-z` wrap toggle, `EDITOR=micro`).
6. **Bash Auto-Configuration (`terminal/bash/`):**
   - `terminal/bash/bashrc-tools.sh`: idempotent `# >>> my-arch-setup >>>` block configuring `zoxide init --cmd cd bash`, `eza` aliases (`ls`/`ll`/`la`/`lla`), `/usr/share/fzf/{key-bindings,completion}.bash`, persistent deduplicated history (`100000` + `PROMPT_COMMAND`), and `starship init bash`.
   - `terminal/bash/bashrc`: full standalone clean `.bashrc` template (used with `--replace-bashrc` or when `~/.bashrc` does not exist).

---

## 4. Workflows for Agents

### A. Fresh Arch Linux Install
1. Review `VERSIONS.md` and preview changes:
   ```bash
   ./install.sh --dry-run
   ```
2. Run the full installer (add `--replace-bashrc` if starting from a clean home):
   ```bash
   ./install.sh --all
   ```
3. Enable SDDM if fresh Arch install (`systemctl is-enabled sddm` -> if disabled, `sudo systemctl enable sddm`).
4. Run `./verify.sh` and resolve any `[FAIL]` items.
5. Advise the user to log out/in (or reboot for SDDM).

### B. Post-System-Upgrade Repair (`pacman -Syu`)
When the user says *"I upgraded Arch/Plasma and something broke or reverted"*, follow this diagnostic order:

1. Run `./verify.sh` **first** to identify exactly what drifted.
2. **If `verify.sh` warns about Plasma shell drift** (after `plasma-desktop` / `plasma-workspace` upgrades):
   - Diff `kde/local/plasma/lockscreen-override/` against the newly upgraded system files to verify no QML API / `ScreenLocker` import signature broke:
     ```bash
     diff -u /usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen/LockScreenUi.qml kde/local/plasma/lockscreen-override/LockScreenUi.qml
     diff -u /usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen/MainBlock.qml kde/local/plasma/lockscreen-override/MainBlock.qml
     ```
   - If compatible, run `./install.sh --restore-lockscreen`; if Plasma changed QML APIs in a future major release, port the visual customizations onto the new upstream files first.
3. **If SDDM reverted or cursor broke** (after `sddm` updates or theme scripts):
   - Ensure `/etc/sddm.conf` does not exist and run `./install.sh --restore-sddm`.
4. **If window decorations or Kvantum styling reverted:**
   - Check `kwinrc` (`library=org.kde.kwin.aurorae.v2`) and `pacman -Q kvantum kvantum-qt5 plasma5-integration`, then run `./install.sh --kde-only --user-only --keep-layout`.
5. **If Ghostty fails validation (`ghostty +validate-config`) after an upgrade:**
   - Check deprecated keys in `terminal/ghostty/config` or GTK CSS selectors in `terminal/ghostty/tabs.css` via `ghostty +show-config --default`.
6. **If Tmux plugins, Nerd Font glyphs, or CLI shell tools broke:**
   - Run `~/.tmux/plugins/tpm/bin/install_plugins`, verify `ttf-jetbrains-mono-nerd` + `fc-cache -f`, and run `./install.sh --terminal-only --skip-packages`.

---

## 5. Verification Checklist

Before reporting completion to the user:
- `./verify.sh` exits `0` with `0 failed`.
- No `/etc/sddm.conf` conflict exists.
- `sddm` user / world-read permissions allow reading `/usr/share/icons/Sweet-cursors/index.theme`.
- `fc-match -v KogniGear`, `fc-match -v Hack`, and `fc-match -v "Hack:charset=f303"` (Nerd Font) resolve cleanly.
- `ghostty +validate-config` exits `0`.
