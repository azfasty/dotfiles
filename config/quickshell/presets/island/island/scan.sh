#!/usr/bin/env bash
cache="$HOME/.cache/island-thumbs"
mkdir -p "$cache"

find -L "$@" -maxdepth 2 -type f \( \
    -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \
    -o -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' -o -iname '*.avi' \
  \) 2>/dev/null | sort -u | while IFS= read -r f; do
    t=""
    case "${f,,}" in
        *.mp4|*.webm|*.mkv|*.mov|*.avi)
            t="$cache/$(printf '%s' "$f" | md5sum | cut -d' ' -f1).jpg"
            if [ ! -s "$t" ] && command -v ffmpeg >/dev/null 2>&1; then
                ffmpeg -v error -y -ss 2 -i "$f" -frames:v 1 -vf scale=248:-2 "$t" </dev/null 2>/dev/null \
                || ffmpeg -v error -y -i "$f" -frames:v 1 -vf scale=248:-2 "$t" </dev/null 2>/dev/null
            fi
            [ -s "$t" ] || t=""
            ;;
    esac
    printf '%s\t%s\n' "$f" "$t"
done
