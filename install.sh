#!/usr/bin/env bash
set -euo pipefail

# Idempotent installer & post-upgrade restorer for my-arch-setup
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.local/share/my-arch-setup-backups/$(date +%Y%m%d-%H%M%S)"
WALLPAPER_DIR="$HOME/.local/share/wallpapers/my-arch-setup"

DO_PACKAGES=1
DO_USER_KDE=1
DO_LAYOUT=1
DO_LOCKSCREEN=1
DO_SDDM=1
DO_TERMINAL=1
DO_TPM=1
DO_BASHRC=1
REPLACE_BASHRC=0
DRY_RUN=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Installs or restores the full Arch Linux + KDE Plasma 6 + Wayland + SDDM + Terminal/Shell setup.

Options:
  --all                 Full install/restore (packages, KDE, layout, lockscreen, SDDM, terminal) [default]
  --kde-only            Apply KDE/SDDM/lockscreen setup only (skip terminal/shell configs)
  --terminal-only       Apply Ghostty/Tmux/Starship/Fastfetch/zoxide/eza/fzf + ~/.bashrc setup only
  --user-only           Apply only user-level ~/.config and ~/.local/share items (no sudo/SDDM/pacman)
  --restore-lockscreen  Re-sync ~/.local/share/plasma/shells/org.kde.plasma.desktop from system + overlay custom QMLs
  --restore-sddm        Restore only SDDM configs, cyberpunk_blue theme, Sweet-cursors, and KogniGear font (uses sudo)
  --keep-layout         Apply KDE theme settings without overwriting plasma-org.kde.plasma.desktop-appletsrc / plasmashellrc
  --replace-bashrc      Replace ~/.bashrc with the clean template terminal/bash/bashrc (backs up existing)
  --skip-packages       Skip pacman package installation
  --skip-tpm            Skip cloning/updating tmux TPM plugins
  --no-bashrc           Do not modify ~/.bashrc
  --dry-run             Print actions without making changes
  -h, --help            Show this help
EOF
}

if [[ $# -gt 0 ]]; then
    case "$1" in
        --restore-lockscreen|--restore-sddm|--terminal-only)
            DO_PACKAGES=0; DO_USER_KDE=0; DO_LAYOUT=0; DO_LOCKSCREEN=0; DO_SDDM=0; DO_TERMINAL=0
            if [[ "$1" == "--terminal-only" ]]; then
                DO_PACKAGES=1
            fi
            ;;
    esac
fi

while [[ $# -gt 0 ]]; do
    case "$1" in
        --all)
            DO_PACKAGES=1; DO_USER_KDE=1; DO_LAYOUT=1; DO_LOCKSCREEN=1; DO_SDDM=1; DO_TERMINAL=1
            ;;
        --kde-only)
            DO_TERMINAL=0
            ;;
        --terminal-only)
            DO_USER_KDE=0; DO_LAYOUT=0; DO_LOCKSCREEN=0; DO_SDDM=0; DO_TERMINAL=1
            ;;
        --user-only)
            DO_PACKAGES=0; DO_SDDM=0
            ;;
        --restore-lockscreen)
            DO_LOCKSCREEN=1
            ;;
        --restore-sddm)
            DO_SDDM=1
            ;;
        --keep-layout)
            DO_LAYOUT=0
            ;;
        --replace-bashrc)
            REPLACE_BASHRC=1
            ;;
        --skip-packages)
            DO_PACKAGES=0
            ;;
        --skip-tpm)
            DO_TPM=0
            ;;
        --no-bashrc)
            DO_BASHRC=0
            ;;
        --dry-run)
            DRY_RUN=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

run() {
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '[dry-run] %s\n' "$*"
    else
        eval "$@"
    fi
}

sudo_cmd() {
    if [[ $EUID -eq 0 ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

backup_if_exists() {
    local target="$1"
    if [[ -e "$target" || -L "$target" ]]; then
        local rel="${target#$HOME/}"
        local dest="$BACKUP_DIR/$rel"
        if [[ $DRY_RUN -eq 1 ]]; then
            printf '[dry-run] backup %s -> %s\n' "$target" "$dest"
        else
            mkdir -p "$(dirname "$dest")"
            cp -a "$target" "$dest"
        fi
    fi
}

install_packages() {
    local pkgs=()
    if [[ $DO_USER_KDE -eq 1 || $DO_SDDM -eq 1 ]]; then
        pkgs+=(
            plasma-desktop plasma-workspace kwin aurorae
            breeze breeze-gtk kde-gtk-config ocean-sound-theme knighttime
            kvantum kvantum-qt5 plasma5-integration
            sddm sddm-kcm
            qt6-multimedia qt6-svg qt6-5compat
            noto-fonts noto-fonts-cjk noto-fonts-emoji
        )
    fi
    if [[ $DO_TERMINAL -eq 1 ]]; then
        pkgs+=(
            ghostty tmux starship fastfetch
            zoxide eza fzf micro
            ttf-hack ttf-jetbrains-mono-nerd git
        )
    fi
    [[ ${#pkgs[@]} -eq 0 ]] && return

    echo "==> Installing required Arch packages..."
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '[dry-run] sudo pacman -S --needed %s\n' "${pkgs[*]}"
    else
        sudo_cmd pacman -S --needed --noconfirm "${pkgs[@]}"
    fi
}

install_user_kde() {
    echo "==> Installing user KDE themes, icons, cursors, Kvantum, wallpapers, and configs..."
    run "mkdir -p '$HOME/.config/kdedefaults' '$HOME/.config/Kvantum' '$HOME/.local/share/icons' '$HOME/.icons' '$HOME/.local/share/aurorae/themes' '$HOME/.local/share/color-schemes' '$HOME/.local/share/plasma/look-and-feel' '$HOME/.local/share/plasma/desktoptheme' '$HOME/.local/share/plasma/plasmoids' '$HOME/.local/share/fonts' '$WALLPAPER_DIR'"

    run "cp -a '$REPO_DIR/assets/wallpapers/arch_fill.png' '$REPO_DIR/assets/wallpapers/arch_outline.png' '$REPO_DIR/sddm/themes/sddm-astronaut-theme/Backgrounds/cyberpunk_blue.png' '$WALLPAPER_DIR/'"
    run "cp -a '$REPO_DIR/assets/fonts/KogniGear.ttf' '$HOME/.local/share/fonts/'"

    run "cp -a '$REPO_DIR/kde/local/icons/candy-icons' '$HOME/.local/share/icons/'"
    run "cp -a '$REPO_DIR/kde/local/icons/Sweet-cursors' '$HOME/.icons/'"
    run "cp -a '$REPO_DIR/kde/local/aurorae/Sweet-Dark' '$REPO_DIR/kde/local/aurorae/Sweet-Dark-transparent' '$HOME/.local/share/aurorae/themes/'"
    run "cp -a '$REPO_DIR/kde/local/color-schemes/Sweet.colors' '$HOME/.local/share/color-schemes/'"
    run "cp -a '$REPO_DIR/kde/local/plasma/look-and-feel/Sweet' '$REPO_DIR/kde/local/plasma/look-and-feel/archsimpleblue' '$HOME/.local/share/plasma/look-and-feel/'"
    run "cp -a '$REPO_DIR/kde/local/plasma/desktoptheme/Sweet' '$HOME/.local/share/plasma/desktoptheme/'"
    run "cp -a '$REPO_DIR/kde/local/plasma/plasmoids/com.github.configurable_button' '$HOME/.local/share/plasma/plasmoids/'"

    backup_if_exists "$HOME/.config/Kvantum/kvantum.kvconfig"
    run "cp -a '$REPO_DIR/kde/config/Kvantum/Sweet' '$HOME/.config/Kvantum/'"
    run "cp -a '$REPO_DIR/kde/config/Kvantum/kvantum.kvconfig' '$HOME/.config/Kvantum/'"

    backup_if_exists "$HOME/.config/kdedefaults"
    backup_if_exists "$HOME/.config/kdeglobals"
    backup_if_exists "$HOME/.config/ksplashrc"
    backup_if_exists "$HOME/.config/kscreenlockerrc"
    backup_if_exists "$HOME/.config/plasmarc"

    run "cp -a '$REPO_DIR/kde/config/kdedefaults/'* '$HOME/.config/kdedefaults/'"
    run "cp -a '$REPO_DIR/kde/config/kdeglobals' '$HOME/.config/kdeglobals'"
    run "cp -a '$REPO_DIR/kde/config/ksplashrc' '$HOME/.config/ksplashrc'"
    run "cp -a '$REPO_DIR/kde/config/plasmarc' '$HOME/.config/plasmarc'"

    if [[ $DO_SDDM -eq 1 || -f /usr/share/sddm/themes/sddm-astronaut-theme/Backgrounds/cyberpunk_blue.png ]]; then
        run "cp -a '$REPO_DIR/kde/config/kscreenlockerrc' '$HOME/.config/kscreenlockerrc'"
    else
        if [[ $DRY_RUN -eq 1 ]]; then
            printf '[dry-run] write %s/kscreenlockerrc pointing to %s/cyberpunk_blue.png\n' "$HOME/.config" "$WALLPAPER_DIR"
        else
            sed "s|/usr/share/sddm/themes/sddm-astronaut-theme/Backgrounds/cyberpunk_blue.png|$WALLPAPER_DIR/cyberpunk_blue.png|" \
                "$REPO_DIR/kde/config/kscreenlockerrc" > "$HOME/.config/kscreenlockerrc"
        fi
    fi

    if command -v kwriteconfig6 >/dev/null 2>&1; then
        backup_if_exists "$HOME/.config/kwinrc"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group Desktops --key Number 2"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group Desktops --key Rows 1"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group Effect-overview --key BorderActivate 5"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group NightColor --key Active true"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group NightColor --key Mode Constant"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group NightColor --key NightTemperature 3800"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group Plugins --key slideEnabled false"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group org.kde.kdecoration2 --key ButtonsOnLeft MES"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae.v2"
        run "kwriteconfig6 --file '$HOME/.config/kwinrc' --group org.kde.kdecoration2 --key theme __aurorae__svg__Sweet-Dark-transparent"
    else
        echo "WARNING: kwriteconfig6 not found; skipping kwinrc merge." >&2
    fi

    if [[ $DO_LAYOUT -eq 1 ]]; then
        echo "==> Applying panel & wallpaper layout..."
        backup_if_exists "$HOME/.config/plasmashellrc"
        backup_if_exists "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
        run "cp -a '$REPO_DIR/kde/config/plasmashellrc' '$HOME/.config/plasmashellrc'"
        if [[ $DRY_RUN -eq 1 ]]; then
            printf '[dry-run] render appletsrc template -> %s/.config/plasma-org.kde.plasma.desktop-appletsrc\n' "$HOME"
        else
            sed "s|__WALLPAPER_DIR__|$WALLPAPER_DIR|g" \
                "$REPO_DIR/kde/config/plasma-org.kde.plasma.desktop-appletsrc.tpl" \
                > "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
        fi
    fi

    if command -v fc-cache >/dev/null 2>&1; then
        run "fc-cache -f '$HOME/.local/share/fonts'"
    fi
}

install_lockscreen_override() {
    echo "==> Syncing Plasma shell from system and overlaying custom lockscreen QML..."
    local sys_shell="/usr/share/plasma/shells/org.kde.plasma.desktop"
    local user_shell="$HOME/.local/share/plasma/shells/org.kde.plasma.desktop"

    if [[ ! -d "$sys_shell" ]]; then
        echo "ERROR: $sys_shell not found (install plasma-desktop first)." >&2
        exit 1
    fi

    backup_if_exists "$user_shell"
    run "mkdir -p '$HOME/.local/share/plasma/shells'"
    run "rm -rf '$user_shell'"
    run "cp -a '$sys_shell' '$user_shell'"
    run "cp -a '$REPO_DIR/kde/local/plasma/lockscreen-override/LockScreenUi.qml' '$REPO_DIR/kde/local/plasma/lockscreen-override/MainBlock.qml' '$user_shell/contents/lockscreen/'"
}

install_sddm() {
    echo "==> Installing system SDDM config, cyberpunk_blue theme, Sweet-cursors, and KogniGear font..."
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '[dry-run] sudo install KogniGear.ttf, Sweet-cursors, sddm-astronaut-theme, and /etc/sddm.conf.d/*\n'
        printf '[dry-run] sudo rm -f /etc/sddm.conf\n'
        return
    fi

    sudo_cmd mkdir -p /etc/sddm.conf.d /usr/share/sddm/themes /usr/share/icons /usr/share/fonts
    sudo_cmd cp -a "$REPO_DIR/assets/fonts/KogniGear.ttf" /usr/share/fonts/KogniGear.ttf
    sudo_cmd chmod 644 /usr/share/fonts/KogniGear.ttf
    sudo_cmd fc-cache -f /usr/share/fonts

    sudo_cmd rm -rf /usr/share/icons/Sweet-cursors
    sudo_cmd cp -a "$REPO_DIR/kde/local/icons/Sweet-cursors" /usr/share/icons/Sweet-cursors
    sudo_cmd chown -R root:root /usr/share/icons/Sweet-cursors
    sudo_cmd chmod -R u+rwX,go+rX,go-w /usr/share/icons/Sweet-cursors

    sudo_cmd rm -rf /usr/share/sddm/themes/sddm-astronaut-theme
    sudo_cmd cp -a "$REPO_DIR/sddm/themes/sddm-astronaut-theme" /usr/share/sddm/themes/sddm-astronaut-theme
    sudo_cmd chown -R root:root /usr/share/sddm/themes/sddm-astronaut-theme
    sudo_cmd chmod -R u+rwX,go+rX,go-w /usr/share/sddm/themes/sddm-astronaut-theme

    sudo_cmd cp -a "$REPO_DIR/sddm/etc/sddm.conf.d/"* /etc/sddm.conf.d/
    sudo_cmd chown root:root /etc/sddm.conf.d/10-wayland.conf /etc/sddm.conf.d/kde_settings.conf /etc/sddm.conf.d/virtualkbd.conf
    sudo_cmd chmod 644 /etc/sddm.conf.d/10-wayland.conf /etc/sddm.conf.d/kde_settings.conf /etc/sddm.conf.d/virtualkbd.conf

    sudo_cmd rm -f /etc/sddm.conf
}

configure_bashrc() {
    local bashrc="$HOME/.bashrc"
    if [[ $REPLACE_BASHRC -eq 1 || ! -f "$bashrc" ]]; then
        echo "==> Installing clean ~/.bashrc from terminal/bash/bashrc..."
        backup_if_exists "$bashrc"
        run "cp -a '$REPO_DIR/terminal/bash/bashrc' '$bashrc'"
        return
    fi

    if grep -q '# >>> my-arch-setup >>>' "$bashrc"; then
        echo "==> Updating existing my-arch-setup block in ~/.bashrc..."
        backup_if_exists "$bashrc"
        if [[ $DRY_RUN -eq 1 ]]; then
            printf '[dry-run] update # >>> my-arch-setup >>> block in %s\n' "$bashrc"
        else
            python3 - "$bashrc" "$REPO_DIR/terminal/bash/bashrc-tools.sh" <<'PY'
import sys
bashrc_path, snippet_path = sys.argv[1], sys.argv[2]
with open(bashrc_path, "r", encoding="utf-8") as f:
    src = f.read()
with open(snippet_path, "r", encoding="utf-8") as f:
    block = f.read().rstrip()
start_tag = "# >>> my-arch-setup >>>"
end_tag = "# <<< my-arch-setup <<<"
s = src.index(start_tag)
e = src.index(end_tag) + len(end_tag)
out = src[:s] + block + src[e:]
with open(bashrc_path, "w", encoding="utf-8") as f:
    f.write(out)
PY
        fi
    elif grep -q 'starship init bash' "$bashrc" && grep -q 'zoxide init' "$bashrc" && grep -q 'eza' "$bashrc" && grep -q 'fzf' "$bashrc"; then
        echo "==> ~/.bashrc already configures zoxide, eza, fzf, and starship."
    else
        echo "==> Appending shell tools config block to ~/.bashrc..."
        backup_if_exists "$bashrc"
        if [[ $DRY_RUN -eq 1 ]]; then
            printf '[dry-run] append %s to %s\n' "$REPO_DIR/terminal/bash/bashrc-tools.sh" "$bashrc"
        else
            printf '\n' >> "$bashrc"
            cat "$REPO_DIR/terminal/bash/bashrc-tools.sh" >> "$bashrc"
        fi
    fi
}

install_terminal() {
    echo "==> Installing Ghostty, Tmux, Starship, Fastfetch, and Micro configs..."
    backup_if_exists "$HOME/.config/ghostty"
    backup_if_exists "$HOME/.tmux.conf"
    backup_if_exists "$HOME/.config/starship.toml"
    backup_if_exists "$HOME/.config/fastfetch/config.jsonc"
    backup_if_exists "$HOME/.config/micro/settings.json"
    backup_if_exists "$HOME/.config/micro/bindings.json"

    run "mkdir -p '$HOME/.config/ghostty/themes' '$HOME/.config/ghostty/shaders' '$HOME/.config/fastfetch' '$HOME/.config/micro'"
    run "cp -a '$REPO_DIR/terminal/ghostty/config' '$REPO_DIR/terminal/ghostty/tabs.css' '$HOME/.config/ghostty/'"
    run "cp -a '$REPO_DIR/terminal/ghostty/themes/arch-glow' '$HOME/.config/ghostty/themes/'"
    run "cp -a '$REPO_DIR/terminal/ghostty/shaders/cursor_tail.glsl' '$REPO_DIR/terminal/ghostty/shaders/LICENSE' '$HOME/.config/ghostty/shaders/'"
    run "cp -a '$REPO_DIR/terminal/tmux/tmux.conf' '$HOME/.tmux.conf'"
    run "cp -a '$REPO_DIR/terminal/starship/starship.toml' '$HOME/.config/starship.toml'"
    run "cp -a '$REPO_DIR/terminal/fastfetch/config.jsonc' '$HOME/.config/fastfetch/config.jsonc'"
    run "cp -a '$REPO_DIR/terminal/micro/settings.json' '$REPO_DIR/terminal/micro/bindings.json' '$HOME/.config/micro/'"

    if [[ $DO_BASHRC -eq 1 ]]; then
        configure_bashrc
    fi

    if [[ $DO_TPM -eq 1 ]]; then
        local tpm_dir="$HOME/.tmux/plugins/tpm"
        if [[ ! -d "$tpm_dir" ]]; then
            echo "==> Cloning tmux plugin manager (TPM)..."
            run "mkdir -p '$HOME/.tmux/plugins'"
            run "git clone https://github.com/tmux-plugins/tpm '$tpm_dir'"
        fi
        if [[ $DRY_RUN -eq 0 && -x "$tpm_dir/bin/install_plugins" ]]; then
            echo "==> Installing tmux plugins via TPM..."
            "$tpm_dir/bin/install_plugins" || echo "WARNING: TPM install_plugins failed (check network or press prefix + I inside tmux)." >&2
        fi
    fi
}

[[ $DO_PACKAGES -eq 1 ]] && install_packages
[[ $DO_USER_KDE -eq 1 ]] && install_user_kde
[[ $DO_LOCKSCREEN -eq 1 ]] && install_lockscreen_override
[[ $DO_SDDM -eq 1 ]] && install_sddm
[[ $DO_TERMINAL -eq 1 ]] && install_terminal

if [[ $DRY_RUN -eq 0 && $DO_USER_KDE -eq 1 ]] && command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 >/dev/null 2>&1 || true
fi

echo ""
echo "Done! Run ./verify.sh to audit your configuration."
if [[ -d "$BACKUP_DIR" ]]; then
    echo "Backups saved to: $BACKUP_DIR"
fi
echo "Tip: Log out and log back in (or restart plasmashell/kwin) to refresh all KDE/GTK changes, and run 'source ~/.bashrc' in existing shells."
