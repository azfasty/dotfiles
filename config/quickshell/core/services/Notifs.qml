pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Singleton {
    id: n
    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, ""))
    readonly property string dndFile: home + "/.config/quickshell/shared/dnd"

    property ListModel history: ListModel {}
    property var objs: ({})
    property int unread: 0
    property bool dnd: false
    property bool centerOpen: false
    onCenterOpenChanged: if (centerOpen) unread = 0

    signal toast(var item)

    function setDnd(v) {
        dnd = v
        Quickshell.execDetached(["bash", "-c", "printf '%s' \"$1\" > \"$2\"", "_", v ? "1" : "0", dndFile])
    }
    function iconOf(x) {
        const img = x.image || ""
        if (img !== "") return img
        const ic = x.appIcon || ""
        if (ic.startsWith("/")) return "file://" + ic
        if (ic.startsWith("file://") || ic.startsWith("image://")) return ic
        const name = ic !== "" ? ic : (x.desktopEntry || x.appName || "").toLowerCase()
        return name !== "" ? Quickshell.iconPath(name, true) : ""
    }
    function indexOf(id) { for (let i = 0; i < history.count; i++) if (history.get(i).nid === id) return i; return -1 }
    function dismiss(id) {
        const i = indexOf(id)
        const o = objs[id]
        if (o) { try { o.dismiss() } catch (e) {} }
        delete objs[id]
        if (i >= 0) history.remove(i)
    }
    function clear() {
        for (let i = history.count - 1; i >= 0; i--) dismiss(history.get(i).nid)
        unread = 0
    }

    function runDefault(id) {
        const acts = objs[id] ? objs[id].actions : []
        for (let i = 0; i < acts.length; i++) if (acts[i].identifier === "default") { acts[i].invoke(); return }
    }

    function open(id) {
        const i = indexOf(id)
        if (i < 0) return
        const it = history.get(i)
        Quickshell.execDetached(["bash", dir + "/notif-goto.sh", it.app, it.entry])
        runDefault(id)
        dismiss(id)
    }
    function ago(ms, now) {
        const d = Math.max(0, Math.floor(((now || Date.now()) - ms) / 60000))
        if (d < 1) return "just now"
        if (d < 60) return d + " min"
        const h = Math.floor(d / 60)
        if (h < 24) return h + " h"
        return Qt.locale("en_US").toString(new Date(ms), "d MMM")
    }

    FileView {
        path: n.dndFile
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: n.dnd = text().trim() === "1"
    }

    NotificationServer {
        bodySupported: true
        imageSupported: true
        actionsSupported: true
        onNotification: x => {
            x.tracked = true
            const item = { nid: x.id, app: x.appName || "", entry: x.desktopEntry || "",
                           title: x.summary || "", body: x.body || "", icon: n.iconOf(x),
                           time: Date.now(), critical: x.urgency === NotificationUrgency.Critical }
            n.objs[x.id] = x
            const old = n.indexOf(x.id)
            if (old >= 0) n.history.remove(old)
            n.history.insert(0, item)
            while (n.history.count > 60) n.dismiss(n.history.get(n.history.count - 1).nid)
            x.closed.connect(reason => {
                if (reason === NotificationCloseReason.CloseRequested) {
                    const k = n.indexOf(x.id); if (k >= 0) n.history.remove(k)
                }
                delete n.objs[x.id]
            })
            if (!n.centerOpen) n.unread++
            if (n.dnd && !item.critical) return
            n.toast(item)
        }
    }
}
