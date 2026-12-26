#!/bin/bash
DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
NAME="$DIR/screenshot_$(date +%d%m%Y_%H%M%S).png"
EDIT=$(grep -m1 '^shot_edit=' "$HOME/.config/quickshell/shared/rice.conf" 2>/dev/null | cut -d= -f2)

pidof -q slurp && exit 0

FREEZE=
unfreeze() { [ -n "$FREEZE" ] && kill "$FREEZE" 2>/dev/null; FREEZE=; }
trap unfreeze EXIT
if [ "$1" != live ] && command -v hyprpicker >/dev/null 2>&1; then
    hyprpicker -r -z -d -q >/dev/null 2>&1 &
    FREEZE=$!
    for _ in {1..40}; do
        hyprctl layers | grep -q hyprpicker && break
        sleep 0.025
    done
    sleep 0.05
fi

GEOM=$(slurp) || exit 0

if [ "${EDIT:-0}" = 1 ] && command -v satty >/dev/null 2>&1; then
    TMP=$(mktemp --suffix=.png)
    grim -g "$GEOM" "$TMP"
    unfreeze
    satty --filename "$TMP" --output-filename "$NAME" \
        --copy-command wl-copy --early-exit --initial-tool brush
    rm -f "$TMP"
else
    grim -g "$GEOM" "$NAME"
    unfreeze
    [ -s "$NAME" ] && wl-copy < "$NAME" && notify-send "Screenshot saved" "File: $NAME"
fi
