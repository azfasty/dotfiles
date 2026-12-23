#!/usr/bin/env bash
set -u
dir="$HOME/Pictures/Wallpapers/rice"
mkdir -p "$dir"
here="$(cd "$(dirname "$0")" && pwd)"
n=0
while read -r url; do
    [ -z "$url" ] && continue
    f="$dir/$(basename "$url")"
    [ -s "$f" ] && continue
    if curl -fsSL --retry 2 -o "$f" "$url"; then n=$((n + 1)); else rm -f "$f"; echo "  skip  $url"; fi
done < "$here/list.txt"
echo "  walls  $n new → $dir"
