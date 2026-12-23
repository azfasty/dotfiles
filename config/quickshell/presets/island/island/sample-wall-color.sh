#!/bin/bash

wallpaper=$1
[ -r "$wallpaper" ] || exit 1

seek=()
case "${wallpaper,,}" in
  *.mp4|*.webm|*.mkv|*.mov|*.avi|*.gif) seek=(-ss 1) ;;
esac

ffmpeg -v error "${seek[@]}" -i "$wallpaper" -frames:v 1 \
  -vf 'scale=1:1:flags=area' -f rawvideo -pix_fmt rgb24 - 2>/dev/null \
  | od -An -N3 -tu1
