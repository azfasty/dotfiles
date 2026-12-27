#!/usr/bin/env bash
while IFS= read -r u; do
    case "$u" in
        file://*)
            p=$(printf '%b' "$(printf '%s' "${u#file://}" | sed 's/\\/\\\\/g; s/%\([0-9A-Fa-f][0-9A-Fa-f]\)/\\x\1/g')")
            [ -e "$p" ] || continue
            icon=$(gio info -a standard::icon "$p" 2>/dev/null | sed -n 's/^ *standard::icon: //p' | cut -d, -f1)
            if [ -d "$p" ]; then size="$(find "$p" -mindepth 1 -maxdepth 1 2>/dev/null | wc -l) items"
            else size=$(numfmt --to=iec --format=%.0f "$(stat -Lc %s "$p")" 2>/dev/null); fi
            img=0; case "${p,,}" in *.png|*.jpg|*.jpeg|*.webp|*.gif|*.svg|*.bmp) img=1;; esac
            printf '%s\t%s\t%s\t%s\t%s\n' "$u" "$(printf '%s' "${p##*/}" | tr '\t\n' '  ')" "${icon:-text-x-generic}" "$size" "$img" ;;
        http://*|https://*) h=${u#*://}; printf '%s\t%s\t%s\t%s\t0\n' "$u" "${h%%/*}" "text-html" "link" ;;
    esac
done
