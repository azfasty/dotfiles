import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: scene
    property var ctl
    readonly property real s: Math.max(0.5, Math.min(width / 1920, height / 1080))
    readonly property bool awake: ctl.active && !ctl.fading
    readonly property string mono: ctl.fontFamily
    readonly property color fg: "#e6e6e6"
    readonly property color dim: "#7c7c7c"
    property string host: "arch"
    property real intro: 0
    Component.onCompleted: { introAnim.start(); input.forceActiveFocus() }
    NumberAnimation { id: introAnim; target: scene; property: "intro"; from: 0; to: 1; duration: 500; easing.type: Easing.OutCubic }

    FileView { path: "/etc/hostname"; printErrors: false; onLoaded: scene.host = text().trim() || "arch" }
    SystemClock { id: clock; precision: SystemClock.Seconds }
    readonly property string hhmm: Qt.formatDateTime(clock.date, "HHmm")
    readonly property string ss: Qt.formatDateTime(clock.date, "ss")

    Rectangle { anchors.fill: parent; color: "black" }
    LiveWallpaper { anchors.fill: parent; blur: 0.5; opacity: 0.22 }

    MouseArea { anchors.fill: parent; onClicked: { ctl.wake(); input.forceActiveFocus() } }

    Column {
        x: 40 * scene.s; y: 34 * scene.s
        spacing: 4 * scene.s
        opacity: scene.intro * (ctl.fading ? 0 : 1)
        Text { text: "Arch Linux (" + scene.host + ") — session locked"; color: scene.dim; font.family: scene.mono; font.pixelSize: 14 * scene.s }
        Text { text: "[  ok  ] hyprland · quickshell · pam"; color: scene.dim; font.family: scene.mono; font.pixelSize: 14 * scene.s }
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (scene.awake ? parent.height * 0.18 : parent.height * 0.3) + (1 - scene.intro) * 30 * scene.s
        Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.OutQuint } }
        spacing: 26 * scene.s
        opacity: scene.intro * (ctl.fading ? 0 : 1)
        Behavior on opacity { NumberAnimation { duration: 250 } }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20 * scene.s
            SevenSeg { value: scene.hhmm[0]; th: 18 * scene.s; on: scene.fg; off: "#121212" }
            SevenSeg { value: scene.hhmm[1]; th: 18 * scene.s; on: scene.fg; off: "#121212" }
            SevenSeg { value: ":"; th: 18 * scene.s; on: scene.fg }
            SevenSeg { value: scene.hhmm[2]; th: 18 * scene.s; on: scene.fg; off: "#121212" }
            SevenSeg { value: scene.hhmm[3]; th: 18 * scene.s; on: scene.fg; off: "#121212" }
            Row {
                anchors.bottom: parent.bottom
                spacing: 6 * scene.s
                SevenSeg { value: scene.ss[0]; th: 5 * scene.s; on: scene.dim; off: "#121212" }
                SevenSeg { value: scene.ss[1]; th: 5 * scene.s; on: scene.dim; off: "#121212" }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale("en_US").toString(clock.date, "dddd d MMMM yyyy").toLowerCase()
            color: scene.dim; font.family: scene.mono; font.pixelSize: 20 * scene.s; font.letterSpacing: 4
        }
    }

    Rectangle {
        id: box
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.6
        width: 520 * scene.s; height: 112 * scene.s
        color: "#e6000000"
        border.width: 1
        border.color: ctl.failed ? "#ff5f5f" : scene.awake ? scene.fg : "#555555"
        Behavior on border.color { ColorAnimation { duration: 150 } }
        opacity: scene.intro * (ctl.fading ? 0 : 1)
        transform: Translate { id: shakeT }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: shakeT; property: "x"; to: -10; duration: 50 }
            NumberAnimation { target: shakeT; property: "x"; to: 10; duration: 70 }
            NumberAnimation { target: shakeT; property: "x"; to: -6; duration: 60 }
            NumberAnimation { target: shakeT; property: "x"; to: 0; duration: 60 }
        }
        Rectangle {
            x: 12 * scene.s; y: -height / 2
            width: lt.implicitWidth + 10; height: lt.implicitHeight; color: "black"
            Text { id: lt; anchors.centerIn: parent; text: "login"; color: scene.fg; font.family: scene.mono; font.pixelSize: 13 * scene.s; font.bold: true }
        }
        TextInput {
            id: input
            anchors.fill: parent
            opacity: 0
            echoMode: TextInput.Password
            text: ctl.password
            onTextChanged: if (text !== ctl.password) ctl.edit(text)
            onAccepted: ctl.tryUnlock()
            Keys.onEscapePressed: { ctl.cancel(); text = "" }
            Keys.onPressed: ctl.wake()
        }
        Column {
            x: 22 * scene.s
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10 * scene.s
            Text { text: scene.host + " login: " + ctl.userName; color: scene.fg; font.family: scene.mono; font.pixelSize: 17 * scene.s }
            Row {
                Text {
                    text: "password: " + "*".repeat(Math.min(ctl.password.length, 24))
                    color: scene.fg; font.family: scene.mono; font.pixelSize: 17 * scene.s
                }
                Rectangle {
                    width: 10 * scene.s; height: 20 * scene.s
                    anchors.verticalCenter: parent.verticalCenter
                    color: scene.fg
                    visible: !ctl.busy && blink.on
                    Timer { id: blink; property bool on: true; interval: 530; repeat: true; running: true; onTriggered: on = !on }
                }
            }
        }
        Text {
            anchors.right: parent.right; anchors.rightMargin: 14 * scene.s
            anchors.bottom: parent.bottom; anchors.bottomMargin: 8 * scene.s
            text: ctl.busy ? "checking…" : ctl.failed ? "Login incorrect" : "enter ↵"
            color: ctl.failed ? "#ff5f5f" : scene.dim; font.family: scene.mono; font.pixelSize: 12 * scene.s
        }
    }
    Connections {
        target: ctl
        function onFailedChanged() { if (ctl.failed) { shake.start(); input.text = "" } }
        function onActiveChanged() { if (ctl.active) input.forceActiveFocus() }
        function onPasswordChanged() { if (ctl.password === "" && input.text !== "") input.text = "" }
    }

    Row {
        id: pw
        anchors.right: parent.right; anchors.bottom: parent.bottom
        anchors.margins: 30 * scene.s
        spacing: 10 * scene.s
        property string armed: ""
        Timer { id: disarm; interval: 2500; onTriggered: pw.armed = "" }
        opacity: ctl.fading ? 0 : scene.intro
        Repeater {
            model: [
                { id: "suspend", label: "sleep", confirm: false, fade: false, cmd: ["systemctl", "suspend"] },
                { id: "reboot", label: "restart", confirm: true, fade: true, cmd: ["systemctl", "reboot"] },
                { id: "poweroff", label: "shut down", confirm: true, fade: true, cmd: ["systemctl", "poweroff"] }
            ]
            Rectangle {
                required property var modelData
                readonly property bool armed: pw.armed === modelData.id
                readonly property bool lit: armed || pm.containsMouse
                width: lbl.implicitWidth + 16 * scene.s; height: 26 * scene.s
                color: armed ? "#ff5f5f" : pm.containsMouse ? scene.fg : "transparent"
                Text { id: lbl; anchors.centerIn: parent; text: parent.armed ? "[ confirm ? ]" : "[ " + parent.modelData.label + " ]"; color: parent.lit ? "#000000" : scene.dim; font.family: scene.mono; font.pixelSize: 13 * scene.s }
                MouseArea {
                    id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const a = parent.modelData
                        if (a.confirm && pw.armed !== a.id) { pw.armed = a.id; disarm.restart(); return }
                        ctl.runPower(a.cmd, a.fade)
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent; color: "black"
        opacity: ctl.fading ? 1 : 0
        Behavior on opacity { SequentialAnimation { PauseAnimation { duration: ctl.leaving ? 100 : 120 } NumberAnimation { duration: ctl.leaving ? 700 : 300 } } }
        MouseArea { anchors.fill: parent; enabled: ctl.leaving }
    }
}
