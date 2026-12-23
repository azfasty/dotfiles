#!/usr/bin/env bash
set -u

QS="$HOME/.config/quickshell"
PRESETS="$QS/presets"
SHARED="$QS/shared"
ACTIVE_FILE="$SHARED/preset"
RICE="$HOME/.config/hypr/scripts/rice.sh"
HYPR_PRESET="$HOME/.config/hypr/preset.lua"
ARCHIVES="$HOME/.local/share/quickshell-backup/auto"
KEEP_ARCHIVES=15
LOG="${XDG_CACHE_HOME:-$HOME/.cache}/quickshell/shell.log"

die() { printf 'preset.sh: %s\n' "$*" >&2; exit 1; }

type_name() {
    local id=$1
    printf 'Preset%s%s' "$(printf '%s' "${id:0:1}" | tr '[:lower:]' '[:upper:]')" "${id:1}"
}

valid_id() { [[ "$1" =~ ^[a-z][a-z0-9]*$ ]]; }

exists() { valid_id "$1" && [ -f "$PRESETS/$1/$(type_name "$1").qml" ]; }

ids() {
    local d id
    for d in "$PRESETS"/*/; do
        id=$(basename "$d")
        exists "$id" && printf '%s\n' "$id"
    done
}

current() {
    local id
    id=$(tr -d '[:space:]' < "$ACTIVE_FILE" 2>/dev/null)
    exists "$id" && { printf '%s' "$id"; return; }
    printf 'island'
}

conf() {
    grep -m1 "^$2=" "$PRESETS/$1/preset.conf" 2>/dev/null | cut -d= -f2-
}

archive() {
    mkdir -p "$ARCHIVES"
    local f="$ARCHIVES/quickshell-$(date +%Y%m%d-%H%M%S).tar.gz"
    local extra=() p
    for p in .config/hypr/hyprland.lua .config/hypr/scripts/rice.sh .config/hypr/hypridle.conf .config/hypr/preset.lua; do
        [ -e "$HOME/$p" ] && extra+=("$p")
    done
    tar -czf "$f" -C "$HOME" .config/quickshell "${extra[@]}" 2>/dev/null \
        || die "backup failed ($f)"
    ls -1t "$ARCHIVES"/quickshell-*.tar.gz 2>/dev/null | tail -n +$((KEEP_ARCHIVES + 1)) | xargs -r rm -f
    printf '%s\n' "$f"
}

save_state() {
    local st="$PRESETS/$1/state"
    mkdir -p "$st"
    [ -f "$SHARED/rice.conf" ] && cp "$SHARED/rice.conf" "$st/rice.conf"
    [ -f "$SHARED/wallpaper.txt" ] && cp "$SHARED/wallpaper.txt" "$st/wallpaper.txt"
}

LOOK_KEYS="theme autocolor icons cursor anim blur rounding gaps transp widgets"

load_state() {
    local d src k v cur="$SHARED/rice.conf" tmp="$SHARED/rice.conf.tmp"
    src=""
    for d in state defaults; do [ -f "$PRESETS/$1/$d/rice.conf" ] && { src="$PRESETS/$1/$d/rice.conf"; break; }; done
    if [ -n "$src" ]; then
        touch "$cur"
        cp "$cur" "$tmp"
        for k in $LOOK_KEYS; do
            v=$(grep -m1 "^$k=" "$src" | cut -d= -f2-)
            [ -n "$v" ] || continue
            grep -v "^$k=" "$tmp" > "$tmp.2"; printf '%s=%s\n' "$k" "$v" >> "$tmp.2"; mv "$tmp.2" "$tmp"
        done
        mv "$tmp" "$cur"
    fi
    src=""
    for d in state defaults; do [ -f "$PRESETS/$1/$d/wallpaper.txt" ] && { src="$PRESETS/$1/$d/wallpaper.txt"; break; }; done
    [ -n "$src" ] && cp "$src" "$SHARED/wallpaper.txt.tmp" && mv "$SHARED/wallpaper.txt.tmp" "$SHARED/wallpaper.txt"
    return 0
}

regen() {
    local id out="$QS/shell.qml.tmp"
    {
        cat <<'EOF'
import Quickshell
import Quickshell.Io
import QtQuick
import qs.core
EOF
        while read -r id; do printf 'import qs.presets.%s\n' "$id"; done < <(ids)
        cat <<'EOF'

ShellRoot {
    id: shell

    property string active: ""
    FileView {
        path: Quickshell.shellPath("shared/preset")
        blockLoading: true
        printErrors: false
        onLoaded: shell.active = text().trim()
        onLoadFailed: shell.active = "island"
    }

    PresetPicker { current: shell.active }

EOF
        while read -r id; do
            printf '    LazyLoader { active: shell.active === "%s"; %s {} }\n' "$id" "$(type_name "$id")"
        done < <(ids)
        printf '}\n'
    } > "$out" && mv "$out" "$QS/shell.qml"
}

restart_shell() {
    mkdir -p "$(dirname "$LOG")"
    pkill -f '^qs -n$' 2>/dev/null
    for _ in {1..30}; do pgrep -f '^qs -n$' >/dev/null || break; sleep 0.1; done
    (cd "$HOME" && setsid -f qs -n >"$LOG" 2>&1)
}

do_switch() {
    local to=$1 from
    exists "$to" || die "unknown preset: $to (preset.sh list)"
    from=$(current)
    archive >/dev/null
    [ "$from" != "$to" ] && save_state "$from"
    load_state "$to"
    if [ -f "$PRESETS/$to/hypr.lua" ]; then cp "$PRESETS/$to/hypr.lua" "$HYPR_PRESET"; else rm -f "$HYPR_PRESET"; fi
    printf '%s\n' "$to" > "$ACTIVE_FILE"
    [ -f "$QS/shell.qml" ] || regen
    bash "$RICE" colors >/dev/null 2>&1
    bash "$RICE" apply >/dev/null 2>&1
    restart_shell
    command -v notify-send >/dev/null && (sleep 2.5; notify-send -a "Presets" "Preset: $(conf "$to" name)" "$(conf "$to" description)") >/dev/null 2>&1 &
    printf 'active preset: %s\n' "$to"
}

step() {
    local list cur i n
    mapfile -t list < <(ids)
    n=${#list[@]}; [ "$n" -gt 0 ] || die "no presets found"
    cur=$(current)
    for i in "${!list[@]}"; do [ "${list[$i]}" = "$cur" ] && break; done
    do_switch "${list[$(( (i + $1 + n) % n ))]}"
}

save_as() {
    local new=$1 name=${2:-} from
    valid_id "$new" || die "invalid id: '$new' (lowercase letters and digits, starts with a letter)"
    [ -e "$PRESETS/$new" ] && die "preset '$new' already exists"
    from=$(current)
    save_state "$from"
    cp -a "$PRESETS/$from" "$PRESETS/$new"
    rm -f "$PRESETS/$new/preview.jpg"
    mv "$PRESETS/$new/$(type_name "$from").qml" "$PRESETS/$new/$(type_name "$new").qml"
    grep -rlZ --include='*.qml' "qs\.presets\.$from\b" "$PRESETS/$new" | xargs -0 -r sed -i "s/qs\.presets\.$from\b/qs.presets.$new/g"
    [ -z "$name" ] && name="$(conf "$from" name) (copy)"
    { printf 'name=%s\n' "$name"; grep -v '^name=' "$PRESETS/$from/preset.conf" 2>/dev/null; } > "$PRESETS/$new/preset.conf"
    regen
    desktop_entries
    printf 'preset %s created from %s: %s\n' "$new" "$from" "$PRESETS/$new"
}

desktop_entries() {
    local dir="$HOME/.local/share/applications" id
    mkdir -p "$dir"
    rm -f "$dir"/quickshell-preset-*.desktop
    while read -r id; do
        cat > "$dir/quickshell-preset-$id.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Preset: $(conf "$id" name)
Comment=$(conf "$id" description)
Exec=$QS/preset.sh switch $id
Icon=preferences-desktop-theme
Categories=Settings;
Keywords=preset;theme;rice;desktop;
EOF
    done < <(ids)
    cat > "$dir/quickshell-preset-picker.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Switch preset
Comment=Pick the desktop style (Super + Shift + T)
Exec=qs ipc call presets open
Icon=preferences-desktop-theme
Categories=Settings;
Keywords=preset;theme;rice;desktop;
EOF
}

cmd=${1:-list}; shift || true
case "$cmd" in
    list)
        cur=$(current)
        while read -r id; do
            printf '%s\t%s\t%s\t%s\n' "$id" "$(conf "$id" name)" "$(conf "$id" description)" "$([ "$id" = "$cur" ] && echo 1 || echo 0)"
        done < <(ids)
        ;;
    current) current; echo ;;
    switch)  [ $# -ge 1 ] || die "usage: preset.sh switch ID"; do_switch "$1" ;;
    next)    step 1 ;;
    prev)    step -1 ;;
    save)    save_state "$(current)"; printf 'saved state of %s\n' "$(current)" ;;
    save-as) [ $# -ge 1 ] || die "usage: preset.sh save-as ID [NAME]"; save_as "$@" ;;
    backup)  archive ;;
    regen)   regen; desktop_entries; echo "shell.qml regenerated" ;;
    restart) restart_shell; echo "shell restarted (log: $LOG)" ;;
    *) die "usage: preset.sh list|current|switch ID|next|prev|save|save-as ID [NAME]|backup|regen" ;;
esac
