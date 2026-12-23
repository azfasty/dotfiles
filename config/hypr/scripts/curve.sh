#!/usr/bin/env bash
set -u
SRC="$HOME/.config/hypr/shaders/capsule-curve.frag"
FLAG="$HOME/.config/quickshell/presets/capsule/state/curve-off"
STEPS_DIR="$HOME/.cache/hypr-curve"
N=14

mode=${1:-toggle}
if [ "$mode" = toggle ]; then [ -e "$FLAG" ] && mode=on || mode=off; fi

mkdir -p "$STEPS_DIR"
stamp=$(stat -c %Y "$SRC")
if [ "$(cat "$STEPS_DIR/stamp" 2>/dev/null)" != "$stamp" ]; then
    for i in $(seq 1 $((N - 1))); do
        f=$(awk -v i="$i" -v n="$N" 'BEGIN { t = i / n; printf "%.4f", t * t * (3 - 2 * t) }')
        sed "s/^const float STRENGTH = .*/const float STRENGTH = $f;/" "$SRC" > "$STEPS_DIR/step-$i.frag"
    done
    echo "$stamp" > "$STEPS_DIR/stamp"
fi

set_shader() { hyprctl eval "hl.config({ decoration = { screen_shader = \"$1\" } })" >/dev/null; }

if [ "$mode" = on ]; then
    rm -f "$FLAG"
    for i in $(seq 1 $((N - 1))); do set_shader "$STEPS_DIR/step-$i.frag"; sleep 0.03; done
    set_shader "$SRC"
else
    mkdir -p "${FLAG%/*}"; touch "$FLAG"
    for i in $(seq $((N - 1)) -1 1); do set_shader "$STEPS_DIR/step-$i.frag"; sleep 0.03; done
    set_shader ""
fi
