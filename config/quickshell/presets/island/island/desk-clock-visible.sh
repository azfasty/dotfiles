#!/usr/bin/env bash
grep -qx 'widgets=1' "$HOME/.config/quickshell/shared/rice.conf" 2>/dev/null || { echo 0; exit; }
ws=$(hyprctl -j activeworkspace) || { echo 0; exit; }
[ "$(jq -r .hasfullscreen <<<"$ws")" = true ] && { echo 0; exit; }
mon=$(jq -r .monitor <<<"$ws"); id=$(jq -r .id <<<"$ws")
read -r mx my mw <<<"$(hyprctl -j monitors | jq -r --arg m "$mon" '.[] | select(.name==$m) | "\(.x) \(.y) \(.width / .scale | floor)"')"
x1=$((mx + mw - 64 - 470)); x2=$((mx + mw - 64)); y1=$((my + 80)); y2=$((my + 245))
hyprctl -j clients | jq -r --argjson id "$id" --argjson x1 "$x1" --argjson x2 "$x2" --argjson y1 "$y1" --argjson y2 "$y2" '
  [ .[] | select(.workspace.id == $id and .mapped and (.hidden | not))
        | select(.at[0] < $x2 and .at[0] + .size[0] > $x1 and .at[1] < $y2 and .at[1] + .size[1] > $y1) ]
  | if length > 0 then 0 else 1 end'
