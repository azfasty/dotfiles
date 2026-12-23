import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: scene
    property var ctl
    readonly property real s: Math.max(0.5, Math.min(width / 1920, height / 1080))
    readonly property bool awake: ctl.active && !ctl.fading
    readonly property string mono: ctl.fontFamily
    property real intro: 0
    Component.onCompleted: { introAnim.start(); input.forceActiveFocus() }
    NumberAnimation { id: introAnim; target: scene; property: "intro"; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property string hhmm: Qt.formatDateTime(clock.date, "HHmm")

    LiveWallpaper {
        anchors.fill: parent
        blur: scene.awake ? 0.6 : 0.15
        Behavior on blur { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
        scale: 1.05 - 0.05 * scene.intro
    }
    Rectangle { anchors.fill: parent; color: "black"; opacity: scene.awake ? 0.55 : 0.3; Behavior on opacity { NumberAnimation { duration: 500 } } }

    MouseArea { anchors.fill: parent; onClicked: { ctl.wake(); input.forceActiveFocus() } }

    Column {
        id: clockCol
        anchors.horizontalCenter: parent.horizontalCenter
        y: (scene.awake ? parent.height * 0.14 : parent.height * 0.26) + (1 - scene.intro) * 40 * scene.s
        Behavior on y { NumberAnimation { duration: 600; easing.type: Easing.OutQuint } }
        spacing: 20 * scene.s
        opacity: scene.intro * (ctl.fading ? 0 : 1)
        Behavior on opacity { NumberAnimation { duration: 300 } }
        scale: scene.awake ? 0.7 : 1
        Behavior on scale { NumberAnimation { duration: 600; easing.type: Easing.OutQuint } }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 26 * scene.s
            BlockDigit { value: scene.hhmm[0]; block: 34 * scene.s; gap: 6 * scene.s }
            BlockDigit { value: scene.hhmm[1]; block: 34 * scene.s; gap: 6 * scene.s }
            BlockDigit { value: ":"; block: 34 * scene.s; gap: 6 * scene.s; off: "transparent" }
            BlockDigit { value: scene.hhmm[2]; block: 34 * scene.s; gap: 6 * scene.s }
            BlockDigit { value: scene.hhmm[3]; block: 34 * scene.s; gap: 6 * scene.s }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale("en_US").toString(clock.date, "dddd d MMMM").toLowerCase()
            color: "#e6ffffff"; font.family: scene.mono; font.pixelSize: 22 * scene.s; font.letterSpacing: 3
        }
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.52
        spacing: 18 * scene.s
        opacity: scene.awake ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 280 } }
        transform: Translate { y: scene.awake ? 0 : 20 * scene.s; Behavior on y { NumberAnimation { duration: 450; easing.type: Easing.OutBack } } }

        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 96 * scene.s; height: width
            ClippingRectangle {
                anchors.fill: parent; anchors.margins: 3
                radius: width / 2
                color: "#22ffffff"
                Image {
                    anchors.fill: parent
                    source: ctl.avatarSource
                    sourceSize: Qt.size(192, 192)
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                }
            }
            Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border.width: 2; border.color: "#e6ffffff" }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: ctl.userName
            color: "white"; font.family: scene.mono; font.pixelSize: 18 * scene.s; font.weight: Font.Bold
        }
        Rectangle {
            id: pill
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340 * scene.s; height: 50 * scene.s; radius: height / 2
            color: "#66000000"
            border.width: 1.5
            border.color: ctl.failed ? "#ff6b6b" : ctl.busy ? "#ffffff" : "#b3ffffff"
            Behavior on border.color { ColorAnimation { duration: 200 } }
            transform: Translate { id: shakeT }
            SequentialAnimation {
                id: shake
                NumberAnimation { target: shakeT; property: "x"; to: -10; duration: 50 }
                NumberAnimation { target: shakeT; property: "x"; to: 10; duration: 70 }
                NumberAnimation { target: shakeT; property: "x"; to: -6; duration: 60 }
                NumberAnimation { target: shakeT; property: "x"; to: 0; duration: 60 }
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
            Row {
                anchors.centerIn: parent
                spacing: 9 * scene.s
                visible: ctl.password.length > 0
                Repeater {
                    model: Math.min(ctl.password.length, 18)
                    Rectangle { width: 9 * scene.s; height: width; radius: 2 * scene.s; color: "white" }
                }
            }
            Text {
                anchors.centerIn: parent
                visible: ctl.password.length === 0
                text: ctl.busy ? "checking…" : ctl.failed ? "wrong password" : "password"
                color: ctl.failed ? "#ff8a80" : "#80ffffff"; font.family: scene.mono; font.pixelSize: 14 * scene.s
            }
        }
    }
    Connections {
        target: ctl
        function onFailedChanged() { if (ctl.failed) { shake.start(); input.text = "" } }
        function onActiveChanged() { if (ctl.active) input.forceActiveFocus() }
        function onPasswordChanged() { if (ctl.password === "" && input.text !== "") input.text = "" }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 40 * scene.s
        text: "type your password to unlock"
        color: "#99ffffff"; font.family: scene.mono; font.pixelSize: 13 * scene.s
        opacity: scene.awake || ctl.fading ? 0 : scene.intro
        Behavior on opacity { NumberAnimation { duration: 250 } }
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
                width: lbl.implicitWidth + 30 * scene.s; height: 34 * scene.s; radius: height / 2
                color: armed ? "#ff6b6b" : pm.containsMouse ? "#33ffffff" : "#59000000"
                border.width: 1; border.color: armed ? "#ff6b6b" : "#80ffffff"
                Text { id: lbl; anchors.centerIn: parent; text: parent.armed ? "confirm ?" : parent.modelData.label; color: parent.armed ? "#111111" : "white"; font.family: scene.mono; font.pixelSize: 12 * scene.s }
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
        Behavior on opacity { SequentialAnimation { PauseAnimation { duration: ctl.leaving ? 100 : 160 } NumberAnimation { duration: ctl.leaving ? 750 : 380 } } }
        MouseArea { anchors.fill: parent; enabled: ctl.leaving }
    }
}
