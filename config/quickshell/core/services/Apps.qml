pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: a
    readonly property string home: Quickshell.env("HOME")
    readonly property var all: DesktopEntries.applications.values
    property var usage: ({})

    FileView {
        id: usageFile
        path: a.home + "/.cache/quickshell/launcher-usage.json"
        printErrors: false
        onLoaded: { try { a.usage = JSON.parse(text()) || {} } catch (e) { a.usage = {} } }
    }
    function bump(id) {
        const u = Object.assign({}, usage)
        const e = u[id] || { n: 0, t: 0 }
        u[id] = { n: e.n + 1, t: Date.now() }
        usage = u
        usageFile.setText(JSON.stringify(u))
    }
    function freq(id) {
        const e = usage[id]
        if (!e) return 0
        return e.n * Math.pow(0.5, (Date.now() - e.t) / 86400000 / 14)
    }
    readonly property var sorted: {
        const u = usage
        return all.filter(e => !e.noDisplay).slice().sort((x, y) => (freq(y.id) - freq(x.id)) || x.name.localeCompare(y.name))
    }

    function norm(s) { return (s || "").toLocaleLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "") }
    function fuzzy(h, q) {
        for (let st = 0; st < h.length; st++) {
            if (h[st] !== q[0] || (st > 0 && h[st - 1] !== " " && h[st - 1] !== "-")) continue
            let j = 1, i = st + 1
            for (; i < h.length && j < q.length; i++) if (h[i] === q[j]) j++
            if (j === q.length && (i - st) <= q.length * 2) return true
        }
        return false
    }
    function score(e, q) {
        const name = norm(e.name)
        if (name.startsWith(q)) return 100
        if ((" " + name).includes(" " + q)) return 85
        if (name.includes(q)) return 70
        const extra = norm([e.genericName, e.comment].concat(e.keywords || []).join(" "))
        if (extra.includes(q)) return 45
        if (q.length >= 2 && fuzzy(name, q)) return 30
        return 0
    }
    function calc(q) {
        const t = q.replace(/\s+/g, "")
        if (!/^[-+*/%^().,\d]+$/.test(t) || !/\d/.test(t) || !/[-+*/%^]/.test(t.replace(/^-/, ""))) return null
        try {
            const v = Function('"use strict"; return (' + t.replace(/,/g, ".").replace(/\^/g, "**") + ")")()
            if (typeof v !== "number" || !isFinite(v)) return null
            return Math.round(v * 1e10) / 1e10
        } catch (e) { return null }
    }
    function search(query, max) {
        const q = norm(query.trim())
        if (q === "") return []
        const out = []
        const c = calc(query)
        if (c !== null) out.push({ kind: "calc", title: String(c).replace(".", ","), sub: query.trim() + " =", raw: String(c), icon: "", entry: null })
        const scored = []
        for (const e of all) {
            if (e.noDisplay) continue
            const s = score(e, q)
            if (s > 0) scored.push({ e: e, s: s + Math.min(25, freq(e.id) * 3) })
        }
        scored.sort((x, y) => (y.s - x.s) || x.e.name.localeCompare(y.e.name))
        for (const r of scored.slice(0, max || 30))
            out.push({ kind: "app", title: r.e.name, sub: r.e.genericName || r.e.comment || "", icon: r.e.icon, entry: r.e, raw: "" })
        out.push({ kind: "web", title: "Search “" + query.trim() + "” on the web", sub: "Brave Search", icon: "", entry: null, raw: query.trim() })
        return out
    }
    function iconPath(e) { return Quickshell.iconPath(e && e.icon ? e.icon : "", "application-x-executable") }
    function launch(r) {
        if (!r) return
        if (r.kind === "app" || r.kind === undefined) { const e = r.entry || r; bump(e.id); e.execute() }
        else if (r.kind === "calc") Quickshell.execDetached(["wl-copy", r.raw])
        else if (r.kind === "web") Qt.openUrlExternally("https://search.brave.com/search?q=" + encodeURIComponent(r.raw))
    }
}
