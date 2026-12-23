import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import Quickshell

Item {
    id: scene

    property var ctl
    readonly property real s: Math.max(0.5, Math.min(width / 1920, height / 1080))
    readonly property string font: ctl.fontFamily
    readonly property bool awake: ctl.active && !ctl.fading

    property real intro: 0
    Component.onCompleted: { introAnim.start(); field.forceInputFocus() }
    NumberAnimation {
        id: introAnim
        target: scene; property: "intro"
        from: 0; to: 1; duration: 1100
        easing.type: Easing.OutCubic
    }
    function stage(d) { return Math.max(0, Math.min(1, (intro - d) / (1 - d))) }

    SystemClock { id: clock; precision: SystemClock.Seconds }

    Item {
        id: backdrop
        anchors.fill: parent

        LiveWallpaper {
            anchors.fill: parent
            scale: 1.07 - 0.07 * scene.intro + (scene.awake ? 0.025 : 0)
            Behavior on scale { enabled: scene.intro >= 1; NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
            blur: scene.awake ? 0.55 : 0
            Behavior on blur { NumberAnimation { duration: 550; easing.type: Easing.OutCubic } }
        }
        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: scene.awake ? 0.32 : ctl.dim
            Behavior on opacity { NumberAnimation { duration: 550; easing.type: Easing.OutCubic } }
        }
        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
            height: parent.height * 0.4
            gradient: Gradient {
                GradientStop { position: 0; color: "#00000000" }
                GradientStop { position: 1; color: "#8c000000" }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: { ctl.closePower(); ctl.wake(); field.forceInputFocus() }
    }

    Padlock {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 34 * scene.s - (1 - scene.stage(0)) * 20 * scene.s
        size: 22 * scene.s
        color: "white"
        open: ctl.unlocking ? 1 : 0
        Behavior on open { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.002 } }
        opacity: scene.stage(0) * (ctl.leaving ? 0 : 0.92)
    }

    Item {
        id: clockBox
        width: parent.width
        height: clockCol.height
        readonly property real k: scene.awake ? 1 : 0
        property real kk: k
        Behavior on kk { NumberAnimation { duration: 650; easing.type: Easing.OutQuint } }

        y: (scene.height * 0.30 - height / 2) * (1 - kk) + (scene.height * 0.15 - height / 2) * kk
           + (1 - scene.stage(0.05)) * 50 * scene.s
        scale: 1 - 0.48 * kk
        opacity: scene.stage(0.05) * (ctl.fading ? 0 : 1)
        Behavior on opacity { NumberAnimation { duration: 300 } }

        Column {
            id: clockCol
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 0
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#000000"
                shadowOpacity: 0.5
                shadowBlur: 0.9
                shadowVerticalOffset: 3
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: {
                    var t = clock.date.toLocaleDateString(Qt.locale("en_US"), "dddd d MMMM")
                    return t.charAt(0).toUpperCase() + t.slice(1)
                }
                color: "#e6ffffff"
                font.family: scene.font; font.pixelSize: 26 * scene.s; font.weight: Font.Medium
                style: Text.Raised; styleColor: "#33000000"
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                property font f: Qt.font({ family: scene.font, pixelSize: 168 * scene.s, weight: Font.DemiBold })
                RollDigit { value: Qt.formatDateTime(clock.date, "HH")[0]; font: parent.f; color: "white" }
                RollDigit { value: Qt.formatDateTime(clock.date, "HH")[1]; font: parent.f; color: "white" }
                Item {
                    width: colon.implicitWidth + 26 * scene.s
                    height: colon.implicitHeight
                    Text {
                        id: colon
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -10 * scene.s
                        text: ":"
                        font: parent.parent.f
                        color: ctl.accent
                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            NumberAnimation { from: 1; to: 0.45; duration: 1000; easing.type: Easing.InOutSine }
                            NumberAnimation { from: 0.45; to: 1; duration: 1000; easing.type: Easing.InOutSine }
                        }
                    }
                }
                RollDigit { value: Qt.formatDateTime(clock.date, "mm")[0]; font: parent.f; color: "white" }
                RollDigit { value: Qt.formatDateTime(clock.date, "mm")[1]; font: parent.f; color: "white" }
            }
        }
    }

    Item {
        id: panel
        anchors.horizontalCenter: parent.horizontalCenter
        width: 420 * scene.s
        height: panelCol.height
        y: (scene.height - height) / 2 + 30 * scene.s

        readonly property bool shown: scene.awake || ctl.unlocking
        opacity: ctl.unlocking ? 0 : (scene.awake ? 1 : 0)
        scale: ctl.unlocking ? 1.12 : (ctl.leaving ? 0.9 : 1)
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: ctl.unlocking ? 420 : 260; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 520; easing.type: Easing.OutCubic } }

        Column {
            id: panelCol
            width: parent.width
            spacing: 0

            Item {
                id: avatarBox
                anchors.horizontalCenter: parent.horizontalCenter
                width: 150 * scene.s; height: width
                scale: scene.awake ? 1 : 0.55
                Behavior on scale { SpringAnimation { spring: 3.2; damping: 0.26; epsilon: 0.002 } }

                Shape {
                    id: halo
                    anchors.centerIn: parent
                    width: parent.width * 1.9; height: width
                    preferredRendererType: Shape.CurveRenderer
                    scale: ctl.busy ? 1.1 : 1
                    Behavior on scale { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
                    property color c: ctl.failed ? "#ff453a" : ctl.accent
                    Behavior on c { ColorAnimation { duration: 300 } }
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: RadialGradient {
                            centerX: avatarBox.width * 0.95; centerY: centerX
                            focalX: centerX; focalY: centerY
                            centerRadius: avatarBox.width * 0.95
                            GradientStop { position: 0.35; color: Qt.rgba(halo.c.r, halo.c.g, halo.c.b, 0.34) }
                            GradientStop { position: 1.0; color: Qt.rgba(halo.c.r, halo.c.g, halo.c.b, 0) }
                        }
                        PathRectangle { width: avatarBox.width * 1.9; height: width }
                    }
                }

                Cookie {
                    id: cookie
                    anchors.centerIn: parent
                    width: parent.width; height: width
                    source: ctl.avatarSource
                    fillColor: ctl.accent
                    amp: ctl.busy ? 0 : (ctl.failed ? 0.1 : 0.07)
                    animate: scene.awake
                }
                Text {
                    anchors.centerIn: parent
                    visible: !cookie.ready
                    text: ctl.userName.charAt(0).toUpperCase()
                    color: "#141418"
                    font.family: scene.font; font.pixelSize: 64 * scene.s; font.weight: Font.Bold
                }

                Shape {
                    id: ring
                    anchors.centerIn: parent
                    width: parent.width + 26 * scene.s; height: width
                    preferredRendererType: Shape.CurveRenderer
                    opacity: ctl.busy || ctl.failed ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 220 } }
                    property real sweep: ctl.busy ? 95 : 360
                    Behavior on sweep { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
                    RotationAnimation on rotation {
                        from: 0; to: 360; duration: 900
                        loops: Animation.Infinite
                        running: ctl.busy
                    }
                    ShapePath {
                        strokeColor: ctl.failed ? "#ff453a" : ctl.accent
                        strokeWidth: 3.5 * scene.s
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: ring.width / 2; centerY: ring.height / 2
                            radiusX: ring.width / 2 - 3 * scene.s; radiusY: radiusX
                            startAngle: -90; sweepAngle: ring.sweep
                        }
                    }
                }
            }

            Item { width: 1; height: 22 * scene.s }

            Text {
                id: nameText
                anchors.horizontalCenter: parent.horizontalCenter
                text: ctl.userName.charAt(0).toUpperCase() + ctl.userName.slice(1)
                color: "white"
                font.family: scene.font; font.pixelSize: 26 * scene.s; font.weight: Font.DemiBold
                opacity: scene.awake ? 1 : 0
                transform: Translate { y: scene.awake ? 0 : 14 * scene.s; Behavior on y { NumberAnimation { duration: 480; easing.type: Easing.OutBack; easing.overshoot: 1.4 } } }
                Behavior on opacity { SequentialAnimation { PauseAnimation { duration: scene.awake ? 60 : 0 } NumberAnimation { duration: 320 } } }
            }

            Item { width: 1; height: 20 * scene.s }

            PasswordField {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                width: 360 * scene.s
                height: 50 * scene.s
                fontFamily: ctl.fontFamily
                fontPixelSize: 18 * scene.s
                accent: ctl.accent
                backdrop: backdrop
                live: scene.awake
                value: ctl.password
                busy: ctl.busy
                failed: ctl.failed

                opacity: scene.awake ? 1 : 0
                transform: Translate { y: scene.awake ? 0 : 22 * scene.s; Behavior on y { NumberAnimation { duration: 560; easing.type: Easing.OutBack; easing.overshoot: 1.3 } } }
                Behavior on opacity { SequentialAnimation { PauseAnimation { duration: scene.awake ? 110 : 0 } NumberAnimation { duration: 320 } } }

                onEdited: t => { var grew = t.length > ctl.password.length; ctl.edit(t); if (grew) cookie.pulse() }
                onSubmitted: ctl.tryUnlock()
                onEscaped: ctl.cancel()
            }

            Item { width: 1; height: 14 * scene.s }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                readonly property string msg: ctl.failed ? "Wrong password" : ctl.busy ? "Checking…" : ""
                width: msgText.implicitWidth + 28 * scene.s
                height: 30 * scene.s
                radius: height / 2
                color: ctl.failed ? "#66300a0a" : "#59000000"
                opacity: msg !== "" ? 1 : 0
                scale: msg !== "" ? 1 : 0.85
                Behavior on opacity { NumberAnimation { duration: 200 } }
                Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 1.6 } }
                Behavior on color { ColorAnimation { duration: 200 } }
                Text {
                    id: msgText
                    anchors.centerIn: parent
                    text: parent.msg !== "" ? parent.msg : "Checking…"
                    color: ctl.failed ? "#ff8a80" : "#e6ffffff"
                    font.family: scene.font; font.pixelSize: 14 * scene.s; font.weight: Font.DemiBold
                }
            }
        }
    }

    Connections {
        target: ctl
        function onFailedChanged() { if (ctl.failed) field.shake() }
        function onActiveChanged() { if (ctl.active) field.forceInputFocus() }
    }

    MediaPill {
        id: media
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: hint.top
        anchors.bottomMargin: 22 * scene.s
        s: scene.s
        backdrop: backdrop
        live: true
        accent: ctl.accent
        fontFamily: scene.font
        transform: Translate { y: (1 - scene.stage(0.3)) * 40 * scene.s }
        opacity: (has ? 1 : 0) * scene.stage(0.3) * (ctl.fading ? 0 : 1)
    }

    Column {
        id: hint
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30 * scene.s
        spacing: 2 * scene.s
        opacity: scene.stage(0.45) * (scene.awake || ctl.fading ? 0 : 0.75)
        Behavior on opacity { NumberAnimation { duration: 260 } }

        UiIcon {
            id: chev
            anchors.horizontalCenter: parent.horizontalCenter
            name: "chevron"
            size: 22 * scene.s
            color: "white"
            SequentialAnimation on y {
                loops: Animation.Infinite
                running: hint.opacity > 0
                NumberAnimation { from: 0; to: -5 * scene.s; duration: 900; easing.type: Easing.InOutSine }
                NumberAnimation { from: -5 * scene.s; to: 0; duration: 900; easing.type: Easing.InOutSine }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Type your password to unlock"
            color: "white"
            font.family: scene.font; font.pixelSize: 14 * scene.s; font.weight: Font.Medium
        }
    }

    PowerMenu {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 28 * scene.s
        anchors.bottomMargin: 28 * scene.s
        s: scene.s
        fontFamily: scene.font
        backdrop: backdrop
        live: true
        open: ctl.powerOpen
        onToggled: { ctl.togglePower(); field.forceInputFocus() }
        onClosed: ctl.closePower()
        onRequested: (cmd, fade) => ctl.runPower(cmd, fade)
        opacity: scene.stage(0.5) * (ctl.fading ? 0 : 1)
        Behavior on opacity { NumberAnimation { duration: 250 } }
    }

    Rectangle {
        anchors.fill: parent
        color: "#05070f"
        opacity: ctl.fading ? 1.0 : 0.0
        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation { duration: ctl.leaving ? 100 : 160 }
                NumberAnimation { duration: ctl.leaving ? 750 : 380; easing.type: Easing.InOutCubic }
            }
        }
        MouseArea { anchors.fill: parent; enabled: ctl.leaving }
    }
}
