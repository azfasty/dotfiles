#!/bin/bash
DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
NAME="$DIR/screenshot_$(date +%d%m%Y_%H%M%S).png"
EDIT=$(grep -m1 '^shot_edit=' "$HOME/.config/quickshell/shared/rice.conf" 2>/dev/null | cut -d= -f2)

GEOM=$(slurp) || exit 0

if [ "${EDIT:-0}" = 1 ] && command -v satty >/dev/null 2>&1; then
    grim -g "$GEOM" - | satty --filename - --output-filename "$NAME" \
        --copy-command wl-copy --early-exit --initial-tool brush
else
    grim -g "$GEOM" "$NAME" && wl-copy < "$NAME" && notify-send "Screenshot saved" "File: $NAME"
fi
