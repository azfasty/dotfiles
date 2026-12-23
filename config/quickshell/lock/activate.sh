#!/usr/bin/env bash
set -u

QS="$HOME/.config/quickshell"
active=$(tr -d '[:space:]' < "$QS/shared/preset" 2>/dev/null)
LOCK_DIR="$QS/presets/${active:-island}/lock"
[ -f "$LOCK_DIR/shell.qml" ] || LOCK_DIR="$QS/presets/island/lock"

for _ in {1..50}; do
    if qs -p "$LOCK_DIR" ipc call lock activate >/dev/null 2>&1; then
        exit 0
    fi
    qs -p "$LOCK_DIR" -n -d >/dev/null 2>&1 || true
    sleep 0.1
done

printf 'could not start the quickshell lockscreen (%s / ipc unavailable).\n' "$LOCK_DIR" >&2
exit 1
