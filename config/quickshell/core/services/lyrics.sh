#!/usr/bin/env bash
ua="quickshell-island (lrclib client)"
art="$1"; tit="$2"; alb="$3"; dur="$4"
base="https://lrclib.net/api"

out=$(curl -sfG --max-time 8 -H "User-Agent: $ua" "$base/get" \
    --data-urlencode "artist_name=$art" --data-urlencode "track_name=$tit" \
    --data-urlencode "album_name=$alb" --data-urlencode "duration=$dur")
if [ -n "$out" ] && printf '%s' "$out" | jq -e '.syncedLyrics != null or .instrumental == true' >/dev/null; then printf '%s' "$out"; exit 0; fi

res=$(curl -sfG --max-time 8 -H "User-Agent: $ua" "$base/search" \
    --data-urlencode "track_name=$tit" --data-urlencode "artist_name=$art")
if [ -z "$res" ] || [ "$res" = "[]" ]; then
    res=$(curl -sfG --max-time 8 -H "User-Agent: $ua" "$base/search" \
        --data-urlencode "q=$art $tit")
fi
if [ -n "$out" ]; then
    best=$(printf '%s' "$res" | jq -c --argjson d "${dur:-0}" '[.[]? | select(.syncedLyrics != null and ((.duration - $d) | fabs) <= 3)] | sort_by((.duration - $d) | fabs) | .[0] // empty' 2>/dev/null)
    printf '%s' "${best:-$out}"; exit 0
fi
printf '%s' "$res"
