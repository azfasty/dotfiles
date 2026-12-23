#!/usr/bin/env bash
set -u
focus() {
    local mv=""
    [ -n "${2:-}" ] && mv="hl.dispatch(hl.dsp.window.move({ workspace = '$2', window = 'address:$1' }));"
    hyprctl eval "local w = hl.get_config('cursor.no_warps'); hl.config({ cursor = { no_warps = true } }); pcall(function() $mv hl.dispatch(hl.dsp.focus({ window = 'address:$1' })) end); hl.config({ cursor = { no_warps = w } })" >/dev/null
}
[ $# -gt 0 ] || exit 3
cls=$(printf '%s\n' "$@" | jq -R . | jq -sc .)
mine=$(hyprctl clients -j | jq -c --argjson c "$cls" '[.[] | select(.class as $k | $c | index($k))] | sort_by(.focusHistoryID)')
[ "$(jq length <<<"$mine")" -gt 0 ] || exit 3
act=$(hyprctl activewindow -j 2>/dev/null | jq -r '.address // empty')
ws=$(hyprctl activeworkspace -j | jq -r .id)

hit=$(jq -r --arg a "$act" '[.[] | select(.address == $a and .workspace.name != "special:minimized")] | .[0].address // empty' <<<"$mine")
if [ -n "$hit" ]; then
    hyprctl dispatch "hl.dsp.window.move({ workspace = 'special:minimized', follow = false, window = 'address:$hit' })" >/dev/null
    exit 0
fi
mini=$(jq -r '[.[] | select(.workspace.name == "special:minimized")] | .[0].address // empty' <<<"$mine")
if [ -n "$mini" ]; then
    focus "$mini" "$ws"
    exit 0
fi
top=$(jq -r '.[0].address' <<<"$mine")
focus "$top"
