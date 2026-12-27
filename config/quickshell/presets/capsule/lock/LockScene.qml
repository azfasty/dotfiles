import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris

Item {
    id: scene
    property var ctl
    readonly property real s: Math.max(0.5, Math.min(width / 1920, height / 1080))
    readonly property bool awake: ctl.active && !ctl.leaving
    readonly property bool typing: awake && !ctl.unlocking
    readonly property string mono: ctl.fontFamily
    readonly property string sans: "Inter Display"
    property real intro: 0
    function begin() { introAnim.start(); arrive.start() }
    Component.onCompleted: { begin(); input.forceActiveFocus() }
    NumberAnimation { id: introAnim; target: scene; property: "intro"; from: 0; to: 1; duration: 1100; easing.type: Easing.OutCubic }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property string hhmm: Qt.formatDateTime(clock.date, "HHmm")

    Item {
        id: all
        anchors.fill: parent

        LiveWallpaper {
            id: wall
            anchors.fill: parent
            blur: scene.typing ? 0.55 : 0
            Behavior on blur { NumberAnimation { duration: 520; easing.type: Easing.OutCubic } }
        }
        Rectangle { anchors.fill: parent; color: "black"; opacity: scene.typing ? 0.5 : 0.08; Behavior on opacity { NumberAnimation { duration: 520; easing.type: Easing.OutCubic } } }

        Item {
            id: big
            property real burst: 1
            property real fall: 0
            readonly property bool top_: scene.awake
            readonly property real k: scene.s * 1.35
            readonly property real small: Math.min(1, 150 * scene.s / Math.max(1, height))
            width: digits.width; height: digits.height
            transformOrigin: Item.TopLeft
            scale: top_ ? small : 1
            x: top_ ? (scene.width - width * small) / 2 : (scene.width - width) / 2
            y: top_ ? scene.height * 0.15 : scene.height * 0.24
            Behavior on x { enabled: scene.intro === 1; NumberAnimation { duration: 620; easing.type: Easing.OutQuint } }
            Behavior on y { enabled: scene.intro === 1; NumberAnimation { duration: 620; easing.type: Easing.OutQuint } }
            Behavior on scale { enabled: scene.intro === 1; NumberAnimation { duration: 620; easing.type: Easing.OutQuint } }
            Grid {
                id: digits
                columns: 5
                columnSpacing: 22 * big.k; rowSpacing: 30 * big.k
                BlockDigit { value: scene.hhmm[0]; seed: 1; burst: big.burst; fall: big.fall; block: 30 * big.k; gap: 5 * big.k }
                BlockDigit { value: scene.hhmm[1]; seed: 2; burst: big.burst; fall: big.fall; block: 30 * big.k; gap: 5 * big.k }
                BlockDigit { value: ":"; seed: 3; burst: big.burst; fall: big.fall; block: 30 * big.k; gap: 5 * big.k; off: "transparent" }
                BlockDigit { value: scene.hhmm[2]; seed: 4; burst: big.burst; fall: big.fall; block: 30 * big.k; gap: 5 * big.k }
                BlockDigit { value: scene.hhmm[3]; seed: 5; burst: big.burst; fall: big.fall; block: 30 * big.k; gap: 5 * big.k }
            }
            NumberAnimation { id: arrive; target: big; property: "burst"; from: 1; to: 0; duration: 1100; easing.type: Easing.OutQuint }
            SequentialAnimation {
                id: shatter
                PropertyAction { target: big; property: "fall"; value: 1 }
                NumberAnimation { target: big; property: "burst"; to: -0.05; duration: 110; easing.type: Easing.OutQuad }
                NumberAnimation { target: big; property: "burst"; to: 1; duration: 720; easing.type: Easing.OutCubic }
            }
        }

        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
            height: 340 * scene.s
            opacity: rest.opacity
            gradient: Gradient { GradientStop { position: 0; color: "#00000000" } GradientStop { position: 1; color: "#b0000000" } }
        }

        MouseArea { anchors.fill: parent; onClicked: { ctl.wake(); input.forceActiveFocus() } }

        Item {
            id: rest
            anchors.fill: parent
            opacity: scene.typing || ctl.unlocking ? 0 : scene.intro
            Behavior on opacity { enabled: scene.intro === 1; NumberAnimation { duration: 320; easing.type: Easing.InOutQuad } }
            Column {
                anchors.left: parent.left; anchors.leftMargin: 70 * scene.s
                anchors.bottom: parent.bottom; anchors.bottomMargin: 64 * scene.s - (1 - scene.intro) * 30 * scene.s
                spacing: -14 * scene.s
                Text { text: Qt.locale("en_US").toString(clock.date, "dddd").toLowerCase(); color: "#73ffffff"; font.family: scene.sans; font.weight: Font.Thin; font.pixelSize: 96 * scene.s }
                Text { text: Qt.locale("en_US").toString(clock.date, "d MMMM"); color: "white"; font.family: scene.sans; font.weight: Font.Black; font.pixelSize: 58 * scene.s }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom; anchors.bottomMargin: 40 * scene.s
                text: "type your password"
                color: "#a6ffffff"; font.family: scene.mono; font.pixelSize: 13 * scene.s
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.43
            spacing: 16 * scene.s
            opacity: scene.typing ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: 260 } }
            transform: Translate { y: scene.typing ? 0 : ctl.unlocking ? -24 * scene.s : 26 * scene.s; Behavior on y { NumberAnimation { duration: 480; easing.type: Easing.OutQuint } } }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 104 * scene.s; height: width
                ClippingRectangle {
                    anchors.fill: parent; anchors.margins: 4
                    radius: width / 2
                    color: "#22ffffff"
                    Image { anchors.fill: parent; source: ctl.avatarSource; sourceSize: Qt.size(208, 208); fillMode: Image.PreserveAspectCrop; visible: status === Image.Ready }
                }

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    RotationAnimation on rotation { running: ctl.busy; loops: Animation.Infinite; from: 0; to: 360; duration: 900 }
                    ShapePath {
                        strokeColor: ctl.failed ? "#ff6b6b" : "#e6ffffff"; strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: 52 * scene.s; centerY: 52 * scene.s; radiusX: 50.5 * scene.s; radiusY: 50.5 * scene.s; startAngle: -90; sweepAngle: ctl.busy ? 100 : 360; Behavior on sweepAngle { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } } }
                    }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: ctl.userName
                color: "white"; font.family: scene.sans; font.pixelSize: 24 * scene.s; font.weight: Font.Bold
            }

            Item {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                width: 460 * scene.s; height: 74 * scene.s
                property int count: 0
                property bool red: false
                readonly property real cell: Math.min(26 * scene.s, (width - 20 * scene.s) / Math.max(1, count))
                transform: Translate { id: shakeT }
                Repeater {
                    model: field.count
                    Rectangle {
                        id: dotb
                        required property int index
                        readonly property real drop: Math.max(0, Math.min(1, field.falling * 1.5 - (index % 5) * 0.1))
                        width: Math.min(18 * scene.s, field.cell * 0.72); height: width; radius: width * 0.14
                        x: field.width / 2 + (index - (field.count - 1) / 2) * field.cell - width / 2
                        Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        y: 14 * scene.s + drop * drop * 150 * scene.s
                        rotation: drop * (index % 2 ? 70 : -55)
                        opacity: 1 - drop
                        color: field.red ? "#ff6b6b" : "white"
                        Behavior on color { ColorAnimation { duration: 140 } }
                        scale: 0
                        Component.onCompleted: scale = 1
                        Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 2.4 } }
                    }
                }
                property real falling: 0
                SequentialAnimation {
                    id: wrong
                    PropertyAction { target: field; property: "red"; value: true }
                    NumberAnimation { target: shakeT; property: "x"; to: -12; duration: 50 }
                    NumberAnimation { target: shakeT; property: "x"; to: 12; duration: 70 }
                    NumberAnimation { target: shakeT; property: "x"; to: -7; duration: 60 }
                    NumberAnimation { target: shakeT; property: "x"; to: 0; duration: 60 }
                    NumberAnimation { target: field; property: "falling"; from: 0; to: 1; duration: 520; easing.type: Easing.InQuad }
                    ScriptAction { script: { field.count = ctl.password.length; field.falling = 0; field.red = false } }
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 44 * scene.s; height: 2; radius: 1
                    width: ctl.busy ? 60 * scene.s : 220 * scene.s
                    color: field.red ? "#ff6b6b" : "#66ffffff"
                    Behavior on width { NumberAnimation { duration: 380; easing.type: Easing.OutQuint } }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 54 * scene.s
                    text: ctl.busy ? "checking" : ctl.failed ? "wrong password" : field.count === 0 ? "password" : ""
                    color: ctl.failed ? "#ff8a80" : "#8cffffff"; font.family: scene.mono; font.pixelSize: 13 * scene.s
                }
            }
        }
        TextInput {
            id: input
            width: 1; height: 1; opacity: 0
            echoMode: TextInput.Password
            text: ctl.password
            onTextChanged: if (text !== ctl.password) ctl.edit(text)
            onAccepted: ctl.tryUnlock()
            Keys.onEscapePressed: { ctl.cancel(); text = "" }
            Keys.onPressed: ctl.wake()
        }
        Connections {
            target: ctl
            function onFailedChanged() { if (ctl.failed) wrong.restart() }
            function onActiveChanged() { if (ctl.active) input.forceActiveFocus() }
            function onUnlockingChanged() { if (ctl.unlocking) shatter.restart(); else { shatter.stop(); big.burst = 0; big.fall = 0 } }
            function onPasswordChanged() {
                const n = ctl.password.length
                if (n === 0 && input.text !== "") input.text = ""

                if (n > 0) { if (wrong.running) { wrong.stop(); shakeT.x = 0; field.falling = 0; field.red = false } field.count = n }
                else Qt.callLater(() => { if (!ctl.failed && !ctl.unlocking && ctl.password === "") field.count = 0 })
            }
        }

        Rectangle {
            id: tune
            readonly property var player: {
                const ps = Mpris.players.values.filter(p => (p.trackTitle || "") !== "")
                return ps.find(p => p.isPlaying) || ps[0] || null
            }
            visible: player !== null && opacity > 0.01
            opacity: ctl.unlocking || ctl.leaving ? 0 : scene.intro
            Behavior on opacity { enabled: scene.intro === 1; NumberAnimation { duration: 240 } }
            anchors.right: parent.right; anchors.rightMargin: 60 * scene.s
            anchors.bottom: parent.bottom; anchors.bottomMargin: 64 * scene.s
            width: 360 * scene.s; height: 84 * scene.s; radius: 22 * scene.s
            color: "#8c0e0e10"; border.width: 1; border.color: "#33ffffff"
            ClippingRectangle {
                id: art
                x: 12 * scene.s; anchors.verticalCenter: parent.verticalCenter
                width: 60 * scene.s; height: width; radius: 13 * scene.s; color: "#22ffffff"
                Image { anchors.fill: parent; source: tune.player ? tune.player.trackArtUrl : ""; sourceSize: Qt.size(160, 160); fillMode: Image.PreserveAspectCrop; asynchronous: true }
            }
            Column {
                anchors.left: art.right; anchors.leftMargin: 13 * scene.s
                anchors.right: keys.left; anchors.rightMargin: 8 * scene.s
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3 * scene.s
                Text { width: parent.width; elide: Text.ElideRight; text: tune.player ? tune.player.trackTitle : ""; color: "white"; font.family: "Inter"; font.pixelSize: 14 * scene.s; font.weight: Font.DemiBold }
                Text { width: parent.width; elide: Text.ElideRight; text: tune.player ? tune.player.trackArtist : ""; color: "#99ffffff"; font.family: "Inter"; font.pixelSize: 12 * scene.s }
            }
            Row {
                id: keys
                anchors.right: parent.right; anchors.rightMargin: 10 * scene.s
                anchors.verticalCenter: parent.verticalCenter
                Repeater {
                    model: [
                        { d: "M6 6h2v12H6zm3.5 6l8.5 6V6z", a: () => tune.player.previous() },
                        { d: "", a: () => tune.player.togglePlaying() },
                        { d: "M6 18l8.5-6L6 6v12zM16 6v12h2V6h-2z", a: () => tune.player.next() }
                    ]
                    Rectangle {
                        id: key
                        required property var modelData
                        width: 32 * scene.s; height: width; radius: width / 2
                        color: km.containsMouse ? "#2effffff" : "#00ffffff"
                        Behavior on color { ColorAnimation { duration: 140 } }
                        Shape {
                            anchors.centerIn: parent
                            width: 24; height: 24; scale: 0.85 * scene.s
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                fillColor: "white"; strokeColor: "transparent"
                                PathSvg { path: key.modelData.d !== "" ? key.modelData.d : tune.player && tune.player.isPlaying ? "M6 19h4V5H6v14zm8-14v14h4V5h-4z" : "M8 5v14l11-7z" }
                            }
                        }
                        MouseArea { id: km; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (tune.player) key.modelData.a() }
                    }
                }
            }
        }

        Row {
            id: pw
            anchors.right: parent.right; anchors.top: parent.top
            anchors.margins: 30 * scene.s
            spacing: 10 * scene.s
            property string armed: ""
            Timer { id: disarm; interval: 2500; onTriggered: pw.armed = "" }
            opacity: ctl.unlocking || ctl.leaving ? 0 : scene.intro
            Behavior on opacity { enabled: scene.intro === 1; NumberAnimation { duration: 240 } }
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
                    border.width: 1; border.color: armed ? "#ff6b6b" : "#66ffffff"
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
    }

    ShaderEffect {
        anchors.fill: parent
        visible: ctl.leaving
        property var source: ShaderEffectSource { sourceItem: ctl.leaving ? all : null; hideSource: true }
        property real t: 0
        property real aspect: width / Math.max(1, height)
        fragmentShader: Qt.resolvedUrl("tvoff.frag.qsb")
        NumberAnimation on t { running: ctl.leaving; from: 0; to: 1; duration: 1150 }
        MouseArea { anchors.fill: parent; enabled: ctl.leaving; cursorShape: Qt.BlankCursor }
    }

    Rectangle {
        anchors.fill: parent; color: "black"
        opacity: ctl.unlocking && wall.isVideo ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 560; easing.type: Easing.InQuad } }
    }
}
