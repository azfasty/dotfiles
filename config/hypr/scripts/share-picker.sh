#!/usr/bin/env bash
if [ -e "$HOME/.cache/hypr-share-auto" ] || pgrep -f "^qs -p $HOME/.config/quickshell/presets/[^/]+/lock" >/dev/null; then
    mon=$(hyprctl monitors -j | jq -r '[.[] | select(.focused)][0].name // .[0].name')
    echo "[SELECTION]r/screen:$mon"
    exit 0
fi
exec hyprland-share-picker "$@"
