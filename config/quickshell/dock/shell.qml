import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    id: root

    property var favorites: [
        { name: "Firefox",  icon: "firefox",             cmd: "firefox",   appId: "firefox" },
        { name: "Discord",  icon: "discord",             cmd: "discord",   appId: "discord" },
        { name: "VS Code",  icon: "visual-studio-code",  cmd: "code",      appId: "com.microsoft.vscode" },
        { name: "Files", icon: "system-file-manager", cmd: "thunar",    appId: "thunar" },
        { name: "Terminal", icon: "Alacritty",           cmd: "alacritty", appId: "alacritty" }
    ]

    property var extraApps: {
        var list = []
        var seen = {}
        for (var f = 0; f < favorites.length; f++)
            seen[favorites[f].appId.toLowerCase()] = true
        var tl = ToplevelManager.toplevels.values
        for (var i = 0; i < tl.length; i++) {
            var id = (tl[i].appId || "").toLowerCase()
            if (id === "" || seen[id]) continue
            seen[id] = true
            list.push({ name: tl[i].appId, icon: tl[i].appId, cmd: "", appId: id })
        }
        return list
    }

    property var allApps: favorites.concat(extraApps)

    function windowsFor(appId) {
        var out = []
        var tl = ToplevelManager.toplevels.values
        for (var i = 0; i < tl.length; i++)
            if ((tl[i].appId || "").toLowerCase() === appId.toLowerCase())
                out.push(tl[i])
        return out
    }

    PanelWindow {
        id: dock
        property bool shown: false

        anchors { bottom: true; left: true; right: true }
        implicitHeight: 160
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region { item: hit }

        Timer {
            id: hideTimer
            interval: 350
            onTriggered: dock.shown = false
        }

        Rectangle {
            id: bar
            width: row.width + 28
            height: 72
            radius: 24
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#c0101014"
            border.color: "#22ffffff"
            border.width: 1
            y: dock.shown ? dock.height - height - 14 : dock.height + 6

            Behavior on y {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 8

                property real mouseX: 0
                property real hoverAmount: (dock.shown && hit.containsMouse) ? 1 : 0
                Behavior on hoverAmount {
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }

                Repeater {
                    model: root.allApps

                    delegate: Item {
                        id: cell
                        required property var modelData

                        property var wins: root.windowsFor(modelData.appId)
                        property bool running: wins.length > 0

                        property real dist: Math.abs(row.mouseX - (x + width / 2))
                        property real f: Math.max(0, 1 - dist / 150)
                        property real zoom: 1 + 0.7 * row.hoverAmount * f * f * (3 - 2 * f)

                        width: 56
                        height: 56
                        z: zoom

                        Image {
                            width: 48
                            height: 48
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            source: Quickshell.iconPath(cell.modelData.icon, "application-x-executable")
                            sourceSize.width: 128
                            sourceSize.height: 128
                            smooth: true
                            mipmap: true
                            asynchronous: true
                            scale: cell.zoom
                            transformOrigin: Item.Bottom
                        }

                        Rectangle {
                            visible: cell.running
                            width: 4; height: 4; radius: 2
                            color: "#ddffffff"
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: -5
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (cell.running)
                                    cell.wins[0].activate()
                                else if (cell.modelData.cmd !== "")
                                    Quickshell.execDetached(cell.modelData.cmd.split(" "))
                            }
                        }
                    }
                }
            }
        }

        MouseArea {
            id: hit
            hoverEnabled: true
            acceptedButtons: Qt.NoButton

            x: dock.shown ? bar.x - 40 : 0
            y: dock.shown ? bar.y - 50 : dock.height - 4
            width: dock.shown ? bar.width + 80 : dock.width
            height: dock.height - y

            onEntered: { hideTimer.stop(); dock.shown = true }
            onExited: hideTimer.restart()
            onPositionChanged: (m) => { row.mouseX = hit.mapToItem(row, m.x, m.y).x }
        }
    }
}
