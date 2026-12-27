import qs.core.services
import qs.core.ui
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Scope {
    id: root

    readonly property string dir: decodeURIComponent(Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, ""))

    component UiIcon: Item {
        id: ic
        property string name: "play"
        property color color: "white"
        property real size: 24
        width: size
        height: size

        readonly property var paths: ({
            play: "M8 5v14l11-7z",
            pause: "M6 19h4V5H6v14zm8-14v14h4V5h-4z",
            next: "M6 18l8.5-6L6 6v12zM16 6v12h2V6h-2z",
            prev: "M6 6h2v12H6zm3.5 6l8.5 6V6z",
            expand_more: "M16.59 8.59L12 13.17 7.41 8.59 6 10l6 6 6-6z",
            expand_less: "M12 8l-6 6 1.41 1.41L12 10.83l4.59 4.58L18 14z",
            volume: "M3 9v6h4l5 5V4L7 9H3zm13.5 3c0-1.77-1.02-3.29-2.5-4.03v8.05c1.48-.73 2.5-2.25 2.5-4.02zM14 3.23v2.06c2.89.86 5 3.54 5 6.71s-2.11 5.85-5 6.71v2.06c4.01-.91 7-4.49 7-8.77s-2.99-7.86-7-8.77z",
            mute: "M16.5 12c0-1.77-1.02-3.29-2.5-4.03v2.21l2.45 2.45c.03-.2.05-.41.05-.63zm2.5 0c0 .94-.2 1.82-.54 2.64l1.51 1.51C20.63 14.91 21 13.5 21 12c0-4.28-2.99-7.86-7-8.77v2.06c2.89.86 5 3.54 5 6.71zM4.27 3L3 4.27 7.73 9H3v6h4l5 5v-6.73l4.25 4.25c-.67.52-1.42.93-2.25 1.18v2.06c1.38-.31 2.63-.95 3.69-1.81L19.73 21 21 19.73l-9-9L4.27 3zM12 4L9.91 6.09 12 8.18V4z",
            power: "M13 3h-2v10h2V3zm4.83 2.17l-1.42 1.42C17.99 7.86 19 9.81 19 12c0 3.87-3.13 7-7 7s-7-3.13-7-7c0-2.19 1.01-4.14 2.58-5.42L6.17 5.17C4.23 6.82 3 9.26 3 12c0 4.97 4.03 9 9 9s9-4.03 9-9c0-2.74-1.23-5.18-3.17-6.83z",
            restart: "M17.65 6.35C16.2 4.9 14.21 4 12 4c-4.42 0-7.99 3.58-7.99 8s3.57 8 7.99 8c3.73 0 6.84-2.55 7.73-6h-2.08c-.82 2.33-3.04 4-5.65 4-3.31 0-6-2.69-6-6s2.69-6 6-6c1.66 0 3.14.69 4.22 1.78L13 11h7V4l-2.35 2.35z",
            lock: "M18 8h-1V6c0-2.76-2.24-5-5-5S7 3.24 7 6v2H6c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V10c0-1.1-.9-2-2-2zm-6 9c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2zm3.1-9H8.9V6c0-1.71 1.39-3.1 3.1-3.1 1.71 0 3.1 1.39 3.1 3.1v2z",
            moon: "M12 3c-4.97 0-9 4.03-9 9s4.03 9 9 9 9-4.03 9-9c0-.46-.04-.92-.1-1.36-.98 1.37-2.58 2.26-4.4 2.26-2.98 0-5.4-2.42-5.4-5.4 0-1.81.89-3.42 2.26-4.4-.44-.06-.9-.1-1.36-.1z",
            logout: "M17 7l-1.41 1.41L18.17 11H8v2h10.17l-2.58 2.58L17 17l5-5zM4 5h8V3H4c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h8v-2H4V5z",
            image: "M21 19V5c0-1.1-.9-2-2-2H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2zM8.5 13.5l2.5 3.01L14.5 12l4.5 6H5l3.5-4.5z",
            movie: "M18 4l2 4h-3l-2-4h-2l2 4h-3l-2-4H8l2 4H7L5 4H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V4h-4z",
            dashboard: "M3 13h8V3H3v10zm0 8h8v-6H3v6zm10 0h8V11h-8v10zm0-18v6h8V3h-8z",
            queue_music: "M15 6H3v2h12V6zm0 4H3v2h12v-2zM3 16h8v-2H3v2zM17 6v8.18c-.31-.11-.65-.18-1-.18-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3V8h3V6h-5z",
            shuffle: "M10.59 9.17L5.41 4 4 5.41l5.17 5.17 1.42-1.41zM14.5 4l2.04 2.04L4 18.59 5.41 20 17.96 7.46 20 9.5V4h-5.5zm.33 9.41l-1.41 1.41 3.13 3.13L14.5 20H20v-5.5l-2.04 2.04-3.13-3.13z",
            repeat: "M7 7h10v3l4-4-4-4v3H5v6h2V7zm10 10H7v-3l-4 4 4 4v-3h12v-6h-2v4z",
            repeat_one: "M7 7h10v3l4-4-4-4v3H5v6h2V7zm10 10H7v-3l-4 4 4 4v-3h12v-6h-2v4zm-4-2V9h-1l-2 1v1h1.5v4H13z",
            more_vert: "M12 8c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm0 2c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2zm0 6c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2z",
            sad: "M11.99 2C6.47 2 2 6.48 2 12s4.47 10 9.99 10C17.52 22 22 17.52 22 12S17.52 2 11.99 2zM12 20c-4.42 0-8-3.58-8-8s3.58-8 8-8 8 3.58 8 8-3.58 8-8 8zm4.5-10.5c0 .83-.67 1.5-1.5 1.5s-1.5-.67-1.5-1.5.67-1.5 1.5-1.5 1.5.67 1.5 1.5zm-7 0c0 .83-.67 1.5-1.5 1.5S6.5 10.33 6.5 9.5 7.17 8 8 8s1.5.67 1.5 1.5zm2.5 4c-2.33 0-4.31 1.46-5.11 3.5h10.22c-.8-2.04-2.78-3.5-5.11-3.5z",
            subject: "M14 17H4v2h10v-2zm6-8H4v2h16V9zM4 15h16v-2H4v2zM4 5v2h16V5H4z",
            mic: "M12 14c1.66 0 2.99-1.34 2.99-3L15 5c0-1.66-1.34-3-3-3S9 3.34 9 5v6c0 1.66 1.34 3 3 3zm5.3-3c0 3-2.54 5.1-5.3 5.1S6.7 14 6.7 11H5c0 3.41 2.72 6.23 6 6.72V21h2v-3.28c3.28-.48 6-3.3 6-6.72h-1.7z",
            mic_off: "M19 11h-1.7c0 .74-.16 1.43-.43 2.05l1.23 1.23c.56-.98.9-2.09.9-3.28zm-4.02.17c0-.06.02-.11.02-.17V5c0-1.66-1.34-3-3-3S9 3.34 9 5v.18l5.98 5.99zM4.27 3L3 4.27l6.01 6.01V11c0 1.66 1.33 3 2.99 3 .22 0 .44-.03.65-.08l1.66 1.66c-.71.33-1.5.52-2.31.52-2.76 0-5.3-2.1-5.3-5.1H5c0 3.41 2.72 6.23 6 6.72V21h2v-3.28c.91-.13 1.77-.45 2.54-.9L19.73 21 21 19.73 4.27 3z",
            bell: "M12 22c1.1 0 2-.9 2-2h-4c0 1.1.89 2 2 2zm6-6v-5c0-3.07-1.64-5.64-4.5-6.32V4c0-.83-.67-1.5-1.5-1.5s-1.5.67-1.5 1.5v.68C7.63 5.36 6 7.92 6 11v5l-2 2v1h16v-1l-2-2z",
            bell_off: "M20 18.69L7.84 6.14 5.27 3.49 4 4.76l2.8 2.8v.01c-.52.99-.8 2.16-.8 3.42v5l-2 2v1h13.73l2 2L21 19.72l-1-1.03zM12 22c1.11 0 2-.89 2-2h-4c0 1.11.89 2 2 2zm6-7.32V11c0-3.08-1.64-5.64-4.5-6.32V4c0-.83-.67-1.5-1.5-1.5s-1.5.67-1.5 1.5v.68c-.15.03-.29.08-.42.12-.1.03-.2.07-.3.11h-.01c-.01 0-.01 0-.02.01-.23.09-.46.2-.68.31 0 0-.01 0-.01.01L18 14.68z",
            close: "M19 6.41L17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z",
            chevron_left: "M15.41 7.41L14 6l-6 6 6 6 1.41-1.41L10.83 12z",
            chevron_right: "M10 6L8.59 7.41 13.17 12l-4.58 4.59L10 18l6-6z",
            clear_all: "M5 13h14v-2H5v2zm-2 4h14v-2H3v2zM7 7v2h14V7H7z",
            library_music: "M20 2H8c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm-2 5h-3v5.5c0 1.38-1.12 2.5-2.5 2.5S10 13.88 10 12.5s1.12-2.5 2.5-2.5c.57 0 1.08.19 1.5.51V5h4v2zM4 6H2v14c0 1.1.9 2 2 2h14v-2H4V6z"
        })

        Shape {
            width: 24
            height: 24
            scale: ic.size / 24
            transformOrigin: Item.TopLeft
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: ic.color
                Behavior on fillColor { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
                strokeColor: "transparent"
                fillRule: ShapePath.OddEvenFill
                PathSvg { path: ic.paths[ic.name] || "" }
            }
        }

    }

    component UiButton: Item {
        id: btn
        property string icon: "play"
        property real diameter: 40
        property real iconSize: 22
        property bool filled: false
        property color fillColor: "white"
        property color iconColor: "white"
        property color filledIconColor: "black"
        property color idleColor: "transparent"
        property color hoverColor: "#26ffffff"
        property color pressColor: "#40ffffff"
        signal clicked()

        width: diameter
        height: diameter

        scale: ma.pressed ? 0.86 : (ma.containsMouse ? 1.07 : 1.0)
        Behavior on scale { SpringAnimation { spring: 6; damping: 0.4; epsilon: 0.005 } }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: btn.filled ? btn.fillColor
                 : ma.pressed ? btn.pressColor
                 : ma.containsMouse ? btn.hoverColor : btn.idleColor
            Behavior on color { ColorAnimation { duration: 130 } }
        }

        UiIcon {
            anchors.centerIn: parent
            name: btn.icon
            size: btn.iconSize
            color: btn.filled ? btn.filledIconColor : btn.iconColor
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }

    }

    component UiMediaButton: Item {
        id: mb
        property string kind: "play"
        property real diameter: 52
        property real glyphSize: 36
        signal clicked()

        width: diameter
        height: diameter

        scale: ma.pressed ? 0.86 : (ma.containsMouse ? 1.05 : 1.0)
        opacity: ma.pressed ? 0.65 : 1.0
        Behavior on scale { SpringAnimation { spring: 6; damping: 0.4; epsilon: 0.005 } }
        Behavior on opacity { NumberAnimation { duration: 90 } }

        Item {
            anchors.centerIn: parent
            width: mb.glyphSize
            height: mb.glyphSize

            Shape {
                width: 24; height: 24
                scale: mb.glyphSize / 24
                transformOrigin: Item.TopLeft
                preferredRendererType: Shape.CurveRenderer
                opacity: mb.kind === "prev" ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 120 } }
                ShapePath {
                    fillColor: "white"; strokeColor: "white"; strokeWidth: 1.5; joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M2.6 12 L11 6.6 L11 17.4 Z" }
                }
                ShapePath {
                    fillColor: "white"; strokeColor: "white"; strokeWidth: 1.5; joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M13.2 12 L21.6 6.6 L21.6 17.4 Z" }
                }
            }

            Shape {
                width: 24; height: 24
                scale: mb.glyphSize / 24
                transformOrigin: Item.TopLeft
                preferredRendererType: Shape.CurveRenderer
                opacity: mb.kind === "next" ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 120 } }
                ShapePath {
                    fillColor: "white"; strokeColor: "white"; strokeWidth: 1.5; joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M21.4 12 L13 6.6 L13 17.4 Z" }
                }
                ShapePath {
                    fillColor: "white"; strokeColor: "white"; strokeWidth: 1.5; joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M10.8 12 L2.4 6.6 L2.4 17.4 Z" }
                }
            }

            Shape {
                width: 24; height: 24
                scale: mb.glyphSize / 24
                transformOrigin: Item.TopLeft
                preferredRendererType: Shape.CurveRenderer
                opacity: mb.kind === "pause" ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 120 } }
                ShapePath {
                    fillColor: "white"; strokeColor: "white"; strokeWidth: 2.6; joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M7.4 5.4 L9.6 5.4 L9.6 18.6 L7.4 18.6 Z" }
                }
                ShapePath {
                    fillColor: "white"; strokeColor: "white"; strokeWidth: 2.6; joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M14.4 5.4 L16.6 5.4 L16.6 18.6 L14.4 18.6 Z" }
                }
            }

            Shape {
                width: 24; height: 24
                scale: mb.glyphSize / 24
                transformOrigin: Item.TopLeft
                preferredRendererType: Shape.CurveRenderer
                opacity: mb.kind === "play" ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 120 } }
                ShapePath {
                    fillColor: "white"; strokeColor: "white"; strokeWidth: 2.4; joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M9 6.3 L9 17.7 L18.2 12 Z" }
                }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: mb.clicked()
        }
    }

    component UiSlider: Item {
        id: sl
        property real value: 0
        property real thickness: 5
        property real heldThickness: 12
        property color trackColor: "#33ffffff"
        property color heldTrackColor: "#4dffffff"
        property color fillColor: "#b8ffffff"
        property color heldFillColor: "white"
        property int smoothMs: 500
        property bool continuous: false
        property bool dragging: false
        property bool settling: false
        property real dragValue: 0
        readonly property bool engaged: dragging || settling
        readonly property real shown: Math.max(0, Math.min(1, engaged ? dragValue : value))
        signal moved(real v)
        signal committed(real v)

        height: thickness
        scale: dragging ? 1.035 : 1.0
        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        Timer { id: settle; interval: 700; onTriggered: sl.settling = false }

        ClippingRectangle {
            id: track
            width: parent.width
            height: sl.dragging ? sl.heldThickness : sl.thickness
            radius: height / 2
            anchors.verticalCenter: parent.verticalCenter
            color: sl.dragging ? sl.heldTrackColor : sl.trackColor
            Behavior on height { SpringAnimation { spring: 6; damping: 0.4; epsilon: 0.05 } }
            Behavior on color { ColorAnimation { duration: 140 } }

            Rectangle {
                height: parent.height
                width: track.width * sl.shown
                color: sl.dragging ? sl.heldFillColor : sl.fillColor
                Behavior on color { ColorAnimation { duration: 140 } }
                Behavior on width {
                    enabled: !sl.engaged
                    NumberAnimation { duration: sl.smoothMs }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            anchors.topMargin: -12
            anchors.bottomMargin: -12
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            function frac(mx) { return Math.max(0, Math.min(1, mx / sl.width)) }
            onPressed: mouse => {
                settle.stop()
                sl.settling = false
                sl.dragValue = frac(mouse.x)
                sl.dragging = true
                if (sl.continuous) sl.moved(sl.dragValue)
            }
            onPositionChanged: mouse => {
                if (!pressed) return
                sl.dragValue = frac(mouse.x)
                if (sl.continuous) sl.moved(sl.dragValue)
            }
            onReleased: {
                if (!sl.dragging) return
                sl.dragging = false
                sl.settling = true
                settle.restart()
                sl.committed(sl.dragValue)
            }
            onCanceled: {
                sl.dragging = false
                sl.settling = false
            }
        }
    }

    component UiPower: Item {
        id: pb
        property string icon: "power"
        property string label: ""
        property bool confirm: true
        property color accent: "#ff453a"
        property bool armed: false
        signal triggered()

        width: 64
        height: 64

        Timer { id: reset; interval: 2500; onTriggered: pb.armed = false }

        UiButton {
            anchors.horizontalCenter: parent.horizontalCenter
            diameter: 44
            iconSize: 20
            icon: pb.icon
            idleColor: "#1affffff"
            filled: pb.armed
            fillColor: pb.accent
            filledIconColor: "white"
            onClicked: {
                if (!pb.confirm) { pb.triggered(); return }
                if (pb.armed) { pb.armed = false; reset.stop(); pb.triggered() }
                else { pb.armed = true; reset.restart() }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 50
            text: pb.armed ? "Confirm" : pb.label
            color: pb.armed ? pb.accent : "#99ffffff"
            font.pixelSize: 11
            Behavior on color { ColorAnimation { duration: 130 } }
        }

    }

    component UiEqualizer: Item {
        id: eq
        property bool running: false
        property color barColor: "white"
        property real maxHeight: 16

        width: 21
        height: maxHeight

        Rectangle {
            id: b0
            x: 0
            width: 3
            height: 4
            radius: 1.5
            color: eq.barColor
            anchors.verticalCenter: parent.verticalCenter

            SequentialAnimation {
                running: eq.running
                loops: Animation.Infinite
                NumberAnimation { target: b0; property: "height"; to: eq.maxHeight; duration: 280; easing.type: Easing.InOutSine }
                NumberAnimation { target: b0; property: "height"; to: 4; duration: 280; easing.type: Easing.InOutSine }
            }
        }

        Rectangle {
            id: b1
            x: 6
            width: 3
            height: 4
            radius: 1.5
            color: eq.barColor
            anchors.verticalCenter: parent.verticalCenter

            SequentialAnimation {
                running: eq.running
                loops: Animation.Infinite
                NumberAnimation { target: b1; property: "height"; to: eq.maxHeight; duration: 350; easing.type: Easing.InOutSine }
                NumberAnimation { target: b1; property: "height"; to: 4; duration: 350; easing.type: Easing.InOutSine }
            }
        }

        Rectangle {
            id: b2
            x: 12
            width: 3
            height: 4
            radius: 1.5
            color: eq.barColor
            anchors.verticalCenter: parent.verticalCenter

            SequentialAnimation {
                running: eq.running
                loops: Animation.Infinite
                NumberAnimation { target: b2; property: "height"; to: eq.maxHeight; duration: 420; easing.type: Easing.InOutSine }
                NumberAnimation { target: b2; property: "height"; to: 4; duration: 420; easing.type: Easing.InOutSine }
            }
        }

        Rectangle {
            id: b3
            x: 18
            width: 3
            height: 4
            radius: 1.5
            color: eq.barColor
            anchors.verticalCenter: parent.verticalCenter

            SequentialAnimation {
                running: eq.running
                loops: Animation.Infinite
                NumberAnimation { target: b3; property: "height"; to: eq.maxHeight; duration: 490; easing.type: Easing.InOutSine }
                NumberAnimation { target: b3; property: "height"; to: 4; duration: 490; easing.type: Easing.InOutSine }
            }
        }
    }

    component UiView: Item {
        id: v
        property bool shown: false
        property real slide: 8
        property real t: 0

        function st(i) {
            var x = Math.max(0, Math.min(1, t * 2.0 - i * 0.25))
            return 1 - Math.pow(1 - x, 3)
        }

        opacity: 0
        scale: 0.95
        visible: opacity > 0.01
        transformOrigin: Item.Top
        transform: Translate { id: tr; y: v.slide }

        states: State {
            name: "on"
            when: v.shown
            PropertyChanges { target: v; opacity: 1; scale: 1; t: 1 }
            PropertyChanges { target: tr; y: 0 }
        }

        transitions: [
            Transition {
                to: "on"
                SequentialAnimation {
                    PauseAnimation { duration: 110 }
                    ParallelAnimation {
                        NumberAnimation { target: v; property: "opacity"; duration: 220 }
                        NumberAnimation { target: v; property: "scale"; duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
                        NumberAnimation { target: tr; property: "y"; duration: 380; easing.type: Easing.OutCubic }
                        NumberAnimation { target: v; property: "t"; duration: 700 }
                    }
                }
            },
            Transition {
                from: "on"
                ParallelAnimation {
                    NumberAnimation { target: v; property: "opacity"; duration: 90 }
                    NumberAnimation { target: v; property: "scale"; duration: 140 }
                    NumberAnimation { target: v; property: "t"; duration: 90 }
                    NumberAnimation { target: tr; property: "y"; duration: 140 }
                }
            }
        ]

    }

    component UiCover: ClippingRectangle {
        id: c
        property url source
        color: "#222"

        Image {
            id: img
            anchors.fill: parent
            source: c.source
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            onStatusChanged: if (status === Image.Ready) fade.restart()
            NumberAnimation { id: fade; target: img; property: "opacity"; from: 0; to: 1; duration: 350 }
        }

    }

    component UiBlob: Item {
        id: bl
        property url source: ""
        property color fillColor: "#c4b5fd"
        property real amp: 1.0
        property real speed: 1.0
        property bool animate: true
        property real t: 0
        property int spinDuration: 1500 + Math.floor(Math.random() * 2600)
        property int spinDirection: Math.random() < 0.5 ? 360 : -360
        readonly property bool ready: blImg.status === Image.Ready
        property var pts: bl.calc(bl.t, bl.width)

        function calc(tt, w) {
            var out = []
            var n = 96
            var c = w / 2
            var R = c / 1.12
            for (var i = 0; i <= n; i++) {
                var th = (i % n) / n * Math.PI * 2
                var k = 1 + bl.amp * (0.055 * Math.cos(9 * th + tt * 0.9)
                                    + 0.030 * Math.cos(5 * th - tt * 0.6)
                                    + 0.020 * Math.cos(3 * th + tt * 0.4))
                out.push(Qt.point(c + Math.cos(th) * R * k, c + Math.sin(th) * R * k))
            }
            return out
        }

        Image {
            id: blImg
            anchors.fill: parent
            source: bl.source
            sourceSize.width: 400
            sourceSize.height: 400
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }
        Rectangle { id: blSolid; anchors.fill: parent; color: bl.fillColor; visible: false }

        Shape {
            id: blMask
            anchors.fill: parent
            visible: false
            layer.enabled: true
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "black"
                strokeColor: "transparent"
                PathPolyline { path: bl.pts }
            }
        }

        FrameAnimation {
            running: bl.animate && bl.visible
            onTriggered: bl.t += frameTime * bl.speed
        }

        RotationAnimation {
            target: blMask
            property: "rotation"
            from: 0
            to: bl.spinDirection
            duration: bl.spinDuration
            direction: bl.spinDirection > 0 ? RotationAnimation.Clockwise : RotationAnimation.Counterclockwise
            loops: Animation.Infinite
            running: bl.animate && bl.visible
            easing.type: Easing.Linear
        }

        MultiEffect {
            anchors.fill: parent
            source: blImg.status === Image.Ready ? blImg : blSolid
            maskEnabled: true
            maskSource: blMask
        }
    }

    component UiWave: Item {
        id: wv
        property real value: 0
        property bool playing: false
        property color accent: "#c4b5fd"
        property color trackColor: "#40ffffff"
        property bool dragging: false
        property bool settling: false
        property real dragValue: 0
        readonly property bool engaged: dragging || settling
        readonly property real shown: Math.max(0, Math.min(1, engaged ? dragValue : value))
        property real disp: shown
        property real amp: playing ? 3.2 : 0
        property real phase: 0
        signal committed(real v)

        height: 26
        scale: dragging ? 1.025 : 1.0
        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on amp { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
        Behavior on disp { enabled: !wv.engaged; NumberAnimation { duration: 500 } }
        Timer { id: wvSettle; interval: 700; onTriggered: wv.settling = false }

        FrameAnimation {
            running: wv.visible && wv.opacity > 0.01 && (wv.playing || wv.amp > 0.05)
            onTriggered: { wv.phase += frameTime * 5; wvCanvas.requestPaint() }
        }
        onDispChanged: wvCanvas.requestPaint()
        onAccentChanged: wvCanvas.requestPaint()

        Canvas {
            id: wvCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var mid = height / 2
                var x1 = Math.max(0, Math.min(width, width * wv.disp))
                ctx.lineCap = "round"
                ctx.lineWidth = wv.dragging ? 5.5 : 3.5
                ctx.strokeStyle = wv.trackColor
                ctx.beginPath()
                ctx.moveTo(Math.min(width, x1 + 8), mid)
                ctx.lineTo(width, mid)
                ctx.stroke()
                ctx.strokeStyle = wv.accent
                ctx.beginPath()
                for (var x = 0; x <= x1; x += 2) {
                    var y = mid + Math.sin(x * 0.24 - wv.phase) * wv.amp
                    if (x === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                }
                ctx.stroke()
                ctx.fillStyle = wv.accent
                var hh = wv.dragging ? 25 : 17
                ctx.fillRect(x1 - 1.75, mid - hh / 2, 3.5, hh)
            }
        }

        MouseArea {
            anchors.fill: parent
            anchors.topMargin: -8
            anchors.bottomMargin: -8
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            function frac(mx) { return Math.max(0, Math.min(1, mx / wv.width)) }
            onPressed: mouse => {
                wvSettle.stop()
                wv.settling = false
                wv.dragValue = frac(mouse.x)
                wv.dragging = true
            }
            onPositionChanged: mouse => { if (pressed) wv.dragValue = frac(mouse.x) }
            onReleased: {
                if (!wv.dragging) return
                wv.dragging = false
                wv.settling = true
                wvSettle.restart()
                wv.committed(wv.dragValue)
            }
            onCanceled: { wv.dragging = false; wv.settling = false }
        }
    }

    component UiTonal: Item {
        id: tn
        property string icon: "play"
        property real bw: 40
        property real bh: 40
        property real iconSize: 22
        property bool active: false
        property bool prominent: false
        property color accent: "#c4b5fd"
        signal clicked()

        width: bw
        height: bh
        scale: tma.pressed ? 0.93 : (tma.containsMouse ? 1.05 : 1.0)
        Behavior on scale { SpringAnimation { spring: 6; damping: 0.4; epsilon: 0.005 } }

        Rectangle {
            anchors.fill: parent
            radius: tma.pressed ? tn.bh * 0.28 : (tn.prominent ? tn.bh / 2 : tn.bh * 0.38)
            color: tn.prominent ? tn.accent
                 : tn.active ? Qt.rgba(tn.accent.r, tn.accent.g, tn.accent.b, 0.30)
                 : tma.containsMouse ? "#3dffffff" : "#26ffffff"
            Behavior on radius { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 140 } }
        }
        UiIcon {
            anchors.centerIn: parent
            name: tn.icon
            size: tn.iconSize
            color: tn.prominent ? "#1c1b22" : (tn.active ? tn.accent : "white")
        }
        MouseArea {
            id: tma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tn.clicked()
        }
    }

    property int barHeight: 38
    property int topGap: 0
    readonly property string home: Quickshell.env("HOME")
    readonly property var enLocale: Qt.locale("en_US")
    readonly property string wallStateFile: home + "/.config/quickshell/shared/wallpaper.txt"

    readonly property var wallDirs: [home + "/Pictures/Wallpapers"]

    property int level: 0
    property string popup: ""
    property bool ready: false

    property bool hidden: false
    property bool fullscreen: false
    property bool forceShown: false
    readonly property bool showing: fullscreen ? forceShown : !hidden
    onFullscreenChanged: forceShown = false
    onShowingChanged: if (!showing) { level = 0; popup = "" }

    property string notifApp: ""
    property string notifTitle: ""
    property string notifBody: ""
    property string notifEntry: ""
    property string notifIcon: ""
    property int notifId: -1

    ListModel { id: notifs }
    property var notifObjs: ({})
    property int unread: 0
    property bool dnd: false
    readonly property string dndFile: home + "/.config/quickshell/shared/dnd"
    function setDnd(v) {
        dnd = v
        Quickshell.execDetached(["bash", "-c", "printf '%s' \"$1\" > \"$2\"", "_", v ? "1" : "0", dndFile])
    }
    function notifIconOf(n) {
        var img = n.image || ""
        if (img !== "") return img
        var ic = n.appIcon || ""
        if (ic.startsWith("/")) return "file://" + ic
        if (ic.startsWith("file://") || ic.startsWith("image://")) return ic
        var name = ic !== "" ? ic : (n.desktopEntry || n.appName || "").toLowerCase()
        return name !== "" ? Quickshell.iconPath(name, true) : ""
    }
    function dropNotif(i) {
        if (i < 0 || i >= notifs.count) return
        var id = notifs.get(i).nid
        var o = notifObjs[id]
        if (o) { try { o.dismiss() } catch (e) {} }
        delete notifObjs[id]
        notifs.remove(i)
    }
    function clearNotifs() {
        for (var i = notifs.count - 1; i >= 0; i--) dropNotif(i)
        unread = 0
    }

    function runDefault(id) {
        var acts = notifObjs[id] ? notifObjs[id].actions : []
        for (var i = 0; i < acts.length; i++) if (acts[i].identifier === "default") { acts[i].invoke(); return }
    }
    function openNotif(i) {
        var it = notifs.get(i)
        Quickshell.execDetached(["bash", root.dir + "/notif-goto.sh", it.app, it.entry])
        runDefault(it.nid)
        dropNotif(i)
        level = 0
    }
    function ago(ms) {
        var d = Math.max(0, Math.floor((clock.date.getTime() - ms) / 60000))
        if (d < 1) return "just now"
        if (d < 60) return d + " min ago"
        var h = Math.floor(d / 60)
        if (h < 24) return h + " h ago"
        return root.enLocale.toString(new Date(ms), "d MMM")
    }

    property int calYear: new Date().getFullYear()
    property int calMonth: new Date().getMonth()
    function calShift(k) {
        var m = calMonth + k, y = calYear
        while (m < 0) { m += 12; y-- }
        while (m > 11) { m -= 12; y++ }
        calMonth = m; calYear = y
    }
    function calCells() {
        var first = new Date(calYear, calMonth, 1)
        var off = (first.getDay() + 6) % 7
        var out = []
        for (var i = 0; i < 42; i++) {
            var d = new Date(calYear, calMonth, 1 - off + i)
            out.push({ day: d.getDate(), inMonth: d.getMonth() === calMonth,
                       today: d.toDateString() === clock.date.toDateString(),
                       weekend: i % 7 >= 5 })
        }
        return out
    }

    property var mic: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.audio : null
    readonly property bool micMuted: mic ? mic.muted : false

    property bool leaving: false
    property var leaveCmd: []

    property var wallList: []
    property string wallFilter: "all"
    property var shownWalls: wallFilter === "all" ? wallList
        : wallList.filter(w => wallFilter === "anim" ? w.anim : !w.anim)
    property string currentWall: ""

    property var pinnedPlayer: null
    property var player: {
        var ps = Mpris.players.values
        if (pinnedPlayer) {
            for (var k = 0; k < ps.length; k++)
                if (ps[k] === pinnedPlayer) return pinnedPlayer
        }
        for (var i = 0; i < ps.length; i++)
            if (ps[i].isPlaying) return ps[i]
        return ps.length > 0 ? ps[0] : null
    }
    property bool hasMedia: player !== null && (player.trackTitle || "") !== ""
    property bool playing: player !== null && player.isPlaying
    property var audio: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null

    property string mode: (popup !== "" && level < 2) ? popup
                        : level === 5 ? "shelf"
                        : level === 4 ? "center"
                        : level === 3 ? "settings"
                        : level === 2 ? ((hasMedia && tab === "media") ? "mediapanel" : "panel")
                        : (level === 1 && hasMedia) ? "media"
                        : (playing && hasMedia) ? "compact"
                        : "idle"

    onHasMediaChanged: if (!hasMedia && level === 1) level = 0
    property string tab: "media"
    property int prevLevel: 0
    property bool playerMenuOpen: false
    onLevelChanged: {
        if (level === 4) { unread = 0; var t = new Date(); calYear = t.getFullYear(); calMonth = t.getMonth() }
        if (level === 2 && prevLevel !== 3) tab = hasMedia ? "media" : "panel"
        if (level === 2) refreshWalls()
        if (level !== 2) playerMenuOpen = false
        prevLevel = level
        Shelf.open = level === 5
    }

    Connections {
        target: Shelf
        function onOpenChanged() { if (Shelf.open) { root.popup = ""; root.level = 5 } else if (root.level === 5) root.level = 0 }
    }

    property color accent: "#c4b5fd"
    Behavior on accent { ColorAnimation { duration: 600 } }
    function setAccentRgb(r, g, b) {
        r /= 255; g /= 255; b /= 255
        var mx = Math.max(r, g, b), mn = Math.min(r, g, b)
        var h = 0, d = mx - mn
        if (d > 0) {
            if (mx === r) h = ((g - b) / d) % 6
            else if (mx === g) h = (b - r) / d + 2
            else h = (r - g) / d + 4
            h /= 6
            if (h < 0) h += 1
        }
        var l = (mx + mn) / 2
        var sat = d === 0 ? 0 : d / (1 - Math.abs(2 * l - 1))
        accent = Qt.hsla(h, Math.min(0.85, sat), Math.max(0.56, Math.min(0.76, l)), 1)
    }

    property var ringBars: []
    property bool cavaOk: false
    readonly property bool wantCava: mode === "mediapanel" && playing
    onWantCavaChanged: {
        if (wantCava) { cavaOk = false; cavaProc.running = true }
        else { cavaProc.running = false; cavaOk = false; ringBars = [] }
    }
    Process {
        id: cavaProc
        command: ["cava", "-p", root.dir + "/cava-ring.conf"]
        stdout: SplitParser {
            onRead: data => {
                var p = data.split(";")
                var out = []
                for (var i = 0; i < p.length; i++) {
                    if (p[i] === "") continue
                    out.push(Math.min(1, (parseInt(p[i]) || 0) / 100))
                }
                if (out.length > 0) { root.cavaOk = true; root.ringBars = out }
            }
        }
    }

    property string trackKey: player ? ((player.trackArtist || "") + "|" + (player.trackTitle || "")) : ""
    property var lyricsLines: []
    property bool lyricsSynced: false
    property string lyricsState: "idle"
    property string lyricsKey: ""
    property string lyricsAsked: ""
    property bool lyricsRerun: false
    property bool lyricsManualScroll: false
    property int lyricHoldIndex: 0
    readonly property int lyricIndex: lyricIdx(player ? player.position : 0)

    Timer {
        id: lyricsResume
        interval: 5000
        onTriggered: root.lyricsManualScroll = false
    }

    onTrackKeyChanged: {
        lyricsLines = []
        lyricsState = "idle"
        lyricsKey = ""
        lyricsManualScroll = false
        lyricsResume.stop()
        if (mode === "mediapanel") ensureLyrics()
    }
    onModeChanged: if (mode === "mediapanel") ensureLyrics()

    function ensureLyrics() {
        if (!hasMedia || lyricsKey === trackKey) return
        fetchLyrics()
    }
    function fetchLyrics() {
        lyricsKey = trackKey
        lyricsState = "loading"
        lyricsLines = []
        if (lyricsProc.running) { lyricsRerun = true; return }
        startLyrics()
    }
    function startLyrics() {
        lyricsRerun = false
        if (!player) return
        lyricsAsked = trackKey
        lyricsProc.command = ["bash", root.dir + "/lyrics.sh",
            player.trackArtist || "", player.trackTitle || "", player.trackAlbum || "",
            String(Math.round(player.length || 0))]
        lyricsProc.running = true
    }
    function parseLrc(lrc) {
        var out = []
        var lines = lrc.split("\n")
        for (var i = 0; i < lines.length; i++) {
            var re = /\[(\d+):(\d+(?:\.\d+)?)\]/g
            var m, times = [], last = 0
            while ((m = re.exec(lines[i])) !== null) {
                times.push(parseInt(m[1]) * 60 + parseFloat(m[2]))
                last = re.lastIndex
            }
            var txt = lines[i].slice(last).trim()
            for (var k = 0; k < times.length; k++) out.push({ t: times[k], text: txt })
        }
        out.sort((a, b) => a.t - b.t)
        return out
    }
    function applyLyrics(txt) {
        if (lyricsAsked !== trackKey) return
        txt = (txt || "").trim()
        if (txt === "") { lyricsState = "none"; return }
        var data
        try { data = JSON.parse(txt) } catch (e) { lyricsState = "none"; return }
        var item = null
        if (Array.isArray(data)) {
            var dur = player ? (player.length || 0) : 0
            var bestScore = 1e9
            for (var i = 0; i < data.length; i++) {
                var d = data[i]
                if (!(d.syncedLyrics || d.plainLyrics)) continue
                var score = (d.syncedLyrics ? 0 : 1000) + Math.abs((d.duration || 0) - dur)
                if (score < bestScore) { bestScore = score; item = d }
            }
        } else item = data
        if (!item) { lyricsState = "none"; return }
        if (item.instrumental) { lyricsState = "instrumental"; return }
        if (item.syncedLyrics) {
            lyricsLines = parseLrc(item.syncedLyrics)
            lyricsSynced = true
            lyricsState = lyricsLines.length > 0 ? "ok" : "none"
        } else if (item.plainLyrics) {
            lyricsLines = item.plainLyrics.split("\n").map(l => ({ t: -1, text: l.trim() }))
            lyricsSynced = false
            lyricsState = "ok"
        } else lyricsState = "none"
    }
    function lyricIdx(pos) {
        var l = lyricsLines
        if (!lyricsSynced || l.length === 0) return -1
        var p = pos + 0.25
        var lo = 0, hi = l.length - 1, r = -1
        while (lo <= hi) {
            var mid = (lo + hi) >> 1
            if (l[mid].t <= p) { r = mid; lo = mid + 1 } else hi = mid - 1
        }
        return r
    }
    function lyricMix(a, b, amount) {
        var t = Math.max(0, Math.min(1, amount))
        t = t * t * (3 - 2 * t)
        return Qt.rgba(a.r + (b.r - a.r) * t,
                       a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t, 1).toString()
    }
    function lyricHtml(lineIndex, lineText) {
        if (!lyricsSynced || lineIndex !== lyricIndex || !player || !lineText)
            return lineText
        var tokens = lineText.match(/\S+|\s+/g) || []
        var wordCount = 0
        for (var i = 0; i < tokens.length; i++) if (!/^\s+$/.test(tokens[i])) wordCount++
        var start = lyricsLines[lineIndex].t
        var next = lineIndex + 1 < lyricsLines.length ? lyricsLines[lineIndex + 1].t : (player.length || start + 3)
        var span = Math.max(0.35, next - start)
        var progress = Math.max(0, Math.min(0.999, ((player.position || 0) - start) / span))
        var phase = progress * wordCount
        var count = 0
        var html = ""
        for (var j = 0; j < tokens.length; j++) {
            var token = tokens[j]
            if (/^\s+$/.test(token)) {
                html += " "
                continue
            }
            var offset = phase - count
            var col = offset < -0.55 ? "#aeb0bf"
                    : offset < 0 ? lyricMix(Qt.rgba(0.68, 0.69, 0.75, 1), root.accent, (offset + 0.55) / 0.55)
                    : offset < 0.8 ? lyricMix(root.accent, Qt.rgba(1, 1, 1, 1), offset / 0.8)
                    : "#ffffff"
            var safeWord = token.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
            html += "<span style=\"color:" + col + ";\">" + safeWord + "</span>"
            count++
        }
        return html
    }
    Process {
        id: lyricsProc
        stdout: StdioCollector { onStreamFinished: root.applyLyrics(text) }
        onExited: if (root.lyricsRerun) root.startLyrics()
    }

    function flash(kind, ms) {
        popup = kind
        popupTimer.interval = ms
        popupTimer.restart()
    }
    function fmt(sec) {
        var s = Math.max(0, Math.floor(sec || 0))
        var m = Math.floor(s / 60)
        return m + ":" + ("0" + (s % 60)).slice(-2)
    }
    function cap(s) { return s.charAt(0).toUpperCase() + s.slice(1) }
    function refreshWalls() { if (!lister.running) lister.running = true }
    function setWallpaper(p) {
        currentWall = p
        Quickshell.execDetached(["bash", "-c", "printf '%s' \"$1\" > \"$2\"", "_", p, wallStateFile])
    }
    function run(cmd) { level = 0; Quickshell.execDetached(cmd) }

    function toggleVisible() {
        if (fullscreen) forceShown = !forceShown
        else hidden = !hidden
    }

    function powerOff(cmd) {
        level = 0
        popup = ""
        leaveCmd = cmd
        leaving = true
        leaveTimer.restart()
        leaveReset.restart()
    }

    function gotoNotif() {
        Quickshell.execDetached(["bash", root.dir + "/notif-goto.sh", notifApp, notifEntry])
        runDefault(notifId)
    }

    Timer { id: popupTimer; onTriggered: root.popup = "" }
    Timer { interval: 1500; running: true; onTriggered: root.ready = true }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
    Connections {
        target: root.mic
        function onMutedChanged() { if (root.ready) root.flash("mic", 1600) }
    }
    FileView {
        path: root.dndFile
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.dnd = text().trim() === "1"
    }
    Connections {
        target: root.audio
        function onVolumeChanged() { if (root.ready) root.flash("volume", 1800) }
        function onMutedChanged()  { if (root.ready) root.flash("volume", 1800) }
    }

    NotificationServer {
        bodySupported: true
        imageSupported: true
        actionsSupported: true
        onNotification: n => {
            n.tracked = true
            var icon = root.notifIconOf(n)
            root.notifObjs[n.id] = n

            for (var i = 0; i < notifs.count; i++)
                if (notifs.get(i).nid === n.id) { notifs.remove(i); break }
            notifs.insert(0, { nid: n.id, app: n.appName || "", entry: n.desktopEntry || "",
                               title: n.summary || "", body: n.body || "", icon: icon,
                               time: Date.now() })
            while (notifs.count > 60) root.dropNotif(notifs.count - 1)
            n.closed.connect(reason => {
                if (reason === NotificationCloseReason.CloseRequested)
                    for (var k = 0; k < notifs.count; k++)
                        if (notifs.get(k).nid === n.id) { notifs.remove(k); break }
                delete root.notifObjs[n.id]
            })
            if (root.level !== 4) root.unread++
            if (root.dnd && n.urgency !== NotificationUrgency.Critical) return
            root.notifId = n.id
            root.notifApp = n.appName
            root.notifEntry = n.desktopEntry
            root.notifTitle = n.summary
            root.notifBody = n.body
            root.notifIcon = icon
            root.flash("notif", n.urgency === NotificationUrgency.Critical ? 8000 : 4500)
        }
    }

    FileView {
        path: root.wallStateFile
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.currentWall = text().trim()
    }

    Process {
        id: wallpaperColorProc
        command: []
        stdout: StdioCollector {
            onStreamFinished: {
                var rgb = text.trim().split(/\s+/).map(Number)
                if (rgb.length >= 3 && rgb.slice(0, 3).every(v => Number.isFinite(v)))
                    root.setAccentRgb(rgb[0], rgb[1], rgb[2])
            }
        }
    }
    function sampleWallpaperColor() {
        if (currentWall === "") return
        wallpaperColorProc.running = false
        wallpaperColorProc.command = ["bash", root.dir + "/sample-wall-color.sh", currentWall]
        wallpaperColorProc.running = true
    }
    onCurrentWallChanged: { sampleWallpaperColor(); riceColors.restart() }

    Timer {
        id: riceColors
        interval: 600
        onTriggered: Quickshell.execDetached(["bash", root.home + "/.config/hypr/scripts/rice.sh", "colors"])
    }

    Process {
        id: lister
        command: ["bash", root.dir + "/scan.sh"].concat(root.wallDirs)
        stdout: StdioCollector {
            onStreamFinished: {
                var out = []
                var lines = text.split("\n")
                for (var i = 0; i < lines.length; i++) {
                    if (lines[i] === "") continue
                    var p = lines[i].split("\t")
                    if (/\/(Screenshots|quickshell-presets)\//.test(p[0])) continue
                    out.push({
                        path: p[0],
                        thumb: p[1] || "",
                        anim: /\.(mp4|webm|mkv|mov|avi|gif)$/i.test(p[0])
                    })
                }
                out.sort((a, b) => (b.anim ? 1 : 0) - (a.anim ? 1 : 0))
                root.wallList = out
            }
        }
    }

    IpcHandler {
        target: "island"
        function toggle(): void { root.level = root.level === 2 ? 0 : 2 }
        function media(): void { root.tab = "media"; root.level = root.hasMedia ? 2 : 0 }
        function close(): void { root.level = 0 }
        function settings(): void { root.level = 3 }
        function center(): void { root.level = root.level === 4 ? 0 : 4 }
        function dnd(): void { root.setDnd(!root.dnd) }
        function appearance(): void { netView.setTab(2); root.level = 3 }
        function clipboard(): void { netView.setTab(3); root.level = 3 }
        function multimedia(): void { root.tab = "media"; root.level = 2 }
        function toggleVisible(): void { root.toggleVisible() }
    }

    IpcHandler {
        target: "walls"
        function toggle(): void { if (root.level === 2 && root.tab === "panel") root.level = 0; else { root.level = 2; root.tab = "panel" } }
        function open(): void { root.level = 2; root.tab = "panel" }
        function close(): void { root.level = 0 }
        function random(): void {
            root.refreshWalls()
            var pool = root.wallList.filter(w => w.path !== root.currentWall)
            if (pool.length > 0) root.setWallpaper(pool[Math.floor(Math.random() * pool.length)].path)
        }
    }

    property bool fsAgain: false
    Process {
        id: fsProc
        command: ["hyprctl", "activeworkspace", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.fullscreen = JSON.parse(text).hasfullscreen === true } catch (e) {}
            }
        }
        onExited: if (root.fsAgain) { root.fsAgain = false; fsProc.running = true }
    }
    Timer {
        id: fsDebounce
        interval: 80
        onTriggered: { if (fsProc.running) root.fsAgain = true; else fsProc.running = true }
    }
    Timer { running: true; interval: 600; onTriggered: fsProc.running = true }

    property bool deskClockVisible: false
    property bool dcAgain: false
    Process {
        id: dcProc
        command: ["bash", root.dir + "/desk-clock-visible.sh"]
        stdout: StdioCollector { onStreamFinished: root.deskClockVisible = text.trim() === "1" }
        onExited: if (root.dcAgain) { root.dcAgain = false; dcProc.running = true }
    }
    function checkDeskClock() { if (dcProc.running) dcAgain = true; else dcProc.running = true }
    Timer { id: dcDebounce; interval: 120; onTriggered: root.checkDeskClock() }

    Timer { running: true; repeat: true; interval: 3000; onTriggered: root.checkDeskClock() }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            var n = event.name
            if (n === "fullscreen" || n === "workspacev2" || n === "activewindowv2"
                || n === "closewindow" || n === "focusedmonv2" || n === "movewindowv2")
                fsDebounce.restart()
            if (n === "workspacev2" || n === "openwindow" || n === "closewindow" || n === "movewindowv2"
                || n === "fullscreen" || n === "changefloatingmode" || n === "focusedmonv2" || n === "activewindowv2")
                dcDebounce.restart()
        }
    }

    Timer {
        id: leaveTimer
        interval: 1000
        onTriggered: Quickshell.execDetached(root.leaveCmd)
    }

    Timer {
        id: leaveReset
        interval: 7000
        onTriggered: root.leaving = false
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData
            visible: root.leaving || veil.opacity > 0.01
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "island-leave"

            Rectangle {
                id: veil
                anchors.fill: parent
                color: "black"
                opacity: root.leaving ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: root.leaving ? 800 : 300; easing.type: Easing.InOutCubic } }
                MouseArea { anchors.fill: parent; enabled: root.leaving }
            }
        }
    }

    PanelWindow {
        anchors { top: true; left: true; right: true }
        implicitHeight: root.barHeight
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: root.hidden ? 0 : root.barHeight
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        mask: Region {}

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: "white"
            opacity: root.showing && !root.deskClockVisible ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            font.pixelSize: 14
            font.weight: Font.DemiBold
            style: Text.Raised
            styleColor: "#99000000"
        }
    }

    PanelWindow {
        visible: root.level > 0 && root.level !== 5
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: root.level = 0
        }
    }

    PanelWindow {
        id: win
        anchors { top: true }
        margins.top: root.topGap
        implicitWidth: 900
        implicitHeight: 510
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: netView.typing ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        mask: Region { item: island; Region { item: strip } }
        Item {
            id: strip
            anchors.horizontalCenter: parent.horizontalCenter
            width: root.showing ? 640 : 0; height: root.showing ? root.barHeight : 0
            ShelfDrop { anchors.fill: parent }
        }

        Region { id: islandBlur; item: island; radius: island.radius }
        BackgroundEffect.blurRegion: island.y + island.height > 2 ? islandBlur : null

        Rectangle {
            id: island
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.showing ? 0 : -(height + 16)
            Behavior on y {
                NumberAnimation {
                    duration: root.showing ? 520 : 340
                    easing.type: root.showing ? Easing.OutCubic : Easing.InCubic
                }
            }
            color: small ? "black" : Qt.rgba(root.accent.r * 0.20, root.accent.g * 0.20, root.accent.b * 0.24, 0.23)
            border.width: small ? 0 : 1
            border.color: small ? "transparent" : "#20ffffff"
            Behavior on color { ColorAnimation { duration: 420; easing.type: Easing.OutCubic } }
            clip: true
            radius: Math.min(height / 2, 34)
            transformOrigin: Item.Top

            readonly property bool small: root.mode === "idle" || root.mode === "compact"
            readonly property bool bump: islandMouse.containsMouse && small

            width: (root.mode === "settings" ? 600
                  : root.mode === "shelf"   ? 560
                  : root.mode === "center"  ? 720
                  : root.mode === "mic"     ? 200
                  : root.mode === "mediapanel" ? 860
                  : root.mode === "panel"   ? 580
                  : root.mode === "media"   ? 400
                  : root.mode === "compact" ? 210
                  : root.mode === "volume"  ? 250
                  : root.mode === "notif"   ? 380
                  : (root.micMuted || root.unread > 0 || Shelf.count > 0) ? 150 : 120) + (bump ? 16 : 0)
            height: (root.mode === "settings" ? 480
                  : root.mode === "shelf"   ? 192
                  : root.mode === "center"  ? 430
                  : root.mode === "mic"     ? 44
                  : root.mode === "mediapanel" ? 348
                  : root.mode === "panel"   ? (root.hasMedia ? 408 : 364)
                  : root.mode === "media"   ? 162
                  : root.mode === "notif"   ? 76
                  : root.mode === "volume"  ? 44
                  : root.mode === "compact" ? 34  : 30) + (bump ? 3 : 0)

            scale: (islandMouse.pressed && small) ? 0.95 : 1.0
            opacity: root.leaving ? 0.0 : 1.0
            Behavior on opacity { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }

            Behavior on width  { SpringAnimation { spring: 3.8; damping: 0.27; epsilon: 0.25 } }
            Behavior on height { SpringAnimation { spring: 4.6; damping: 0.30; epsilon: 0.25 } }
            Behavior on scale  { SpringAnimation { spring: 7; damping: 0.4; epsilon: 0.002 } }

            Rectangle {
                visible: root.topGap === 0
                anchors { top: parent.top; left: parent.left; right: parent.right }
                height: island.radius
                color: island.color
            }

            MouseArea {
                id: islandMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (root.popup !== "") {
                        if (root.mode === "notif") root.gotoNotif()
                        root.popup = ""
                    }
                    else if (root.mode === "idle") {
                        root.tab = root.hasMedia ? "media" : "panel"
                        root.level = 2
                    }
                    else if (root.mode === "compact") {
                        root.tab = "media"
                        root.level = 2
                    }
                    else if (root.mode === "media") root.level = 0
                }
            }

            UiView {
                id: shelfView
                width: 560; height: 192
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "shelf"
                ShelfView { y: 8; width: 560; height: 178; fg: "white"; dim: "#99ffffff"; sans: "Inter" }
            }

            UiView {
                width: 210; height: 34
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "compact"
                slide: 6

                UiCover {
                    x: 12; y: 6; width: 24; height: 24; radius: 8
                    source: root.player ? root.player.trackArtUrl : ""
                }
                UiEqualizer {
                    x: 210 - 14 - width
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 3
                    running: root.mode === "compact" && root.playing
                    barColor: "#1ed760"
                    maxHeight: 16
                }
            }

            UiView {
                id: mediaView
                width: 400; height: 162
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "media"

                UiCover {
                    x: 20; y: 16; width: 44; height: 44; radius: 11
                    opacity: mediaView.st(0)
                    transform: Translate { y: (1 - mediaView.st(0)) * 14 }
                    source: root.player ? root.player.trackArtUrl : ""
                }
                Item {
                    anchors.fill: parent
                    opacity: mediaView.st(1)
                    transform: Translate { y: (1 - mediaView.st(1)) * 14 }
                    Text {
                        x: 76; y: 17; width: 400 - 76 - 56
                        text: root.player ? root.player.trackTitle : ""
                        color: "white"; font.pixelSize: 14; font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        x: 76; y: 38; width: 400 - 76 - 56
                        text: root.player ? root.player.trackArtist : ""
                        color: "#99ffffff"; font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                    UiEqualizer {
                        x: 400 - 22 - width; y: 20
                        running: root.mode === "media" && root.playing
                        barColor: "#ccffffff"
                        maxHeight: 18
                    }
                }

                Item {
                    anchors.fill: parent
                    opacity: mediaView.st(2)
                    transform: Translate { y: (1 - mediaView.st(2)) * 14 }

                    Text {
                        x: 20; y: 71; width: 36
                        text: root.fmt(root.player ? (progSlider.engaged ? progSlider.shown * root.player.length : root.player.position) : 0)
                        color: "#99ffffff"; font.pixelSize: 11
                    }
                    UiSlider {
                        id: progSlider
                        x: 62; y: 77; width: 400 - 124
                        thickness: 5; heldThickness: 13
                        smoothMs: 500
                        value: (root.player && root.player.length > 0)
                               ? Math.min(1, root.player.position / root.player.length) : 0
                        onCommitted: v => {
                            if (root.player && root.player.canSeek && root.player.length > 0)
                                root.player.position = root.player.length * v
                        }
                    }
                    Text {
                        x: 400 - 20 - 36; width: 36; y: 71
                        horizontalAlignment: Text.AlignRight
                        text: "-" + root.fmt(root.player ? (progSlider.engaged ? (1 - progSlider.shown) * root.player.length : root.player.length - root.player.position) : 0)
                        color: "#99ffffff"; font.pixelSize: 11
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 98; height: 52; spacing: 22
                    opacity: mediaView.st(3)
                    transform: Translate { y: (1 - mediaView.st(3)) * 16 }

                    UiMediaButton {
                        anchors.verticalCenter: parent.verticalCenter
                        diameter: 52; glyphSize: 36; kind: "prev"
                        onClicked: if (root.player) root.player.previous()
                    }
                    UiMediaButton {
                        anchors.verticalCenter: parent.verticalCenter
                        diameter: 52; glyphSize: 42
                        kind: root.playing ? "pause" : "play"
                        onClicked: if (root.player) root.player.togglePlaying()
                    }
                    UiMediaButton {
                        anchors.verticalCenter: parent.verticalCenter
                        diameter: 52; glyphSize: 36; kind: "next"
                        onClicked: if (root.player) root.player.next()
                    }
                }

                UiButton {
                    x: 400 - 20 - 32; y: 108
                    diameter: 32; iconSize: 22; icon: "expand_more"
                    idleColor: "#1affffff"
                    opacity: mediaView.st(4)
                    onClicked: {
                        root.tab = "media"
                        root.level = 2
                    }
                }
            }

            UiView {
                id: panelView
                width: 580; height: 408
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "panel"

                Item {
                    id: panelBody
                    width: 580; height: 364
                    y: root.hasMedia ? 44 : 0
                    Behavior on y { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

                Column {
                    x: 28; y: 20; spacing: 0
                    opacity: panelView.st(0)
                    transform: Translate { y: (1 - panelView.st(0)) * 16 }
                    Text {
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: "white"; font.pixelSize: 56; font.weight: Font.Light
                    }
                    Text {
                        text: root.cap(root.enLocale.toString(clock.date, "dddd d MMMM"))
                        color: dateHover.hovered ? "white" : "#99ffffff"; font.pixelSize: 13
                        Behavior on color { ColorAnimation { duration: 130 } }
                    }
                    HoverHandler { id: dateHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: root.level = 4 }
                }

                Item {
                    x: 580 - 24 - 32 - 8 - 32 - 8 - 32; y: 14; width: 32; height: 32
                    opacity: panelView.st(0)
                    UiButton {
                        diameter: 32; iconSize: 18
                        icon: root.dnd ? "bell_off" : "bell"
                        idleColor: "#1affffff"
                        onClicked: root.level = 4
                    }
                    Rectangle {
                        visible: root.unread > 0
                        x: 20; y: -3; height: 16; width: Math.max(16, badge.implicitWidth + 8); radius: 8
                        color: root.accent
                        Text {
                            id: badge
                            anchors.centerIn: parent
                            text: root.unread > 9 ? "9+" : root.unread
                            color: "#101014"; font.pixelSize: 10; font.weight: Font.Bold
                        }
                    }
                }

                UiButton {
                    x: 580 - 24 - 32; y: 14
                    diameter: 32; iconSize: 22; icon: "expand_less"
                    idleColor: "#1affffff"
                    opacity: panelView.st(0)
                    onClicked: root.level = root.hasMedia ? 1 : 0
                }

                Item {
                    x: 580 - 24 - 32 - 8 - 32; y: 14; width: 32; height: 32
                    opacity: panelView.st(0)
                    scale: gearMa.pressed ? 0.86 : (gearMa.containsMouse ? 1.07 : 1.0)
                    Behavior on scale { SpringAnimation { spring: 6; damping: 0.4; epsilon: 0.005 } }

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: gearMa.pressed ? "#40ffffff" : gearMa.containsMouse ? "#26ffffff" : "#1affffff"
                        Behavior on color { ColorAnimation { duration: 130 } }
                    }
                    NetIcon {
                        anchors.centerIn: parent
                        name: "gear"
                        size: 18
                        rotation: gearMa.containsMouse ? 45 : 0
                        Behavior on rotation { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                    }
                    MouseArea {
                        id: gearMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.level = 3
                    }
                }

                Item {
                    x: 300; y: 22; width: 210; height: 90
                    visible: root.hasMedia
                    opacity: panelView.st(1)
                    transform: Translate { y: (1 - panelView.st(1)) * 16 }

                    UiCover {
                        width: 56; height: 56; radius: 12
                        source: root.player ? root.player.trackArtUrl : ""
                    }
                    Text {
                        x: 68; y: 8; width: 142
                        text: root.player ? root.player.trackTitle : ""
                        color: "white"; font.pixelSize: 13; font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        x: 68; y: 27; width: 142
                        text: root.player ? root.player.trackArtist : ""
                        color: "#99ffffff"; font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                    Row {
                        x: 60; y: 54; spacing: 6
                        UiMediaButton { diameter: 34; glyphSize: 22; kind: "prev"; onClicked: if (root.player) root.player.previous() }
                        UiMediaButton {
                            diameter: 34; glyphSize: 26
                            kind: root.playing ? "pause" : "play"
                            onClicked: if (root.player) root.player.togglePlaying()
                        }
                        UiMediaButton { diameter: 34; glyphSize: 22; kind: "next"; onClicked: if (root.player) root.player.next() }
                    }
                }
                Text {
                    x: 300; y: 52
                    visible: !root.hasMedia
                    opacity: panelView.st(1)
                    text: "Nothing playing"
                    color: "#66ffffff"; font.pixelSize: 13
                }

                Item {
                    anchors.fill: parent
                    opacity: panelView.st(2)
                    transform: Translate { y: (1 - panelView.st(2)) * 16 }

                    UiButton {
                        x: 24; y: 126
                        diameter: 34; iconSize: 20
                        icon: (root.audio && (root.audio.muted || root.audio.volume <= 0)) ? "mute" : "volume"
                        onClicked: if (root.audio) root.audio.muted = !root.audio.muted
                    }
                    UiSlider {
                        id: vSlider
                        x: 68; y: 126 + 17 - 4; width: 580 - 68 - 70 - 44
                        thickness: 8; heldThickness: 17
                        smoothMs: 90
                        continuous: true
                        value: Math.max(0, Math.min(1, root.audio ? root.audio.volume : 0))
                        fillColor: (root.audio && root.audio.muted) ? "#ff453a" : "#b8ffffff"
                        heldFillColor: (root.audio && root.audio.muted) ? "#ff453a" : "white"
                        onMoved: v => { if (root.audio) root.audio.volume = v }
                    }
                    Text {
                        x: 580 - 60 - 44; width: 40; y: 126 + 17 - 8
                        horizontalAlignment: Text.AlignRight
                        text: root.audio ? Math.round(root.audio.volume * 100) + "%" : "--"
                        color: "white"; font.pixelSize: 13; font.weight: Font.Medium
                    }
                    UiButton {
                        x: 580 - 24 - 34; y: 126
                        diameter: 34; iconSize: 18
                        icon: root.micMuted ? "mic_off" : "mic"
                        iconColor: root.micMuted ? "#ff453a" : "white"
                        idleColor: root.micMuted ? "#33ff453a" : "#1affffff"
                        onClicked: if (root.mic) root.mic.muted = !root.mic.muted
                    }
                }

                Item {
                    anchors.fill: parent
                    opacity: panelView.st(3)
                    transform: Translate { y: (1 - panelView.st(3)) * 16 }

                    Text {
                        x: 28; y: 176
                        text: "Wallpaper"
                        color: "#99ffffff"; font.pixelSize: 12; font.weight: Font.Medium
                    }

                    Row {
                        id: chips
                        x: 580 - 24 - width; y: 172; spacing: 6
                        Repeater {
                            model: [
                                { id: "all",  label: "All" },
                                { id: "anim", label: "Animated" },
                                { id: "img",  label: "Images" }
                            ]
                            delegate: Rectangle {
                                id: chip
                                required property var modelData
                                readonly property bool active: root.wallFilter === modelData.id
                                width: chipText.implicitWidth + 20; height: 22; radius: 11
                                color: active ? "white" : (chipMa.containsMouse ? "#33ffffff" : "#1affffff")
                                Behavior on color { ColorAnimation { duration: 130 } }
                                Text {
                                    id: chipText
                                    anchors.centerIn: parent
                                    text: chip.modelData.label
                                    color: chip.active ? "black" : "#ccffffff"
                                    font.pixelSize: 11; font.weight: Font.Medium
                                }
                                MouseArea {
                                    id: chipMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.wallFilter = chip.modelData.id
                                }
                            }
                        }
                    }

                    ListView {
                        id: wallView
                        x: 24; y: 200; width: 532; height: 72
                        orientation: ListView.Horizontal
                        spacing: 10
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: root.shownWalls

                        WheelHandler {
                            onWheel: event => {
                                wallView.contentX = Math.max(0, Math.min(
                                    Math.max(0, wallView.contentWidth - wallView.width),
                                    wallView.contentX - event.angleDelta.y - event.angleDelta.x))
                            }
                        }

                        delegate: UiCover {
                            id: tile
                            required property var modelData
                            readonly property bool current: modelData.path === root.currentWall
                            readonly property string thumbSrc: modelData.thumb !== "" ? modelData.thumb
                                : (modelData.anim && !/\.gif$/i.test(modelData.path) ? "" : modelData.path)
                            width: 124; height: 72; radius: 12
                            source: ""
                            border.width: current ? 2 : 0
                            border.color: "white"
                            scale: tileMa.containsMouse ? 1.05 : 1.0
                            Behavior on scale { SpringAnimation { spring: 7; damping: 0.45; epsilon: 0.002 } }

                            Image {
                                anchors.fill: parent
                                visible: tile.thumbSrc !== ""
                                source: tile.thumbSrc !== "" ? "file://" + tile.thumbSrc : ""
                                sourceSize.width: 248; sourceSize.height: 144
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                            Column {
                                anchors.centerIn: parent
                                visible: tile.thumbSrc === ""
                                spacing: 4
                                UiIcon { anchors.horizontalCenter: parent.horizontalCenter; name: "movie"; size: 22; color: "#ccffffff" }
                                Text {
                                    width: 108
                                    horizontalAlignment: Text.AlignHCenter
                                    text: tile.modelData.path.split("/").pop()
                                    color: "#99ffffff"; font.pixelSize: 10
                                    elide: Text.ElideMiddle
                                }
                            }

                            Rectangle {
                                visible: tile.modelData.anim
                                x: 6; y: parent.height - height - 6
                                width: 20; height: 20; radius: 10
                                color: "#99000000"
                                UiIcon { anchors.centerIn: parent; name: "play"; size: 12; color: "white" }
                            }
                            MouseArea {
                                id: tileMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.setWallpaper(tile.modelData.path)
                            }
                        }
                    }
                    Text {
                        x: 28; y: 228
                        visible: root.shownWalls.length === 0
                        text: "No wallpapers found (see wallDirs at the top of shell.qml)"
                        color: "#66ffffff"; font.pixelSize: 12
                    }
                }

                Row {
                    x: (580 - width) / 2; y: 286; spacing: 14
                    opacity: panelView.st(4)
                    transform: Translate { y: (1 - panelView.st(4)) * 18 }

                    UiPower {
                        icon: "lock"; label: "Lock"; confirm: false
                        onTriggered: root.run(["bash", Quickshell.env("HOME") + "/.config/quickshell/lock/activate.sh"])
                    }
                    UiPower {
                        icon: "moon"; label: "Sleep"; confirm: false
                        onTriggered: root.run(["systemctl", "suspend"])
                    }
                    UiPower {
                        icon: "logout"; label: "Quit"
                        onTriggered: root.powerOff(["bash", "-c",
                            "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"])
                    }
                    UiPower {
                        icon: "restart"; label: "Restart"
                        onTriggered: root.powerOff(["systemctl", "reboot"])
                    }
                    UiPower {
                        icon: "power"; label: "Shut down"
                        onTriggered: root.powerOff(["systemctl", "poweroff"])
                    }
                }
                }
            }

            UiView {
                id: mpView
                width: 860; height: 348
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "mediapanel"

                Item {
                    x: 20; y: 56; width: 260; height: 260
                    opacity: mpView.st(0)
                    transform: Translate { y: (1 - mpView.st(0)) * 16 }

                    UiRing {
                        anchors.fill: parent
                        bars: root.ringBars
                        hasData: root.cavaOk
                        live: root.playing && root.mode === "mediapanel"
                        accent: root.accent
                        inner: 96
                        maxLen: 22
                    }
                    UiBlob {
                        width: 180; height: 180
                        anchors.centerIn: parent
                        source: root.player ? root.player.trackArtUrl : ""
                        fillColor: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.35)
                        animate: root.mode === "mediapanel"
                        amp: root.playing ? 1.0 : 0.45
                        speed: root.playing ? 1.0 : 0.3
                    }
                    UiIcon {
                        anchors.centerIn: parent
                        visible: root.player !== null && ("" + root.player.trackArtUrl) === ""
                        name: "queue_music"; size: 54
                        color: root.accent
                    }
                }

                Item {
                    anchors.fill: parent
                    opacity: mpView.st(1)
                    transform: Translate { y: (1 - mpView.st(1)) * 16 }

                    Text {
                        x: 316; y: 84; width: 270
                        text: root.player ? root.player.trackTitle : ""
                        color: "white"; font.pixelSize: 24; font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Text {
                        x: 316; y: 122; width: 270
                        text: root.player ? (root.player.trackArtist || "Unknown artist") : ""
                        color: "#d9ffffff"; font.pixelSize: 15; font.weight: Font.Medium
                        elide: Text.ElideRight
                    }
                    Text {
                        x: 316; y: 145; width: 270
                        text: root.player ? (root.player.trackAlbum || "Unknown album") : ""
                        color: "#80ffffff"; font.pixelSize: 13
                        elide: Text.ElideRight
                    }
                }

                Item {
                    anchors.fill: parent
                    opacity: mpView.st(2)
                    transform: Translate { y: (1 - mpView.st(2)) * 16 }

                    Text {
                        x: 316; y: 197; width: 36
                        text: root.fmt(root.player ? (mpWave.engaged ? mpWave.shown * root.player.length : root.player.position) : 0)
                        color: "#99ffffff"; font.pixelSize: 12
                    }
                    UiWave {
                        id: mpWave
                        x: 354; y: 192; width: 270 - 36 - 36 - 8
                        playing: root.playing
                        accent: root.accent
                        value: (root.player && root.player.length > 0)
                               ? Math.min(1, root.player.position / root.player.length) : 0
                        onCommitted: v => {
                            if (root.player && root.player.canSeek && root.player.length > 0)
                                root.player.position = root.player.length * v
                        }
                    }
                    Text {
                        x: 316 + 270 - 36; width: 36; y: 197
                        horizontalAlignment: Text.AlignRight
                        text: root.fmt(root.player ? (mpWave.engaged ? (1 - mpWave.shown) * root.player.length : root.player.length - root.player.position) : 0)
                        color: "#99ffffff"; font.pixelSize: 12
                    }
                }

                Row {
                    x: 316 + (270 - width) / 2; y: 238; spacing: 6
                    opacity: mpView.st(3)
                    transform: Translate { y: (1 - mpView.st(3)) * 16 }

                    UiTonal {
                        anchors.verticalCenter: parent.verticalCenter
                        bw: 36; bh: 36; iconSize: 18; icon: "shuffle"
                        accent: root.accent
                        active: root.player ? root.player.shuffle === true : false
                        onClicked: if (root.player && root.player.shuffleSupported) root.player.shuffle = !root.player.shuffle
                    }
                    UiTonal {
                        anchors.verticalCenter: parent.verticalCenter
                        bw: 40; bh: 40; iconSize: 22; icon: "prev"
                        accent: root.accent
                        onClicked: if (root.player) root.player.previous()
                    }
                    UiTonal {
                        anchors.verticalCenter: parent.verticalCenter
                        bw: 92; bh: 46; iconSize: 26; prominent: true
                        icon: root.playing ? "pause" : "play"
                        accent: root.accent
                        onClicked: if (root.player) root.player.togglePlaying()
                    }
                    UiTonal {
                        anchors.verticalCenter: parent.verticalCenter
                        bw: 40; bh: 40; iconSize: 22; icon: "next"
                        accent: root.accent
                        onClicked: if (root.player) root.player.next()
                    }
                    UiTonal {
                        anchors.verticalCenter: parent.verticalCenter
                        bw: 36; bh: 36; iconSize: 18
                        accent: root.accent
                        icon: (root.player && root.player.loopState === MprisLoopState.Track) ? "repeat_one" : "repeat"
                        active: root.player ? root.player.loopState !== MprisLoopState.None : false
                        onClicked: {
                            if (!root.player || !root.player.loopSupported) return
                            var ls = root.player.loopState
                            root.player.loopState = ls === MprisLoopState.None ? MprisLoopState.Playlist
                                : (ls === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None)
                        }
                    }
                }

                Item {
                    anchors.fill: parent
                    opacity: mpView.st(2)
                    transform: Translate { y: (1 - mpView.st(2)) * 16 }

                    UiIcon { x: 614; y: 66; name: "subject"; size: 17; color: "#d9ffffff" }
                    Text {
                        x: 638; y: 64
                        text: "Lyrics"
                        color: "white"; font.pixelSize: 14; font.weight: Font.DemiBold
                    }
                    UiButton {
                        x: 836 - 30; y: 58
                        diameter: 30; iconSize: 18; icon: "more_vert"
                        idleColor: "#26ffffff"
                        onClicked: { root.lyricsKey = ""; root.ensureLyrics() }
                    }

                    Item {
                        id: lyricBox
                        x: 614; y: 100; width: 222; height: 172
                        clip: true

                        ListView {
                            id: lyricView
                            anchors.fill: parent
                            visible: root.lyricsState === "ok"
                            model: root.lyricsLines
                            interactive: true
                            boundsBehavior: Flickable.StopAtBounds
                            spacing: 10
                            currentIndex: root.lyricsManualScroll ? root.lyricHoldIndex : Math.max(0, root.lyricIndex)
                            highlightRangeMode: root.lyricsSynced && !root.lyricsManualScroll
                                ? ListView.StrictlyEnforceRange : ListView.NoHighlightRange
                            preferredHighlightBegin: height * 0.36
                            preferredHighlightEnd: height * 0.36 + 22
                            highlightMoveDuration: 450
                            highlightMoveVelocity: -1
                            onMovementStarted: {
                                root.lyricHoldIndex = currentIndex
                                root.lyricsManualScroll = true
                                lyricsResume.restart()
                            }
                            onMovementEnded: lyricsResume.restart()
                            onContentYChanged: if (moving && root.lyricsManualScroll) lyricsResume.restart()

                            delegate: Text {
                                id: lyLine
                                required property int index
                                required property var modelData
                                readonly property bool cur: root.lyricsSynced ? index === root.lyricIndex : false
                                width: lyricView.width
                                text: modelData.text !== "" ? root.lyricHtml(index, modelData.text) : (root.lyricsSynced ? "♪" : " ")
                                textFormat: root.lyricsSynced && cur ? Text.RichText : Text.PlainText
                                wrapMode: Text.WordWrap
                                color: cur ? "white" : (root.lyricsSynced ? "#66ffffff" : "#b3ffffff")
                                font.pixelSize: 16
                                font.weight: cur ? Font.Bold : Font.Medium
                                transformOrigin: Item.Left
                                scale: (cur || !root.lyricsSynced) ? 1.0 : 0.9
                                Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                                Behavior on color { ColorAnimation { duration: 260 } }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: root.lyricsSynced
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (root.player && root.player.canSeek) root.player.position = lyLine.modelData.t
                                }
                            }
                        }

                        Column {
                            anchors.centerIn: parent
                            spacing: 10
                            visible: root.lyricsState !== "ok"
                            UiIcon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                name: root.lyricsState === "instrumental" ? "queue_music" : "sad"
                                size: 40
                                color: "#59ffffff"
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.lyricsState === "loading" ? "Looking for lyrics…"
                                    : root.lyricsState === "instrumental" ? "Instrumental"
                                    : "No lyrics found"
                                color: "#80ffffff"; font.pixelSize: 13
                            }
                        }
                    }
                }

                Item {
                    x: 614; y: 292; width: 222; height: 34
                    opacity: mpView.st(4)
                    transform: Translate { y: (1 - mpView.st(4)) * 16 }

                    Rectangle {
                        width: 184; height: 34; radius: 17
                        color: selMa.containsMouse ? "#33ffffff" : "#26ffffff"
                        Behavior on color { ColorAnimation { duration: 130 } }
                        UiIcon { x: 12; anchors.verticalCenter: parent.verticalCenter; name: "library_music"; size: 16; color: "#d9ffffff" }
                        Text {
                            x: 36; width: 184 - 36 - 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.player ? (root.player.identity || "Player") : ""
                            color: "white"; font.pixelSize: 12; font.weight: Font.Medium
                            elide: Text.ElideRight
                        }
                    }
                    Rectangle {
                        x: 190; width: 32; height: 34; radius: 17
                        color: selMa.containsMouse ? "#33ffffff" : "#26ffffff"
                        Behavior on color { ColorAnimation { duration: 130 } }
                        UiIcon {
                            anchors.centerIn: parent
                            name: "expand_more"; size: 20; color: "#d9ffffff"
                            rotation: root.playerMenuOpen ? 180 : 0
                            Behavior on rotation { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        }
                    }
                    MouseArea {
                        id: selMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.playerMenuOpen = !root.playerMenuOpen
                    }
                }

                Rectangle {
                    x: 614; width: 222
                    height: plCol.implicitHeight + 12
                    y: 292 - height - 6
                    radius: 16
                    color: "#1c1c1f"
                    border.width: 1
                    border.color: "#26ffffff"
                    opacity: root.playerMenuOpen ? 1 : 0
                    visible: opacity > 0.01
                    scale: root.playerMenuOpen ? 1 : 0.94
                    transformOrigin: Item.Bottom
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                    Column {
                        id: plCol
                        x: 6; y: 6; width: parent.width - 12
                        spacing: 2
                        Repeater {
                            model: Mpris.players.values
                            delegate: Rectangle {
                                id: plItem
                                required property var modelData
                                width: plCol.width; height: 32; radius: 12
                                color: plMa.containsMouse ? "#26ffffff" : "transparent"
                                Rectangle {
                                    x: 10; anchors.verticalCenter: parent.verticalCenter
                                    width: 7; height: 7; radius: 3.5
                                    color: plItem.modelData === root.player ? root.accent : "#33ffffff"
                                }
                                Text {
                                    x: 26; width: parent.width - 36
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: (plItem.modelData.identity || "Player") + (plItem.modelData.isPlaying ? "  ♪" : "")
                                    color: "white"; font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                                MouseArea {
                                    id: plMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: { root.pinnedPlayer = plItem.modelData; root.playerMenuOpen = false }
                                }
                            }
                        }
                    }
                }
            }

            UiView {
                id: tabsView
                width: 360; height: 46
                anchors.horizontalCenter: parent.horizontalCenter
                shown: (root.mode === "panel" || root.mode === "mediapanel") && root.hasMedia
                slide: 6

                Repeater {
                    model: [
                        { id: "panel", label: "Panel", icon: "dashboard" },
                        { id: "media", label: "Media", icon: "queue_music" }
                    ]
                    delegate: Item {
                        id: tabItem
                        required property var modelData
                        required property int index
                        readonly property bool sel: root.tab === modelData.id
                        x: 55 + index * 140; y: 0; width: 130; height: 44

                        Column {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 7; spacing: 3
                            UiIcon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                name: tabItem.modelData.icon; size: 17
                                color: tabItem.sel ? "white" : "#80ffffff"
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: tabItem.modelData.label
                                color: tabItem.sel ? "white" : "#80ffffff"
                                font.pixelSize: 12
                                font.weight: tabItem.sel ? Font.DemiBold : Font.Medium
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.tab = tabItem.modelData.id
                        }
                    }
                }

                Rectangle {
                    y: 42; width: 36; height: 3; radius: 1.5
                    color: root.accent
                    x: 55 + (root.tab === "media" ? 140 : 0) + (130 - width) / 2
                    Behavior on x { SpringAnimation { spring: 5; damping: 0.55; epsilon: 0.5 } }
                }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 45; height: 1
                width: parent.width - 56
                color: "#1affffff"
                opacity: tabsView.opacity
                visible: opacity > 0.01
            }

            NetSettings {
                id: netView
                width: 600; height: 480
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "settings"
                onBack: root.level = 2
                onCloseIsland: root.level = 0
            }

            Item {
                width: island.width; height: 30
                opacity: root.mode === "idle" ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 220 } }
                UiIcon {
                    x: 14; y: 7; size: 16
                    name: "mic_off"; color: "#ff453a"
                    opacity: root.micMuted ? 1 : 0
                    scale: root.micMuted ? 1 : 0.4
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                    Behavior on scale { SpringAnimation { spring: 6; damping: 0.35; epsilon: 0.005 } }
                }

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 54; height: 30
                    visible: Shelf.count > 0
                    Row {
                        anchors.centerIn: parent; spacing: 5
                        Icon { name: "tray"; size: 14; color: "white"; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: Shelf.count; color: "white"; font.pixelSize: 12; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Shelf.toggle() }
                }
                Rectangle {
                    x: island.width - 22; y: 11; width: 8; height: 8; radius: 4
                    color: root.accent
                    opacity: root.unread > 0 ? 1 : 0
                    scale: root.unread > 0 ? 1 : 0.2
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                    Behavior on scale { SpringAnimation { spring: 6; damping: 0.35; epsilon: 0.005 } }
                    SequentialAnimation on opacity {
                        running: root.unread > 0 && root.mode === "idle"
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.45; duration: 1100; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1.0; duration: 1100; easing.type: Easing.InOutSine }
                    }
                }
            }

            UiView {
                width: 200; height: 44
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "mic"
                slide: 6
                Row {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 4
                    spacing: 10
                    UiIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 20
                        name: root.micMuted ? "mic_off" : "mic"
                        color: root.micMuted ? "#ff453a" : "white"
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.micMuted ? "Mic muted" : "Mic on"
                        color: "white"; font.pixelSize: 13; font.weight: Font.Medium
                    }
                }
            }

            UiView {
                id: centerView
                width: 720; height: 430
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "center"

                Item {
                    x: 24; y: 22; width: 300; height: 388
                    opacity: centerView.st(0)
                    transform: Translate { y: (1 - centerView.st(0)) * 16 }

                    Text {
                        x: 4; y: 0
                        text: root.cap(root.enLocale.toString(clock.date, "dddd"))
                        color: root.accent; font.pixelSize: 13; font.weight: Font.DemiBold
                    }
                    Text {
                        x: 4; y: 18
                        text: root.enLocale.toString(clock.date, "d MMMM")
                        color: "white"; font.pixelSize: 30; font.weight: Font.Bold
                    }

                    Rectangle {
                        y: 72; width: 300; height: 316; radius: 20
                        color: "#12ffffff"
                        border.width: 1; border.color: "#14ffffff"

                        Text {
                            id: calTitle
                            x: 18; y: 16
                            text: root.cap(root.enLocale.toString(new Date(root.calYear, root.calMonth, 1), "MMMM yyyy"))
                            color: "white"; font.pixelSize: 15; font.weight: Font.DemiBold
                        }
                        Row {
                            x: 300 - 14 - width; y: 10; spacing: 4
                            UiButton { diameter: 28; iconSize: 18; icon: "chevron_left"; onClicked: root.calShift(-1) }
                            UiButton { diameter: 28; iconSize: 18; icon: "chevron_right"; onClicked: root.calShift(1) }
                        }
                        WheelHandler {
                            onWheel: e => root.calShift(e.angleDelta.y > 0 ? -1 : 1)
                        }

                        Row {
                            x: 10; y: 52
                            Repeater {
                                model: ["M", "T", "W", "T", "F", "S", "S"]
                                Text {
                                    required property var modelData
                                    required property int index
                                    width: 40; horizontalAlignment: Text.AlignHCenter
                                    text: modelData
                                    color: index >= 5 ? "#66ffffff" : "#99ffffff"
                                    font.pixelSize: 11; font.weight: Font.DemiBold
                                }
                            }
                        }
                        Grid {
                            id: calGrid
                            x: 10; y: 72; columns: 7
                            property var cells: { root.calYear; root.calMonth; clock.date; return root.calCells() }
                            Repeater {
                                model: calGrid.cells
                                Item {
                                    required property var modelData
                                    required property int index
                                    width: 40; height: 38
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 32; height: 32; radius: 16
                                        color: parent.modelData.today ? root.accent : "transparent"
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        text: parent.modelData.day
                                        color: parent.modelData.today ? "#101014"
                                             : !parent.modelData.inMonth ? "#33ffffff"
                                             : parent.modelData.weekend ? "#99ffffff" : "white"
                                        font.pixelSize: 13
                                        font.weight: parent.modelData.today ? Font.Bold : Font.Normal
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    x: 348; y: 22; width: 348; height: 388
                    opacity: centerView.st(1)
                    transform: Translate { y: (1 - centerView.st(1)) * 16 }

                    Text {
                        x: 4; y: 6
                        text: "Notifications"
                        color: "white"; font.pixelSize: 18; font.weight: Font.Bold
                    }
                    Text {
                        x: 4; y: 30
                        text: root.dnd ? "Do not disturb on"
                            : notifs.count === 0 ? "Nothing new" : notifs.count + (notifs.count > 1 ? " notifications" : " notification")
                        color: root.dnd ? root.accent : "#80ffffff"; font.pixelSize: 12
                    }
                    Row {
                        x: 348 - width; y: 4; spacing: 6
                        UiButton {
                            diameter: 34; iconSize: 18
                            icon: root.dnd ? "bell_off" : "bell"
                            idleColor: root.dnd ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.35) : "#1affffff"
                            onClicked: root.setDnd(!root.dnd)
                        }
                        UiButton {
                            diameter: 34; iconSize: 18; icon: "clear_all"
                            idleColor: "#1affffff"
                            opacity: notifs.count > 0 ? 1 : 0.35
                            onClicked: root.clearNotifs()
                        }
                        UiButton {
                            diameter: 34; iconSize: 20; icon: "expand_less"
                            idleColor: "#1affffff"
                            onClicked: root.level = 0
                        }
                    }

                    Column {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 170; spacing: 10
                        visible: notifs.count === 0
                        UiIcon { anchors.horizontalCenter: parent.horizontalCenter; name: root.dnd ? "bell_off" : "bell"; size: 40; color: "#33ffffff" }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "No notifications"
                            color: "#66ffffff"; font.pixelSize: 13
                        }
                    }

                    ListView {
                        id: notifList
                        y: 62; width: 348; height: 326
                        clip: true
                        spacing: 8
                        model: notifs
                        boundsBehavior: Flickable.StopAtBounds
                        add: Transition {
                            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 260 }
                            NumberAnimation { property: "x"; from: 40; to: 0; duration: 360; easing.type: Easing.OutCubic }
                        }
                        remove: Transition {
                            NumberAnimation { property: "opacity"; to: 0; duration: 200 }
                            NumberAnimation { property: "x"; to: 120; duration: 240; easing.type: Easing.InCubic }
                        }
                        displaced: Transition {
                            NumberAnimation { properties: "y"; duration: 280; easing.type: Easing.OutCubic }
                        }

                        delegate: Rectangle {
                            id: nd
                            required property int index
                            required property string app
                            required property string title
                            required property string body
                            required property string icon
                            required property real time
                            width: 348
                            height: Math.max(64, ndText.implicitHeight + 22)
                            radius: 16
                            color: ndMa.containsMouse ? "#24ffffff" : "#14ffffff"
                            Behavior on color { ColorAnimation { duration: 130 } }

                            MouseArea {
                                id: ndMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.openNotif(nd.index)
                            }
                            Rectangle {
                                x: 12; y: 12; width: 36; height: 36; radius: 10
                                color: "#1affffff"
                                Image {
                                    id: ndImg
                                    anchors.fill: parent; anchors.margins: nd.icon.startsWith("image://icon") ? 4 : 0
                                    source: nd.icon
                                    sourceSize.width: 72; sourceSize.height: 72
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    visible: status === Image.Ready
                                }
                                UiIcon { anchors.centerIn: parent; size: 18; name: "bell"; color: "#99ffffff"; visible: ndImg.status !== Image.Ready }
                            }
                            Column {
                                id: ndText
                                x: 60; y: 11; width: 348 - 60 - 36
                                spacing: 2
                                Text {
                                    width: parent.width
                                    text: nd.app + "  ·  " + root.ago(nd.time)
                                    color: "#80ffffff"; font.pixelSize: 10
                                    elide: Text.ElideRight
                                }
                                Text {
                                    width: parent.width
                                    text: nd.title
                                    color: "white"; font.pixelSize: 13; font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                                Text {
                                    width: parent.width
                                    visible: text !== ""
                                    text: nd.body
                                    textFormat: Text.StyledText
                                    color: "#b3ffffff"; font.pixelSize: 12
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 3
                                    elide: Text.ElideRight
                                }
                            }
                            UiButton {
                                x: 348 - 32; y: 8
                                diameter: 24; iconSize: 14; icon: "close"
                                idleColor: "#1affffff"
                                opacity: ndMa.containsMouse || hovered ? 1 : 0
                                property bool hovered: false
                                Behavior on opacity { NumberAnimation { duration: 150 } }
                                onClicked: root.dropNotif(nd.index)
                                HoverHandler { onHoveredChanged: parent.hovered = hovered }
                            }
                        }
                    }
                }
            }

            UiView {
                id: volView
                width: 250; height: 44
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "volume"
                slide: 6

                property real vol: root.audio ? root.audio.volume : 0
                property bool muted: root.audio ? root.audio.muted : false

                UiIcon {
                    x: 16; anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 4
                    size: 20
                    name: (volView.muted || volView.vol <= 0) ? "mute" : "volume"
                }
                Rectangle {
                    id: popTrack
                    x: 46; width: 250 - 46 - 58; height: 6; radius: 3
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 4
                    color: "#33ffffff"
                    Rectangle {
                        height: parent.height; radius: 3
                        color: volView.muted ? "#ff453a" : "white"
                        width: popTrack.width * Math.max(0, Math.min(1, volView.vol))
                        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    }
                }
                Text {
                    x: 250 - 16 - width
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 4
                    text: volView.muted ? "mute" : Math.round(volView.vol * 100) + "%"
                    color: "white"; font.pixelSize: 13; font.weight: Font.Medium
                }
            }

            UiView {
                id: notifView
                width: 380; height: 76
                anchors.horizontalCenter: parent.horizontalCenter
                shown: root.mode === "notif"
                slide: 8

                Rectangle {
                    x: 16; y: 18; width: 42; height: 42; radius: 12
                    color: "#1affffff"
                    opacity: notifView.st(0)
                    scale: 0.6 + 0.4 * notifView.st(0)
                    Image {
                        id: npImg
                        anchors.fill: parent; anchors.margins: root.notifIcon.startsWith("image://icon") ? 5 : 0
                        source: root.notifIcon
                        sourceSize.width: 84; sourceSize.height: 84
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                    }
                    UiIcon { anchors.centerIn: parent; size: 20; name: "bell"; color: "#ccffffff"; visible: npImg.status !== Image.Ready }
                }
                Text {
                    x: 70; y: 14; width: 290
                    text: root.notifApp
                    color: "#80ffffff"; font.pixelSize: 11
                    elide: Text.ElideRight
                    opacity: notifView.st(0)
                }
                Text {
                    x: 70; y: 29; width: 290
                    text: root.notifTitle
                    color: "white"; font.pixelSize: 15; font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    opacity: notifView.st(1)
                    transform: Translate { y: (1 - notifView.st(1)) * 8 }
                }
                Text {
                    x: 70; y: 50; width: 290
                    text: root.notifBody
                    textFormat: Text.StyledText
                    color: "#b3ffffff"; font.pixelSize: 12
                    maximumLineCount: 1
                    elide: Text.ElideRight
                    opacity: notifView.st(2)
                    transform: Translate { y: (1 - notifView.st(2)) * 8 }
                }
            }

            Timer {
                interval: root.mode === "mediapanel" ? 40 : 500; repeat: true
                running: (root.mode === "media" || root.mode === "mediapanel") && root.playing
                onTriggered: if (root.player) root.player.positionChanged()
            }
        }
    }
}
