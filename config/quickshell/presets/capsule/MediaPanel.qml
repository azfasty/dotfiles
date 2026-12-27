import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import qs.core.services
import qs.core.ui

Card {
    id: mp
    width: 420
    height: big ? 546 : 600

    property bool big: false
    property real b: 0
    property real turn: 0
    readonly property real flipped: Math.sin(turn * Math.PI / 180)
    function flipCover() {
        flip.stop()
        glideMs = 820
        big = !big
        grow.to = big ? 1 : 0; spin.to = big ? 180 : 0
        flip.start()
    }
    ParallelAnimation {
        id: flip
        onFinished: mp.glideMs = 480
        NumberAnimation { id: grow; target: mp; property: "b"; duration: 820; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.2, 0, 0, 1, 1, 1] }
        NumberAnimation { id: spin; target: mp; property: "turn"; duration: 820; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.35, 0, 0.15, 1, 1, 1] }
    }

    onShownChanged: {
        Media.watchers += shown ? 1 : -1
        Media.barUsers += shown ? 1 : -1
        Media.lyricsUsers += shown ? 1 : -1
    }

    Component.onCompleted: stagger([head, spectrum, prog, ctl, words], 0, 1.8)
    property real fresh: 1
    Connections { target: Media; function onTitleChanged() { if (mp.shown) swap.restart() } }
    NumberAnimation { id: swap; target: mp; property: "fresh"; from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }

    Item {
        id: head
        width: parent.width; height: 120 + (width - 120) * mp.b
        ClippingRectangle {
            id: cover
            z: 1
            width: head.height; height: width; radius: 16; color: "#1c1c1f"
            property real lift: coverMa.pressed ? 0.97 : coverMa.containsMouse && !mp.big ? 1.03 : 1
            Behavior on lift { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            scale: (0.94 + 0.06 * mp.fresh) * lift * (1 - 0.1 * mp.flipped); opacity: 0.3 + 0.7 * mp.fresh
            readonly property real lean: coverMa.containsMouse && !flip.running ? 1 - 0.65 * mp.b : 0
            property real leanX: lean * (coverMa.mouseX / Math.max(1, width) * 2 - 1)
            property real leanY: lean * (coverMa.mouseY / Math.max(1, height) * 2 - 1)
            Behavior on leanX { SmoothedAnimation { velocity: -1; duration: 160 } }
            Behavior on leanY { SmoothedAnimation { velocity: -1; duration: 160 } }
            readonly property bool back: mp.turn >= 90
            transform: [
                Rotation {
                    origin.x: cover.width / 2; origin.y: cover.height / 2
                    axis { x: 1; y: 0; z: 0 }
                    angle: -16 * cover.leanY
                },
                Rotation {
                    origin.x: cover.width / 2; origin.y: cover.height / 2
                    axis { x: 0; y: 1; z: 0 }
                    angle: (cover.back ? mp.turn - 180 : mp.turn) + 20 * cover.leanX
                }
            ]
            Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(640, 640); mipmap: true; fillMode: Image.PreserveAspectCrop; asynchronous: true }
            Icon { anchors.centerIn: parent; visible: Media.art === ""; name: "music"; size: 40 + 60 * mp.b; color: "#59ffffff" }
            Item {
                anchors.fill: parent
                visible: cover.back
                Item {
                    id: drift
                    anchors.fill: parent
                    readonly property bool live: cover.back && mp.shown
                    property real beat: live ? Media.bass : 0
                    Behavior on beat { SmoothedAnimation { velocity: -1; duration: 160 } }
                    scale: 1.55 + 0.16 * beat
                    NumberAnimation on rotation { running: drift.live && Media.playing; from: 0; to: 360; duration: 60000; loops: Animation.Infinite }
                    Image {
                        anchors.fill: parent; source: cover.back ? Media.art : ""; sourceSize: Qt.size(64, 64); fillMode: Image.PreserveAspectCrop; asynchronous: true
                        layer.enabled: cover.back
                        layer.effect: MultiEffect { blurEnabled: true; blur: 1; blurMax: 48; saturation: 0.35; autoPaddingEnabled: false }
                    }
                }
                Rectangle { anchors.fill: parent; color: "#8c000000" }
                LiveLyrics { anchors.fill: parent; anchors.margins: 18; cap: mp.cap; shown: cover.back && mp.shown }
            }
            Rectangle {
                width: parent.width * 0.55; height: parent.height * 1.8
                anchors.verticalCenter: parent.verticalCenter
                x: parent.width * (0.22 - 0.75 * cover.leanX)
                rotation: 24
                opacity: 0.2 * Math.min(1, Math.abs(cover.leanX) + Math.abs(cover.leanY))
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#00ffffff" }
                    GradientStop { position: 0.5; color: "#ffffffff" }
                    GradientStop { position: 1; color: "#00ffffff" }
                }
            }
            Rectangle { anchors.fill: parent; color: "black"; opacity: 0.55 * mp.flipped }
            MouseArea { id: coverMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mp.flipCover() }
        }
        Column {
            x: 136; width: parent.width - 136
            y: (120 - height) / 2
            spacing: 4
            opacity: mp.fresh * Math.max(0, 1 - 3 * mp.b)
            enabled: !mp.big
            transform: Translate { x: 14 * (1 - mp.fresh) + 40 * mp.b }
            Text { width: parent.width; text: Media.title || "Nothing playing"; elide: Text.ElideRight; color: mp.cap.fg; font.family: mp.cap.sans; font.pixelSize: 18; font.weight: Font.Bold; maximumLineCount: 2; wrapMode: Text.WordWrap }
            Text { width: parent.width; text: Media.artist; elide: Text.ElideRight; color: "#cfcfcf"; font.family: mp.cap.sans; font.pixelSize: 14 }
            Text { width: parent.width; text: Media.album; elide: Text.ElideRight; color: mp.cap.dim; font.family: mp.cap.sans; font.pixelSize: 12 }
            Rectangle {
                visible: Media.players.length > 1
                width: appT.implicitWidth + 20; height: 22; radius: 11; color: pm.containsMouse ? "#2affffff" : "#16ffffff"
                Text { id: appT; anchors.centerIn: parent; text: Media.appName + "  ⇄"; color: mp.cap.fg; font.family: mp.cap.sans; font.pixelSize: 11 }
                MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Media.cycle() }
            }
        }
    }

    Item {
        id: spectrum
        anchors.top: head.bottom; anchors.topMargin: 16 * (1 - mp.b)
        width: parent.width; height: 40 * (1 - mp.b)
        Row {
            id: bars
            width: parent.width; height: 40
            spacing: 2
            opacity: Math.max(0, 1 - 2.5 * mp.b)
            visible: opacity > 0
            readonly property int n: 40
            Repeater {
                model: bars.n
                Rectangle {
                    required property int index
                    readonly property real v: Media.bars.length > index ? Media.bars[index] : 0
                    width: (bars.width - (bars.n - 1) * 2) / bars.n
                    height: Math.max(2, v * bars.height)
                    anchors.bottom: parent.bottom
                    radius: 1.5
                    color: Qt.rgba(1, 1, 1, 0.25 + 0.6 * v)
                    Behavior on height { NumberAnimation { duration: 70 } }
                }
            }
        }
    }

    Column {
        id: prog
        anchors.top: spectrum.bottom; anchors.topMargin: 12
        width: parent.width; spacing: 4
        Slider {
            width: parent.width; thickness: 4
            value: Media.length > 0 ? Media.position / Media.length : 0
            onCommitted: v => Media.seek(v)
        }
        Item {
            width: parent.width; height: 14
            Text { text: Media.fmt(Media.position); color: mp.cap.dim; font.family: mp.cap.mono; font.pixelSize: 11 }
            Text { anchors.right: parent.right; text: Media.fmt(Media.length); color: mp.cap.dim; font.family: mp.cap.mono; font.pixelSize: 11 }
        }
    }

    Row {
        id: ctl
        anchors.top: prog.bottom; anchors.topMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 18
        Repeater {
            model: [{ i: "prev", a: () => Media.prev(), big: false }, { i: Media.playing ? "pause" : "play", a: () => Media.toggle(), big: true }, { i: "next", a: () => Media.next(), big: false }]
            Rectangle {
                required property var modelData
                width: modelData.big ? 54 : 42; height: width; radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                color: modelData.big ? mp.cap.fg : cb.containsMouse ? "#26ffffff" : "#00ffffff"
                Behavior on color { ColorAnimation { duration: 150 } }
                scale: cb.pressed ? 0.92 : 1
                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Icon { anchors.centerIn: parent; name: parent.modelData.i; size: parent.modelData.big ? 28 : 24; color: parent.modelData.big ? "#111111" : mp.cap.fg }
                MouseArea { id: cb; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.modelData.a() }
            }
        }
    }

    Rectangle {
        anchors.right: parent.right; anchors.verticalCenter: ctl.verticalCenter
        width: 36; height: 36; radius: 18
        opacity: ctl.opacity
        color: ex.containsMouse ? "#26ffffff" : "#00ffffff"
        Behavior on color { ColorAnimation { duration: 150 } }
        Icon { anchors.centerIn: parent; name: "expand"; size: 20; color: mp.cap.fg }
        MouseArea { id: ex; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { mp.cap.panel = ""; mp.cap.concert = true } }
    }

    Item {
        id: words
        anchors.top: ctl.bottom; anchors.topMargin: 14
        width: parent.width; height: 568 - y
        Rectangle {
            anchors.fill: parent
            radius: 16; color: mp.cap.tileBg; clip: true
            opacity: Math.max(0, 1 - 2.5 * mp.b)
            visible: opacity > 0
            Lyrics { anchors.fill: parent; anchors.margins: 14; cap: mp.cap; shown: !mp.big }
        }
    }
}
