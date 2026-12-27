#!/usr/bin/env bash
set -u
dir="$HOME/Pictures/Wallpapers"
mkdir -p "$dir"
if [ -d "$dir/rice" ]; then
    mv -n "$dir/rice/"* "$dir/" 2>/dev/null
    rmdir "$dir/rice" 2>/dev/null
    sed -i 's|Wallpapers/rice/|Wallpapers/|' "$HOME"/.config/quickshell/shared/wallpaper.txt "$HOME"/.config/quickshell/presets/*/state/wallpaper.txt 2>/dev/null
fi
here="$(cd "$(dirname "$0")" && pwd)"
n=0
while read -r url; do
    [ -z "$url" ] && continue
    f="$dir/$(basename "$url")"
    [ -s "$f" ] && continue
    if curl -fsSL --retry 2 -o "$f" "$url"; then n=$((n + 1)); else rm -f "$f"; echo "  skip  $url"; fi
done < "$here/list.txt"
echo "  walls  $n new → $dir"
