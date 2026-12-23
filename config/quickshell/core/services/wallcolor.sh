#!/usr/bin/env bash
cache="$HOME/.cache/quickshell/wallcolors.tsv"
mkdir -p "${cache%/*}"
touch "$cache"
declare -A known
while IFS=$'\t' read -r key cls; do [ -n "$key" ] && known["$key"]=$cls; done <"$cache"

classify() {
    magick "$1[0]" -resize 40x40! -depth 8 -colorspace HSL txt:- 2>/dev/null | awk '
        NR > 1 {
            if (!match($0, /\(([0-9.]+),([0-9.]+),([0-9.]+)/)) next
            split(substr($0, RSTART + 1, RLENGTH - 1), v, ",")
            h = v[1] / 255 * 360; s = v[2] / 255; l = v[3] / 255
            w = s * (1 - 2 * ((l - 0.5) < 0 ? 0.5 - l : l - 0.5))
            n++; tot += w
            if (h < 15 || h >= 345) b = "red"
            else if (h < 45) b = "orange"
            else if (h < 70) b = "yellow"
            else if (h < 170) b = "green"
            else if (h < 255) b = "blue"
            else if (h < 290) b = "violet"
            else b = "pink"
            bin[b] += w
        }
        END {
            if (n == 0 || tot / n < 0.08) { print "gray"; exit }
            best = ""; for (k in bin) if (best == "" || bin[k] > bin[best]) best = k
            print best
        }'
}

for arg in "$@"; do
    path=${arg%%|*}; img=${arg#*|}
    [ -f "$img" ] || continue
    key="$path:$(stat -c %Y "$path" 2>/dev/null)"
    cls=${known[$key]}
    if [ -z "$cls" ]; then
        cls=$(classify "$img")
        [ -n "$cls" ] || cls=gris
        printf '%s\t%s\n' "$key" "$cls" >>"$cache"
    fi
    printf '%s\t%s\n' "$path" "$cls"
done
