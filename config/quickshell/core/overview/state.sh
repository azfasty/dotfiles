#!/usr/bin/env bash
jq -cn --argjson c "$(hyprctl clients -j)" --argjson w "$(hyprctl workspaces -j)" \
       --argjson m "$(hyprctl monitors -j)" --argjson a "$(hyprctl activeworkspace -j)" \
       '{c:$c, w:$w, m:$m, a:$a}'
