#!/usr/bin/env bash
ws=$(hyprctl activeworkspace -j | jq -r .id)
addr=$(hyprctl clients -j | jq -r '[.[] | select(.workspace.name == "special:minimized")] | sort_by(.focusHistoryID) | .[0].address // empty')
[ -z "$addr" ] && exit 0
hyprctl dispatch "hl.dsp.window.move({ workspace = '$ws', window = 'address:$addr' })" >/dev/null
hyprctl dispatch "hl.dsp.focus({ window = 'address:$addr' })" >/dev/null
