#!/usr/bin/env bash
ua="quickshell-island (lrclib client)"
art="$1"; tit="$2"; alb="$3"; dur="$4"
base="https://lrclib.net/api"

out=$(curl -sfG --max-time 8 -H "User-Agent: $ua" "$base/get" \
    --data-urlencode "artist_name=$art" --data-urlencode "track_name=$tit" \
    --data-urlencode "album_name=$alb" --data-urlencode "duration=$dur")
if [ -n "$out" ]; then printf '%s' "$out"; exit 0; fi

res=$(curl -sfG --max-time 8 -H "User-Agent: $ua" "$base/search" \
    --data-urlencode "track_name=$tit" --data-urlencode "artist_name=$art")
if [ -z "$res" ] || [ "$res" = "[]" ]; then
    res=$(curl -sfG --max-time 8 -H "User-Agent: $ua" "$base/search" \
        --data-urlencode "q=$art $tit")
fi
printf '%s' "$res"
