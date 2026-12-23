import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.core.services
import qs.core.ui

Card {
    id: cp
    width: 380
    height: 620

    SystemClock { id: clock; precision: SystemClock.Minutes }
    property int year: new Date().getFullYear()
    property int month: new Date().getMonth()
    onShownChanged: { Notifs.centerOpen = shown; if (shown) { flip.stop(); gx = 0; go = 1; const t = new Date(); year = t.getFullYear(); month = t.getMonth() } }
    function shift(k) { let m = month + k, y = year; while (m < 0) { m += 12; y-- } while (m > 11) { m -= 12; y++ } slideK = k; nextM = m; nextY = y; flip.restart() }
    property int slideK: 1
    property int nextM: 0
    property int nextY: 0
    property real gx: 0
    property real go: 1
    SequentialAnimation {
        id: flip
        ParallelAnimation {
            NumberAnimation { target: cp; property: "gx"; to: -26 * cp.slideK; duration: 110; easing.type: Easing.InCubic }
            NumberAnimation { target: cp; property: "go"; to: 0; duration: 110 }
        }
        ScriptAction { script: { cp.month = cp.nextM; cp.year = cp.nextY; cp.gx = 26 * cp.slideK } }
        ParallelAnimation {
            NumberAnimation { target: cp; property: "gx"; to: 0; duration: 320; easing.type: Easing.OutQuint }
            NumberAnimation { target: cp; property: "go"; to: 1; duration: 220; easing.type: Easing.OutCubic }
        }
    }
    Component.onCompleted: { stagger(top.children, 0, 1.6); stagger([notifs], 5, 1) }
    function cells() {
        const first = new Date(year, month, 1), off = (first.getDay() + 6) % 7, out = []
        for (let i = 0; i < 42; i++) {
            const d = new Date(year, month, 1 - off + i)
            out.push({ day: d.getDate(), inMonth: d.getMonth() === month, today: d.toDateString() === clock.date.toDateString(), we: i % 7 >= 5 })
        }
        return out
    }

    Column {
        id: top
        width: parent.width
        spacing: 12
        Row {
            spacing: 12
            Text { text: Qt.formatDateTime(clock.date, "HH:mm"); color: cp.cap.fg; font.family: cp.cap.mono; font.pixelSize: 40; font.weight: Font.Bold }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Text { text: { const t = Qt.locale("en_US").toString(clock.date, "dddd"); return t.charAt(0).toUpperCase() + t.slice(1) } color: cp.cap.fg; font.family: cp.cap.sans; font.pixelSize: 15; font.weight: Font.DemiBold }
                Text { text: Qt.locale("en_US").toString(clock.date, "d MMMM yyyy"); color: cp.cap.dim; font.family: cp.cap.sans; font.pixelSize: 13 }
            }
        }
        Rectangle {
            width: parent.width; height: 254; radius: 16; color: cp.cap.tileBg; clip: true
            Item {
                id: head
                x: 12; y: 8; width: parent.width - 24; height: 30
                Text { anchors.verticalCenter: parent.verticalCenter; text: { const t = Qt.locale("en_US").toString(new Date(cp.year, cp.month, 1), "MMMM yyyy"); return t.charAt(0).toUpperCase() + t.slice(1) } color: cp.cap.fg; font.family: cp.cap.sans; font.pixelSize: 14; font.weight: Font.DemiBold }
                Row {
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    Repeater {
                        model: [["chevron_left", -1], ["chevron_right", 1]]
                        Rectangle {
                            required property var modelData
                            width: 28; height: 28; radius: 14; color: nb.containsMouse ? "#26ffffff" : "#00ffffff"
                            Behavior on color { ColorAnimation { duration: 150 } }
                            Icon { anchors.centerIn: parent; name: parent.modelData[0]; size: 18; color: cp.cap.fg }
                            MouseArea { id: nb; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cp.shift(parent.modelData[1]) }
                        }
                    }
                }
            }
            Grid {
                x: 12 + cp.gx; opacity: cp.go; anchors.top: head.bottom; anchors.topMargin: 4
                columns: 7
                readonly property real cw: (parent.width - 24) / 7
                Repeater {
                    model: ["M", "T", "W", "T", "F", "S", "S"]
                    Text { required property var modelData; width: parent.cw; height: 24; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: modelData; color: cp.cap.dim; font.family: cp.cap.mono; font.pixelSize: 11 }
                }
                Repeater {
                    model: cp.cells()
                    Item {
                        required property var modelData
                        width: parent.cw; height: 30
                        Rectangle { anchors.centerIn: parent; width: 28; height: 28; radius: 14; color: parent.modelData.today ? cp.cap.fg : "transparent" }
                        Text {
                            anchors.centerIn: parent; text: parent.modelData.day
                            color: parent.modelData.today ? "#111111" : !parent.modelData.inMonth ? "#40ffffff" : parent.modelData.we ? cp.cap.dim : cp.cap.fg
                            font.family: cp.cap.mono; font.pixelSize: 12; font.weight: parent.modelData.today ? Font.Bold : Font.Normal
                        }
                    }
                }
            }
        }
        Item {
            width: parent.width; height: 28
            Text { anchors.verticalCenter: parent.verticalCenter; text: "Notifications" + (Notifs.history.count > 0 ? "  ·  " + Notifs.history.count : ""); color: cp.cap.fg; font.family: cp.cap.sans; font.pixelSize: 14; font.weight: Font.DemiBold }
            Row {
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 6
                Rectangle {
                    width: dndT.implicitWidth + 36; height: 26; radius: 13
                    color: Notifs.dnd ? cp.cap.fg : "#16ffffff"
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Row { anchors.centerIn: parent; spacing: 5
                        Icon { name: Notifs.dnd ? "bell_off" : "bell"; size: 13; color: Notifs.dnd ? "#111111" : cp.cap.fg; anchors.verticalCenter: parent.verticalCenter }
                        Text { id: dndT; text: "Do not disturb"; color: Notifs.dnd ? "#111111" : cp.cap.fg; font.family: cp.cap.sans; font.pixelSize: 11 }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.setDnd(!Notifs.dnd) }
                }
                Rectangle {
                    visible: Notifs.history.count > 0
                    width: 26; height: 26; radius: 13; color: clr.containsMouse ? "#2affffff" : "#16ffffff"
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Icon { anchors.centerIn: parent; name: "clear_all"; size: 15; color: cp.cap.fg }
                    MouseArea { id: clr; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.clear() }
                }
            }
        }
    }
    ListView {
        id: notifs
        remove: Transition { ParallelAnimation { NumberAnimation { property: "opacity"; to: 0; duration: 180 } NumberAnimation { property: "x"; to: 60; duration: 220; easing.type: Easing.InCubic } } }
        displaced: Transition { NumberAnimation { property: "y"; duration: 320; easing.type: Easing.OutQuint } }
        anchors.top: top.bottom; anchors.topMargin: 8
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true; spacing: 6
        model: Notifs.history
        boundsBehavior: Flickable.StopAtBounds
        Text {
            visible: Notifs.history.count === 0
            anchors.centerIn: parent
            text: "Nothing new"
            color: "#59ffffff"; font.family: cp.cap.sans; font.pixelSize: 13
        }
        delegate: Rectangle {
            required property var model
            width: ListView.view.width; height: 62; radius: 14
            color: nm.containsMouse ? "#20ffffff" : cp.cap.tileBg
            Behavior on color { ColorAnimation { duration: 150 } }
            Image {
                id: ni; x: 10; anchors.verticalCenter: parent.verticalCenter
                width: 32; height: 32; source: parent.model.icon; sourceSize: Qt.size(64, 64); fillMode: Image.PreserveAspectFit; asynchronous: true
            }
            Column {
                anchors.left: ni.right; anchors.leftMargin: 10; anchors.right: xb.left; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter; spacing: 2
                Row {
                    width: parent.width; spacing: 6
                    Text { text: parent.parent.parent.model.app; color: cp.cap.dim; font.family: cp.cap.sans; font.pixelSize: 11 }
                    Text { text: Notifs.ago(parent.parent.parent.model.time, clock.date.getTime()); color: "#59ffffff"; font.family: cp.cap.sans; font.pixelSize: 11 }
                }
                Text { width: parent.width; text: parent.parent.model.title; elide: Text.ElideRight; color: cp.cap.fg; font.family: cp.cap.sans; font.pixelSize: 13; font.weight: Font.DemiBold }
                Text { width: parent.width; text: parent.parent.model.body; elide: Text.ElideRight; textFormat: Text.PlainText; color: "#b3ffffff"; font.family: cp.cap.sans; font.pixelSize: 12; maximumLineCount: 1 }
            }
            MouseArea { id: nm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { cp.cap.panel = ""; Notifs.open(parent.model.nid) } }
            Rectangle {
                id: xb
                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                width: 24; height: 24; radius: 12; color: xm.containsMouse ? "#33ffffff" : "#00ffffff"
                Behavior on color { ColorAnimation { duration: 150 } }
                Icon { anchors.centerIn: parent; name: "close"; size: 14; color: cp.cap.dim }
                MouseArea { id: xm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.dismiss(parent.parent.model.nid) }
            }
        }
    }
}
