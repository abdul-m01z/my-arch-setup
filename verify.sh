#!/usr/bin/env bash
set -uo pipefail

# Non-destructive verification & post-upgrade audit for my-arch-setup
PASS=0
WARN=0
FAIL=0

ok()   { printf '  [OK]   %s\n' "$*"; PASS=$((PASS + 1)); }
warn() { printf '  [WARN] %s\n' "$*"; WARN=$((WARN + 1)); }
err()  { printf '  [FAIL] %s\n' "$*"; FAIL=$((FAIL + 1)); }

check_file() {
    local path="$1" label="${2:-$1}"
    if [[ -e "$path" ]]; then ok "$label"; else err "Missing: $path"; fi
}

check_grep() {
    local file="$1" pattern="$2" label="$3"
    if [[ -f "$file" ]] && grep -qE "$pattern" "$file"; then
        ok "$label"
    else
        err "$label ($file missing '$pattern')"
    fi
}

echo "=== 1. Core Packages ==="
for pkg in plasma-desktop plasma-workspace kwin aurorae kvantum kvantum-qt5 plasma5-integration breeze breeze-gtk kde-gtk-config ocean-sound-theme knighttime sddm sddm-kcm ghostty tmux starship fastfetch zoxide eza fzf micro ttf-hack ttf-jetbrains-mono-nerd; do
    if ver=$(pacman -Q "$pkg" 2>/dev/null); then
        ok "$ver"
    else
        err "Package not installed: $pkg"
    fi
done

echo "=== 2. Qt5 & Qt6 Style/Platform Plugins ==="
check_file /usr/lib/qt6/plugins/styles/libkvantum.so "Qt6 Kvantum plugin"
check_file /usr/lib/qt/plugins/styles/libkvantum.so "Qt5 Kvantum plugin"
check_file /usr/lib/qt6/plugins/platformthemes/KDEPlasmaPlatformTheme6.so "Qt6 Plasma PlatformTheme"
check_file /usr/lib/qt/plugins/platformthemes/KDEPlasmaPlatformTheme5.so "Qt5 Plasma PlatformTheme"

echo "=== 3. User KDE, Kvantum, Splash & Lockscreen Configs ==="
check_grep "$HOME/.config/kdeglobals" '^LookAndFeelPackage=Sweet$' "kdeglobals LookAndFeelPackage=Sweet"
check_grep "$HOME/.config/kdeglobals" '^DefaultDarkLookAndFeel=Sweet$' "kdeglobals DefaultDarkLookAndFeel=Sweet"
check_grep "$HOME/.config/kdeglobals" '^DefaultLightLookAndFeel=Sweet$' "kdeglobals DefaultLightLookAndFeel=Sweet"
check_grep "$HOME/.config/kdedefaults/kdeglobals" '^widgetStyle=kvantum$' "kdedefaults widgetStyle=kvantum"
check_grep "$HOME/.config/kdedefaults/kdeglobals" '^Theme=candy-icons$' "kdedefaults Icons=candy-icons"
check_grep "$HOME/.config/kdedefaults/kcminputrc" '^cursorTheme=Sweet-cursors$' "kdedefaults cursorTheme=Sweet-cursors"
check_grep "$HOME/.config/kdedefaults/plasmarc" '^name=Sweet$' "kdedefaults Plasma style=Sweet"
check_grep "$HOME/.config/Kvantum/kvantum.kvconfig" '^theme=Sweet$' "Kvantum theme=Sweet"
check_grep "$HOME/.config/ksplashrc" '^Theme=archsimpleblue$' "Splash Theme=archsimpleblue"
check_grep "$HOME/.config/kwinrc" '^library=org\.kde\.kwin\.aurorae\.v2$' "KWin aurorae.v2"
check_grep "$HOME/.config/kwinrc" '^theme=__aurorae__svg__Sweet-Dark-transparent$' "KWin decoration Sweet-Dark-transparent"

echo "=== 4. Theme Assets & Fonts ==="
check_file "$HOME/.local/share/plasma/look-and-feel/Sweet/metadata.json" "Sweet Global Theme"
check_file "$HOME/.local/share/plasma/desktoptheme/Sweet/metadata.desktop" "Sweet Desktop Theme"
check_file "$HOME/.local/share/color-schemes/Sweet.colors" "Sweet Color Scheme"
check_file "$HOME/.local/share/aurorae/themes/Sweet-Dark-transparent/Sweet-Dark-transparentrc" "Sweet-Dark-transparent Aurorae"
check_file "$HOME/.local/share/icons/candy-icons/index.theme" "candy-icons"
check_file "$HOME/.icons/Sweet-cursors/index.theme" "Sweet-cursors (user)"
check_file "$HOME/.local/share/plasma/look-and-feel/archsimpleblue/contents/splash/Splash.qml" "archsimpleblue Splash"
check_file "$HOME/.local/share/plasma/plasmoids/com.github.configurable_button/metadata.json" "configurable_button widget"
kogni_fam=$(fc-match -f '%{family}\n' KogniGear 2>/dev/null || true)
if printf '%s' "$kogni_fam" | grep -qi 'KogniGear'; then
    ok "Fontconfig resolves KogniGear ($kogni_fam)"
else
    err "KogniGear font not resolved by fontconfig"
fi

echo "=== 5. Lockscreen Override & Upstream Drift Check ==="
SYS_SHELL="/usr/share/plasma/shells/org.kde.plasma.desktop"
USR_SHELL="$HOME/.local/share/plasma/shells/org.kde.plasma.desktop"
check_file "$USR_SHELL/contents/lockscreen/LockScreenUi.qml" "Custom LockScreenUi.qml"
check_file "$USR_SHELL/contents/lockscreen/MainBlock.qml" "Custom MainBlock.qml"
if [[ -d "$SYS_SHELL" && -d "$USR_SHELL" ]]; then
    DRIFT=$(diff -rq "$USR_SHELL" "$SYS_SHELL" 2>/dev/null | grep -vE 'lockscreen/(LockScreenUi|MainBlock)\.qml differ' || true)
    if [[ -z "$DRIFT" ]]; then
        ok "Local Plasma shell matches upstream outside LockScreenUi.qml/MainBlock.qml"
    else
        warn "Upstream Plasma shell drifted outside lockscreen QMLs (run ./install.sh --restore-lockscreen):"
        printf '%s\n' "$DRIFT" | sed 's/^/         /'
    fi
fi

echo "=== 6. SDDM Configuration & Permissions ==="
if [[ -e /etc/sddm.conf ]]; then
    warn "/etc/sddm.conf exists and overrides /etc/sddm.conf.d/ (run ./install.sh --restore-sddm)"
else
    ok "No conflicting /etc/sddm.conf"
fi
check_grep /etc/sddm.conf.d/kde_settings.conf '^Current=sddm-astronaut-theme$' "SDDM Current=sddm-astronaut-theme"
check_grep /etc/sddm.conf.d/kde_settings.conf '^CursorTheme=Sweet-cursors$' "SDDM CursorTheme=Sweet-cursors"
check_grep /etc/sddm.conf.d/10-wayland.conf '^DisplayServer=wayland$' "SDDM Wayland greeter"
check_grep /usr/share/sddm/themes/sddm-astronaut-theme/metadata.desktop '^ConfigFile=Themes/cyberpunk_blue\.conf$' "SDDM ConfigFile=Themes/cyberpunk_blue.conf"
check_file /usr/share/sddm/themes/sddm-astronaut-theme/Themes/cyberpunk_blue.conf "cyberpunk_blue.conf"
check_file /usr/share/sddm/themes/sddm-astronaut-theme/Backgrounds/cyberpunk_blue.png "cyberpunk_blue.png"
check_file /usr/share/icons/Sweet-cursors/index.theme "Sweet-cursors (system)"

if [[ $EUID -eq 0 ]]; then
    if su -s /bin/sh sddm -c 'test -r /usr/share/icons/Sweet-cursors/index.theme' 2>/dev/null; then
        ok "sddm user can read /usr/share/icons/Sweet-cursors/index.theme"
    else
        err "sddm user cannot read /usr/share/icons/Sweet-cursors/index.theme"
    fi
else
    dir_mode=$(stat -c '%a' /usr/share/icons/Sweet-cursors 2>/dev/null || echo 000)
    file_mode=$(stat -c '%a' /usr/share/icons/Sweet-cursors/index.theme 2>/dev/null || echo 000)
    if [[ $((8#$dir_mode & 5)) -eq 5 && $((8#$file_mode & 4)) -eq 4 ]]; then
        ok "/usr/share/icons/Sweet-cursors is world-readable ($dir_mode/$file_mode) for sddm"
    else
        err "/usr/share/icons/Sweet-cursors permissions ($dir_mode/$file_mode) block sddm"
    fi
fi

echo "=== 7. Terminal & CLI Tools (Ghostty, Tmux, Starship, Fastfetch, Zoxide, Eza, FZF, Micro) ==="
check_file "$HOME/.config/ghostty/config" "Ghostty config"
check_file "$HOME/.config/ghostty/tabs.css" "Ghostty tabs.css"
check_file "$HOME/.config/ghostty/themes/arch-glow" "Ghostty arch-glow theme"
check_file "$HOME/.tmux.conf" "Tmux config (~/.tmux.conf)"
check_file "$HOME/.config/starship.toml" "Starship config"
check_file "$HOME/.config/fastfetch/config.jsonc" "Fastfetch config"
check_file "$HOME/.config/micro/settings.json" "Micro settings.json"
check_file "$HOME/.config/micro/bindings.json" "Micro bindings.json"
if command -v ghostty >/dev/null 2>&1; then
    if ghostty +validate-config >/dev/null 2>&1; then
        ok "ghostty +validate-config passed"
    else
        err "ghostty +validate-config failed"
    fi
fi
hack_fam=$(fc-match -f '%{family}\n' Hack 2>/dev/null || true)
if printf '%s' "$hack_fam" | grep -qi 'Hack'; then
    ok "Fontconfig resolves Hack ($hack_fam)"
else
    err "Hack font not found"
fi
nerd_fam=$(fc-match -f '%{family}\n' "Hack:charset=f303" 2>/dev/null || true)
if printf '%s' "$nerd_fam" | grep -qi 'Nerd'; then
    ok "Nerd Font glyph fallback resolves ($nerd_fam)"
else
    warn "Nerd Font fallback not resolved (Starship/Tmux/eza icons may miss glyphs)"
fi
check_grep "$HOME/.bashrc" 'starship init bash' "~/.bashrc initializes starship"
check_grep "$HOME/.bashrc" 'zoxide init' "~/.bashrc initializes zoxide"
check_grep "$HOME/.bashrc" 'eza' "~/.bashrc aliases eza"
check_grep "$HOME/.bashrc" 'fzf' "~/.bashrc sources fzf keybindings/completion"
check_grep "$HOME/.bashrc" 'EDITOR=micro' "~/.bashrc exports EDITOR=micro"
for p in tpm tmux-resurrect tmux-continuum tmux-better-mouse-mode; do
    if [[ -d "$HOME/.tmux/plugins/$p" ]]; then
        ok "Tmux plugin installed: $p"
    else
        warn "Tmux plugin missing: $HOME/.tmux/plugins/$p"
    fi
done

echo ""
printf 'Summary: %d passed, %d warnings, %d failed\n' "$PASS" "$WARN" "$FAIL"
[[ $FAIL -eq 0 ]]
