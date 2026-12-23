#!/usr/bin/env bash
set -u

here="$(cd "$(dirname "$0")" && pwd)"
cfg="$HOME/.config"
stamp="$(date +%Y%m%d-%H%M%S)"
backup_root="$HOME/.local/share/rice-backup"

c_dim=$'\e[2m'; c_b=$'\e[1m'; c_r=$'\e[0m'; c_red=$'\e[31m'
say()  { printf '  %s%s%s  %s\n' "$c_b" "$1" "$c_r" "$2"; }
note() { printf '  %s%s%s\n' "$c_dim" "$*" "$c_r"; }
die()  { printf '  %serror%s  %s\n' "$c_red" "$c_r" "$*" >&2; exit 1; }

PKGS=(
    hyprland hypridle hyprpicker hyprpolkitagent xdg-desktop-portal-hyprland
    quickshell qt6-multimedia qt6-svg
    pipewire wireplumber playerctl brightnessctl
    networkmanager bluez bluez-utils
    grim slurp wl-clipboard cliphist satty libnotify
    jq imagemagick ffmpeg cava fastfetch curl
    alacritty thunar
    papirus-icon-theme bibata-cursor-theme adw-gtk-theme
    ttf-jetbrains-mono-nerd inter-font
)

restore() {
    [ -d "$backup_root" ] || die "no backup found in $backup_root"
    last="$(ls -1 "$backup_root" | sort | tail -1)"
    [ -n "$last" ] || die "no backup found in $backup_root"
    say restore "$backup_root/$last"
    for d in quickshell hypr; do
        if [ -e "$backup_root/$last/$d" ]; then
            rm -rf "${cfg:?}/$d"
            cp -a "$backup_root/$last/$d" "$cfg/$d"
            note "$d restored"
        fi
    done
    say done "log out and back in"
    exit 0
}

install_deps() {
    command -v pacman >/dev/null || die "this rice targets arch (pacman not found)"
    missing=()
    for p in "${PKGS[@]}"; do pacman -Qq "$p" >/dev/null 2>&1 || missing+=("$p"); done
    if [ ${#missing[@]} -eq 0 ]; then say deps "all good"; return; fi
    say deps "missing: ${missing[*]}"
    read -rp "  install them now? [Y/n] " a
    case "${a:-y}" in n|N) note "skipped, install them yourself"; return ;; esac
    repo=(); aur=()
    for p in "${missing[@]}"; do
        if pacman -Si "$p" >/dev/null 2>&1; then repo+=("$p"); else aur+=("$p"); fi
    done
    [ ${#repo[@]} -gt 0 ] && sudo pacman -S --needed "${repo[@]}"
    if [ ${#aur[@]} -gt 0 ]; then
        helper=""
        for h in paru yay; do command -v "$h" >/dev/null && { helper=$h; break; }; done
        if [ -n "$helper" ]; then "$helper" -S --needed "${aur[@]}"
        else note "no aur helper found, grab these by hand: ${aur[*]}"; fi
    fi
}

backup() {
    dest="$backup_root/$stamp"
    for d in quickshell hypr; do
        if [ -e "$cfg/$d" ]; then
            mkdir -p "$dest"
            cp -a "$cfg/$d" "$dest/$d"
        fi
    done
    [ -d "$dest" ] && say backup "$dest" || true
}

copy_config() {
    mkdir -p "$cfg"
    for d in quickshell hypr; do
        rm -rf "${cfg:?}/$d"
        cp -a "$here/config/$d" "$cfg/$d"
    done
    grep -rlI '@HOME@' "$cfg/quickshell" "$cfg/hypr" 2>/dev/null | while read -r f; do
        sed -i "s#@HOME@#$HOME#g" "$f"
    done
    for p in "$cfg"/quickshell/presets/*/; do
        mkdir -p "$p/state"
        cp -f "$p"defaults/* "$p/state/" 2>/dev/null || true
    done
    echo capsule > "$cfg/quickshell/shared/preset"
    cp -f "$cfg/quickshell/presets/capsule/defaults/wallpaper.txt" "$cfg/quickshell/shared/wallpaper.txt"
    cp -f "$cfg/quickshell/presets/capsule/defaults/rice.conf" "$cfg/quickshell/shared/rice.conf" 2>/dev/null || true
    cp -f "$cfg/quickshell/presets/capsule/hypr.lua" "$cfg/hypr/preset.lua"
    find "$cfg/quickshell" "$cfg/hypr" -name '*.sh' -exec chmod +x {} +
    say config "copied to $cfg/{quickshell,hypr}"
}

main() {
    case "${1:-}" in
        --restore) restore ;;
        -h|--help) printf '  ./install.sh            install everything\n  ./install.sh --no-deps  only copy the config\n  ./install.sh --restore  put your previous config back\n'; exit 0 ;;
    esac
    printf '\n  %sλ azfasty/dotfiles%s\n\n' "$c_b" "$c_r"
    [ "${1:-}" = "--no-deps" ] || install_deps
    backup
    copy_config
    bash "$here/walls/fetch.sh"
    if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        bash "$cfg/hypr/scripts/rice.sh" apply >/dev/null 2>&1 || true
        hyprctl reload >/dev/null 2>&1 || true
        pkill -x qs 2>/dev/null; sleep 0.5
        setsid -f qs -n >/dev/null 2>&1
        say live "reloaded hyprland + restarted the shell"
    else
        note "start hyprland and you're in"
    fi
    printf '\n  %sdone.%s super+shift+t → presets · super+w → walls · binds are in the readme\n\n' "$c_b" "$c_r"
}

main "$@"
