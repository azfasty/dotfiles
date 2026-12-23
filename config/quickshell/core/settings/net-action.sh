#!/usr/bin/env bash
act="$1"; shift

case "$act" in
    wifi-power)      nmcli radio wifi "$1" ;;
    wifi-rescan)     nmcli dev wifi rescan >/dev/null 2>&1; exit 0 ;;
    wifi-up)         nmcli -w 20 connection up id "$1" >/dev/null 2>&1 ;;
    wifi-connect)
        if [ -n "$2" ]; then
            nmcli -w 25 dev wifi connect "$1" password "$2" >/dev/null 2>&1 \
                || { nmcli connection delete id "$1" >/dev/null 2>&1; exit 1; }
        else
            nmcli -w 25 dev wifi connect "$1" >/dev/null 2>&1
        fi ;;
    wifi-disconnect)
        d=$(nmcli -t --escape no -f DEVICE,TYPE dev | awk -F: '$2=="wifi"{print $1; exit}')
        [ -n "$d" ] && nmcli dev disconnect "$d" >/dev/null 2>&1 ;;

    bt-power)        bluetoothctl power "$1" >/dev/null 2>&1 ;;
    bt-scan)         timeout 14 bluetoothctl --timeout 10 scan on >/dev/null 2>&1; exit 0 ;;
    bt-connect)
        a="$1"
        if ! bluetoothctl info "$a" 2>/dev/null | grep -q 'Paired: yes'; then
            timeout 30 bluetoothctl --agent NoInputNoOutput pair "$a" >/dev/null 2>&1 \
                || timeout 30 bluetoothctl pair "$a" >/dev/null 2>&1 || exit 1
            bluetoothctl trust "$a" >/dev/null 2>&1
        fi
        timeout 20 bluetoothctl connect "$a" >/dev/null 2>&1 || exit 1 ;;
    bt-disconnect)   timeout 10 bluetoothctl disconnect "$1" >/dev/null 2>&1 ;;
    *) exit 2 ;;
esac
