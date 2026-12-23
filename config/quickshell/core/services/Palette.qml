pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: p
    property color accent: "#8ab4f8"
    property color accent2: "#c58af9"
    Behavior on accent { ColorAnimation { duration: 700 } }
    Behavior on accent2 { ColorAnimation { duration: 700 } }

    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    readonly property color onAccent: (accent.r * 0.299 + accent.g * 0.587 + accent.b * 0.114) > 0.6 ? "#141418" : "#ffffff"

    FileView {
        path: Quickshell.env("HOME") + "/.cache/rice/palette"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const l = text().trim().split(/\s+/)
            if (/^[0-9a-f]{6}$/i.test(l[0] || "")) p.accent = "#" + l[0]
            if (/^[0-9a-f]{6}$/i.test(l[1] || "")) p.accent2 = "#" + l[1]
        }
    }
}
