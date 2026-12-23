#!/usr/bin/env bash
app="$1"
entry="$2"

info=$(hyprctl clients -j 2>/dev/null | python3 -c '
import json, sys, re

app, entry = sys.argv[1].lower(), sys.argv[2].lower()

def clean(x):
    x = re.sub(r"\.desktop$", "", x.strip())
    return x

groups = [
    {"discord", "vesktop", "vencord", "legcord", "armcord", "webcord", "discord-canary", "discordcanary"},
    {"spotify"},
    {"org.telegram.desktop", "telegram", "telegram-desktop", "telegramdesktop"},
    {"firefox", "brave", "brave-browser", "chromium", "google-chrome", "zen"},
]

keys = set()
own = set()
for k in (app, entry):
    k = clean(k)
    if not k:
        continue
    for v in (k, k.split(".")[-1], k.replace(" ", "-")):
        keys.add(v)
        own.add(v)
for g in groups:
    if keys & g:
        keys |= g
keys = {k for k in keys if len(k) >= 3}

try:
    clients = json.load(sys.stdin)
except Exception:
    sys.exit(0)

def score(c):
    names = [str(c.get("class", "")), str(c.get("initialClass", ""))]
    names = [n.lower() for n in names if n]
    if any(n in own for n in names):
        return 3
    if any(n in keys for n in names):
        return 2
    if any(k in n for n in names for k in keys):
        return 1
    return 0

best = None
for c in clients:
    if not c.get("mapped", True):
        continue
    sc = score(c)
    if sc == 0:
        continue
    rank = (-sc, c.get("focusHistoryID", 999))
    if best is None or rank < best[0]:
        best = (rank, c)

if best:
    c = best[1]
    ws = c.get("workspace", {})
    print("%s\t%s\t%s" % (ws.get("id", ""), ws.get("name", ""), c.get("address", "")))
' "$app" "$entry")

[ -z "$info" ] && exit 0

IFS=$'\t' read -r ws_id ws_name addr <<<"$info"
[ -z "$ws_id" ] && exit 0

if [ "$ws_id" -lt 0 ] 2>/dev/null; then
    name="${ws_name#special:}"
    hyprctl dispatch "hl.dsp.workspace.toggle_special(\"$name\")" >/dev/null 2>&1 \
        || hyprctl dispatch togglespecialworkspace "$name" >/dev/null 2>&1
    exit 0
fi

out=$(hyprctl dispatch "hl.dsp.focus({ workspace = $ws_id })" 2>&1)
[ "$out" = "ok" ] || hyprctl dispatch workspace "$ws_id" >/dev/null 2>&1

if [ -n "$addr" ]; then
    hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null 2>&1 || true
fi
exit 0
