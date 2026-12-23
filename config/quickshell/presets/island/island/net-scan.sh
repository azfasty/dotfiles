#!/usr/bin/env bash
command -v nmcli >/dev/null 2>&1 || { printf 'nonm\n'; exit 0; }

printf 'radio\t%s\n' "$(nmcli -t radio wifi 2>/dev/null)"

dev=$(nmcli -t --escape no -f DEVICE,TYPE,STATE dev 2>/dev/null | awk -F: '$2=="wifi"{print $1":"$3; exit}')
if [ -z "$dev" ]; then printf 'nodev\n'; exit 0; fi
printf 'dev\t%s\n' "$dev"

nmcli -t --escape no -f NAME,TYPE connection show 2>/dev/null | while IFS= read -r l; do
    t=${l##*:}; n=${l%:*}
    [ "$t" = "802-11-wireless" ] && printf 'saved\t%s\n' "$n"
done

nmcli -t --escape no -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan no 2>/dev/null \
| while IFS=: read -r u s sec ssid; do
    [ -n "$ssid" ] && printf 'ap\t%s\t%s\t%s\t%s\n' "$u" "$s" "$sec" "$ssid"
done
exit 0
