import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core.services
import qs.core.ui

PanelWindow {
    id: w
    property var cap
    screen: Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: cap.concert || stage.t > 0.001
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "capsule-concert"
    WlrLayershell.keyboardFocus: cap.concert ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    readonly property real s: Math.max(0.6, Math.min(width / 1920, height / 1080))

    property bool held: false
    onVisibleChanged: hold(visible)
    function hold(v) {
        if (v === held) return
        held = v
        const n = v ? 1 : -1
        Media.watchers += n; Media.barUsers += n; Media.lyricsUsers += n
        if (v) { art = Media.art; keys.forceActiveFocus(); wake() }
    }

    Stage { id: stage; view: w; want: w.cap.concert; inMs: 1100; outMs: 380 }
    readonly property real t: stage.t

    property color tint: "#f2f2f2"
    property color tint2: "#8c8c8c"
    Behavior on tint { ColorAnimation { duration: 900 } }
    Behavior on tint2 { ColorAnimation { duration: 900 } }
    Canvas {
        id: reader
        width: 24; height: 24
        renderStrategy: Canvas.Immediate
        function load() { if (w.visible && w.art !== "") { if (isImageLoaded(w.art)) requestPaint(); else loadImage(w.art) } }
        onAvailableChanged: load()
        onImageLoaded: requestPaint()
        onPaint: {
            if (w.art === "" || !isImageLoaded(w.art)) return
            const c = getContext("2d")
            c.drawImage(w.art, 0, 0, 24, 24)
            w.pick(c.getImageData(0, 0, 24, 24).data)
        }
    }
    onArtChanged: reader.load()
    function pick(d) {
        const bins = []
        for (let i = 0; i < 24; i++) bins.push({ w: 0, x: 0, y: 0, s: 0 })
        for (let i = 0; i < d.length; i += 4) {
            const r = d[i] / 255, g = d[i + 1] / 255, b = d[i + 2] / 255
            const hi = Math.max(r, g, b), lo = Math.min(r, g, b), k = hi - lo
            if (hi < 0.15 || k < 0.08) continue
            let h = hi === r ? ((g - b) / k + 6) % 6 : hi === g ? (b - r) / k + 2 : (r - g) / k + 4
            const o = bins[Math.floor(h * 4) % 24], q = k * hi
            o.w += q; o.x += q * Math.cos(h * Math.PI / 3); o.y += q * Math.sin(h * Math.PI / 3); o.s += q * k / hi
        }
        const hue = o => ((Math.atan2(o.y, o.x) / (2 * Math.PI)) + 1) % 1
        const all = bins.filter(o => o.w > 0).sort((a, b) => b.w - a.w)
        const sum = all.reduce((n, o) => n + o.w, 0)
        if (sum < 6) { tint = "#f2f2f2"; tint2 = "#8c8c8c"; return }
        const a = all[0], ha = hue(a)
        const far = all.find(o => { const e = Math.abs(hue(o) - ha); return Math.min(e, 1 - e) > 0.09 && o.w > sum * 0.06 })
        const sat = o => Math.min(0.95, Math.max(0.45, o.s / o.w * 1.1))
        tint = Qt.hsla(ha, sat(a), 0.68, 1)
        tint2 = far ? Qt.hsla(hue(far), sat(far), 0.6, 1) : Qt.hsla((ha + 0.07) % 1, sat(a), 0.5, 1)
    }

    property string art: ""
    property real spin: 0
    Connections { target: Media; function onArtChanged() { if (w.visible && Media.art !== "") change.restart() } }
    SequentialAnimation {
        id: change
        NumberAnimation { target: w; property: "spin"; to: 90; duration: 300; easing.type: Easing.InCubic }
        ScriptAction { script: { w.art = Media.art; w.spin = -90 } }
        NumberAnimation { target: w; property: "spin"; to: 0; duration: 700; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
    }

    property real beat: Media.bass
    Behavior on beat { SmoothedAnimation { velocity: -1; duration: 140 } }

    property bool awake: true
    function wake() { awake = true; rest.restart() }
    Timer { id: rest; interval: 2600; running: w.visible; onTriggered: w.awake = false }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        opacity: Math.min(1, w.t * 1.8)
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Escape) w.cap.concert = false
            else if (e.key === Qt.Key_Space) Media.toggle()
            else if (e.key === Qt.Key_Right) Media.next()
            else if (e.key === Qt.Key_Left) Media.prev()
            else return
            e.accepted = true
        }

        Rectangle { anchors.fill: parent; color: "#08080a" }
        Item {
            anchors.fill: parent; clip: true
            Item {
                id: drift
                anchors.centerIn: parent
                width: Math.max(parent.width, parent.height) * 1.2; height: width
                scale: 1 + 0.08 * w.beat
                NumberAnimation on rotation { running: w.visible && Media.playing; from: 0; to: 360; duration: 120000; loops: Animation.Infinite }
                Image {
                    anchors.fill: parent; source: w.art; sourceSize: Qt.size(64, 64); fillMode: Image.PreserveAspectCrop; asynchronous: true
                    layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(256, 256)
                    layer.effect: MultiEffect { blurEnabled: true; blur: 1; blurMax: 64; saturation: 0.3; autoPaddingEnabled: false }
                }
            }
        }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: "#99060608" }
                GradientStop { position: 0.55; color: "#a6060608" }
                GradientStop { position: 1; color: "#e6060608" }
            }
        }
        MouseArea {
            id: move
            anchors.fill: parent; hoverEnabled: true
            cursorShape: w.awake ? Qt.ArrowCursor : Qt.BlankCursor
            onPositionChanged: w.wake()
            onClicked: w.wake()
        }

        readonly property bool words: Media.lyricsState === "ok"
        Item {
            id: disc
            width: 460 * w.s; height: width
            y: keys.height * 0.44 - height / 2
            x: keys.words ? keys.width * 0.27 - width / 2 : (keys.width - width) / 2
            Behavior on x { enabled: w.t > 0.9; NumberAnimation { duration: 900; easing.type: Easing.InOutCubic } }
            property real mx: move.containsMouse ? move.mouseX / keys.width * 2 - 1 : 0
            property real my: move.containsMouse ? move.mouseY / keys.height * 2 - 1 : 0
            Behavior on mx { SmoothedAnimation { velocity: -1; duration: 350 } }
            Behavior on my { SmoothedAnimation { velocity: -1; duration: 350 } }
            scale: (0.6 + 0.4 * w.t) * (1 + 0.035 * w.beat)
            transform: [
                Rotation { origin.x: disc.width / 2; origin.y: disc.height / 2; axis { x: 1; y: 0; z: 0 } angle: -12 * disc.my },
                Rotation { origin.x: disc.width / 2; origin.y: disc.height / 2; axis { x: 0; y: 1; z: 0 } angle: 16 * disc.mx - 70 * (1 - w.t) }
            ]

            Repeater {
                model: 88
                Item {
                    id: ray
                    required property int index
                    readonly property int edge: Math.floor(index / 22)
                    readonly property real at: (index % 22 + 0.5) / 22
                    readonly property real along: 0.05 + 0.9 * at
                    readonly property real path: edge === 0 ? Math.abs(at - 0.5) / 2 : edge === 2 ? 1 - Math.abs(at - 0.5) / 2 : edge === 1 ? 0.25 + (1 - at) / 2 : 0.25 + (1 - at) / 2
                    readonly property int band: 19 - Math.min(19, Math.floor(path * 20))
                    readonly property real level: Media.bars.length > band ? Math.pow(Media.bars[band], 0.7) : 0
                    x: edge === 1 ? disc.width : edge === 3 ? 0 : disc.width * along
                    y: edge === 0 ? disc.height : edge === 2 ? 0 : disc.height * along
                    rotation: edge === 0 ? 180 : edge === 1 ? 90 : edge === 2 ? 0 : -90
                    Rectangle {
                        width: 7 * w.s; radius: width / 2
                        x: -width / 2; y: -height - 14 * w.s
                        height: width + 84 * w.s * ray.level
                        Behavior on height { NumberAnimation { duration: 70 } }
                        color: Qt.rgba(w.tint.r + (w.tint2.r - w.tint.r) * ray.path, w.tint.g + (w.tint2.g - w.tint.g) * ray.path, w.tint.b + (w.tint2.b - w.tint.b) * ray.path, 1)
                        opacity: (0.45 + 0.55 * ray.level) * w.t
                        antialiasing: true
                    }
                }
            }
            ClippingRectangle {
                id: cover
                anchors.fill: parent
                radius: 26 * w.s; color: "#1c1c1f"
                transform: Rotation { origin.x: cover.width / 2; origin.y: cover.height / 2; axis { x: 0; y: 1; z: 0 } angle: w.spin }
                Image { anchors.fill: parent; source: w.art; sourceSize: Qt.size(920, 920); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                Icon { anchors.centerIn: parent; visible: w.art === ""; name: "music"; size: 120 * w.s; color: "#40ffffff" }
                Rectangle {
                    width: parent.width * 0.5; height: parent.height * 1.8
                    anchors.verticalCenter: parent.verticalCenter
                    x: parent.width * (0.25 - 0.8 * disc.mx); rotation: 24
                    opacity: 0.16 * Math.min(1, Math.abs(disc.mx) + Math.abs(disc.my))
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#00ffffff" }
                        GradientStop { position: 0.5; color: "#ffffffff" }
                        GradientStop { position: 1; color: "#00ffffff" }
                    }
                }
            }
        }

        Column {
            id: info
            width: 560 * w.s
            x: disc.x + disc.width / 2 - width / 2
            y: disc.y + disc.height + 118 * w.s + 40 * (1 - w.t)
            spacing: 6 * w.s
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; textFormat: Text.PlainText; text: Media.has ? Media.title : "Nothing playing"; color: "white"; font.family: "Inter Display"; font.pixelSize: 34 * w.s; font.weight: Font.Bold }
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; textFormat: Text.PlainText; text: Media.artist; color: w.tint; font.family: w.cap.sans; font.pixelSize: 19 * w.s; font.weight: Font.Medium }
            Item { width: 1; height: 10 * w.s }
            Item {
                width: parent.width; height: 22 * w.s
                Text { id: t0; anchors.verticalCenter: parent.verticalCenter; text: Media.fmt(Media.position); color: "#99ffffff"; font.family: w.cap.mono; font.pixelSize: 12 * w.s }
                Text { id: t1; anchors.verticalCenter: parent.verticalCenter; anchors.right: parent.right; text: Media.fmt(Media.length); color: "#99ffffff"; font.family: w.cap.mono; font.pixelSize: 12 * w.s }
                Rectangle {
                    id: track
                    anchors.left: t0.right; anchors.right: t1.left; anchors.margins: 14 * w.s
                    anchors.verticalCenter: parent.verticalCenter
                    height: seek.containsMouse ? 7 : 4; radius: height / 2; color: "#33ffffff"
                    Behavior on height { NumberAnimation { duration: 140 } }
                    Rectangle {
                        height: parent.height; radius: height / 2; color: w.tint
                        width: parent.width * (Media.length > 0 ? Math.min(1, Media.position / Media.length) : 0)
                    }
                    MouseArea { id: seek; anchors.fill: parent; anchors.margins: -9; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: w.wake(); onClicked: m => Media.seek(Math.max(0, Math.min(1, (m.x - 9) / track.width))) }
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 20 * w.s
                opacity: w.awake ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 350 } }
                Repeater {
                    model: [{ i: "prev", a: () => Media.prev() }, { i: Media.playing ? "pause" : "play", a: () => Media.toggle() }, { i: "next", a: () => Media.next() }]
                    Rectangle {
                        required property var modelData
                        width: 46 * w.s; height: width; radius: width / 2
                        color: mb.containsMouse ? "#33ffffff" : "#14ffffff"
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Icon { anchors.centerIn: parent; name: parent.modelData.i; size: 24 * w.s; color: "white" }
                        MouseArea { id: mb; anchors.fill: parent; hoverEnabled: true; cursorShape: w.awake ? Qt.PointingHandCursor : Qt.BlankCursor; onPositionChanged: w.wake(); onClicked: { w.wake(); parent.modelData.a() } }
                    }
                }
            }
        }

        Item {
            x: keys.width * 0.52 + 80 * (1 - w.t)
            y: keys.height * 0.1
            width: keys.width * 0.42; height: keys.height * 0.8
            opacity: keys.words ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 600 } }
            layer.enabled: true
            layer.effect: MultiEffect { maskEnabled: true; maskSource: fade; maskThresholdMin: 0.5; maskSpreadAtMin: 1; autoPaddingEnabled: false }
            LiveLyrics {
                anchors.fill: parent
                cap: w.cap; shown: w.visible
                flush: true; size: 40 * w.s; gap: 30 * w.s
                tint: Qt.tint("white", Qt.rgba(w.tint.r, w.tint.g, w.tint.b, 0.3))
            }
        }
        Rectangle {
            id: fade
            width: keys.width * 0.42; height: keys.height * 0.8
            visible: false; layer.enabled: true
            gradient: Gradient {
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 0.2; color: "white" }
                GradientStop { position: 0.8; color: "white" }
                GradientStop { position: 1; color: "transparent" }
            }
        }

        Rectangle {
            anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 28 * w.s
            width: 44 * w.s; height: width; radius: width / 2
            color: cl.containsMouse ? "#33ffffff" : "#14ffffff"
            opacity: w.awake ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 350 } }
            Icon { anchors.centerIn: parent; name: "close"; size: 20 * w.s; color: "white" }
            MouseArea { id: cl; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: w.wake(); onClicked: w.cap.concert = false }
        }
    }
}
