#!/usr/bin/env bash
command -v bluetoothctl >/dev/null 2>&1 || { printf 'nobt\n'; exit 0; }

show=$(bluetoothctl show 2>/dev/null)
grep -q 'Powered:' <<<"$show" || { printf 'noadapter\n'; exit 0; }

grep -q 'Powered: yes' <<<"$show" && printf 'power\ton\n' || printf 'power\toff\n'
grep -q 'Discovering: yes' <<<"$show" && printf 'scanning\tyes\n' || printf 'scanning\tno\n'

bluetoothctl devices 2>/dev/null | while read -r _ addr name; do
    [ -z "$addr" ] && continue
    if [[ "$name" =~ ^([0-9A-Fa-f]{2}[-:]){5}[0-9A-Fa-f]{2}$ ]] || [ -z "$name" ]; then continue; fi
    info=$(bluetoothctl info "$addr" 2>/dev/null)
    paired=no; connected=no
    grep -q 'Paired: yes' <<<"$info" && paired=yes
    grep -q 'Connected: yes' <<<"$info" && connected=yes
    bat=$(sed -n 's/.*Battery Percentage:.*(\([0-9]*\)).*/\1/p' <<<"$info" | head -n1)
    printf 'dev\t%s\t%s\t%s\t%s\t%s\n' "$addr" "$name" "$paired" "$connected" "${bat:--1}"
done
exit 0
