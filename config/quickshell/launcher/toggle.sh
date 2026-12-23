#!/usr/bin/env bash

if qs ipc call launcher toggle >/dev/null 2>&1; then
    exit 0
fi

log_dir="${XDG_CACHE_HOME:-$HOME/.cache}/quickshell"
mkdir -p "$log_dir"
QUICKSHELL_LAUNCHER_OPEN=1 setsid -f qs -n >>"$log_dir/shell.log" 2>&1
