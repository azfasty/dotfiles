import QtQuick
import QtQuick.Shapes

FocusScope {
    id: field

    property string value: ""
    property bool revealed: false
    property bool busy: false
    property bool failed: false
    property string fontFamily: "monospace"
    property real fontPixelSize: 18
    property color accent: "#89b4fa"
    property color textColor: "#ffffff"
    property Item backdrop: null
    property bool live: true

    signal edited(string newText)
    signal submitted()
    signal escaped()

    implicitWidth: 380
    implicitHeight: 48

    readonly property real dotSize: Math.round(height * 0.3)
    property real revealProgress: revealed ? 1.0 : 0.0
    readonly property real rp: Math.max(0, Math.min(1, revealProgress))

    Behavior on revealProgress {
        NumberAnimation { duration: 250; easing.type: Easing.OutBack; easing.overshoot: 1.25 }
    }

    function forceInputFocus() { input.forceActiveFocus(); }
    function shake() { shakeAnim.restart(); }

    function sync() {
        const str = field.value;
        if (input.text !== str) input.text = str;
        const n = Math.min(str.length, charModel.count);
        let m = 0;
        while (m < n && str[m] === charModel.get(m).glyph) m++;
        while (charModel.count > m) charModel.remove(charModel.count - 1);
        for (let i = m; i < str.length; i++) charModel.append({ glyph: str[i] });
    }
    onValueChanged: sync()

    ListModel { id: charModel }

    TextMetrics {
        id: metrics
        font.family: field.fontFamily
        font.pixelSize: field.fontPixelSize
        text: "0"
    }

    Item {
        id: content
        anchors.fill: parent
        scale: field.failed ? 1.02 : (field.busy ? 0.98 : 1.0)
        Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
        transform: Translate { id: shakeT; x: 0 }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: shakeT; property: "x"; to: -8; duration: 50 }
            NumberAnimation { target: shakeT; property: "x"; to: 8; duration: 70 }
            NumberAnimation { target: shakeT; property: "x"; to: -5; duration: 60 }
            NumberAnimation { target: shakeT; property: "x"; to: 5; duration: 60 }
            NumberAnimation { target: shakeT; property: "x"; to: 0; duration: 50 }
        }

        GlassPanel {
            anchors.fill: parent
            radius: height / 2
            backdrop: field.backdrop
            live: field.live
            blurAmount: 0.75
            tint: "#24ffffff"
            borderColor: field.failed ? "#ff6961"
                       : (field.activeFocus ? "#4dffffff" : "#1fffffff")
        }

        Rectangle {
            id: submitBtn
            width: field.height - 12
            height: width
            radius: width / 2
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter

            readonly property bool ready: field.value.length > 0 && !field.busy
            color: field.failed ? "#ff6961"
                 : ready ? (submitMa.containsMouse ? "#ffffffff" : "#e6ffffff")
                 : (submitMa.containsMouse ? "#33ffffff" : "#1fffffff")
            scale: submitMa.pressed ? 0.92 : 1.0
            Behavior on color { ColorAnimation { duration: 140 } }
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

            Shape {
                width: 24
                height: 24
                scale: (submitBtn.height * 0.46) / 24
                anchors.centerIn: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: submitBtn.ready || field.failed ? "#11111b" : "#b3ffffff"
                    strokeWidth: 2.2
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M5 12 L19 12 M13 6 L19 12 L13 18" }
                }
            }
            MouseArea {
                id: submitMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    field.forceInputFocus();
                    field.submitted();
                }
            }
        }

        Item {
            id: eyeBtn
            width: Math.round(field.height * 0.62)
            height: width
            anchors.right: submitBtn.left
            anchors.rightMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            scale: eyeMa.pressed ? 0.88 : 1.0
            opacity: eyeMa.containsMouse ? 1.0 : 0.7
            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 140 } }

            Shape {
                width: 24
                height: 24
                scale: (eyeBtn.height * 0.62) / 24
                anchors.centerIn: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: "white"
                    strokeWidth: 1.9
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M2 12 C5 6.5 8.2 5 12 5 C15.8 5 19 6.5 22 12 C19 17.5 15.8 19 12 19 C8.2 19 5 17.5 2 12 Z" }
                }
                ShapePath {
                    strokeColor: "white"
                    strokeWidth: 1.9
                    fillColor: "transparent"
                    PathSvg { path: "M9 12 A3 3 0 1 0 15 12 A3 3 0 1 0 9 12 Z" }
                }
                ShapePath {
                    strokeColor: Qt.rgba(1, 1, 1, 1.0 - field.rp)
                    strokeWidth: 1.9
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    PathSvg { path: "M4.5 19.5 L19.5 4.5" }
                }
            }
            MouseArea {
                id: eyeMa
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    field.revealed = !field.revealed;
                    field.forceInputFocus();
                }
            }
        }

        Item {
            id: area
            readonly property real inset: content.width - eyeBtn.x + 6
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: inset
            anchors.rightMargin: inset
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            clip: true

            Text {
                anchors.centerIn: parent
                text: field.busy ? "Checking…" : "Password"
                color: "#ffffff"
                font.family: field.fontFamily
                font.pixelSize: field.fontPixelSize
                opacity: charModel.count === 0 ? 0.6 : 0.0
                Behavior on opacity { NumberAnimation { duration: 150 } }
            }

            TextInput {
                id: input
                anchors.fill: parent
                opacity: 0
                focus: true
                readOnly: field.busy
                maximumLength: 256
                font.family: field.fontFamily
                font.pixelSize: field.fontPixelSize

                Keys.onPressed: event => {
                    if (event.isAutoRepeat && event.key !== Qt.Key_Backspace) event.accepted = true;
                }
                Keys.onEscapePressed: field.escaped()
                onTextEdited: field.edited(text)
                onAccepted: field.submitted()
                Component.onCompleted: forceActiveFocus()
            }

            ListView {
                id: row
                height: parent.height
                orientation: ListView.Horizontal
                interactive: false
                spacing: 4
                width: contentWidth
                opacity: field.busy ? 0.5 : 1.0
                x: contentWidth <= area.width ? (area.width - contentWidth) / 2 : area.width - contentWidth - 2
                model: charModel

                Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 150 } }

                add: Transition {
                    ParallelAnimation {
                        NumberAnimation { property: "scale"; from: 0.6; to: 1.0; duration: 250; easing.type: Easing.OutBack; easing.overshoot: 1.35 }
                        NumberAnimation { property: "y"; from: 4; to: 0; duration: 250; easing.type: Easing.OutBack; easing.overshoot: 1.25 }
                        NumberAnimation { property: "rotation"; from: -9; to: 0; duration: 250; easing.type: Easing.OutCubic }
                        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 150; easing.type: Easing.OutQuad }
                    }
                }
                remove: Transition {
                    ParallelAnimation {
                        NumberAnimation { property: "scale"; to: 0.0; duration: 130; easing.type: Easing.InCubic }
                        NumberAnimation { property: "rotation"; to: 6; duration: 130; easing.type: Easing.InCubic }
                        NumberAnimation { property: "opacity"; to: 0; duration: 100; easing.type: Easing.InQuad }
                    }
                }
                displaced: Transition {
                    NumberAnimation { properties: "x,y"; duration: 160; easing.type: Easing.OutCubic }
                }

                delegate: Item {
                    id: slot
                    required property string glyph

                    width: field.rp > 0.5 ? metrics.width : field.dotSize
                    height: row.height
                    transformOrigin: Item.Center

                    Rectangle {
                        id: cube
                        anchors.centerIn: parent
                        width: field.dotSize
                        height: width
                        radius: 3
                        color: field.textColor
                        antialiasing: true

                        property real pop: 1.0
                        opacity: 1.0 - field.rp
                        scale: (1.0 - field.rp) * pop
                        rotation: field.rp * -12
                        visible: opacity > 0.01

                        Component.onCompleted: { pop = 0.82; popAnim.restart(); }
                        SequentialAnimation {
                            id: popAnim
                            NumberAnimation { target: cube; property: "pop"; to: 1.12; duration: 110; easing.type: Easing.OutBack; easing.overshoot: 1.25 }
                            NumberAnimation { target: cube; property: "pop"; to: 1.0; duration: 170; easing.type: Easing.OutCubic }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: slot.glyph
                        color: field.textColor
                        font.family: field.fontFamily
                        font.pixelSize: field.fontPixelSize
                        opacity: field.rp
                        scale: 0.88 + 0.12 * field.rp
                        rotation: (1.0 - field.rp) * 12
                        visible: opacity > 0.01
                    }
                }
            }
        }
    }
}
