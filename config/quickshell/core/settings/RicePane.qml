import QtQuick
import qs.core.services

Item {
    id: pane

    property string page: "look"
    property var rice: ({})
    property var clips: []
    property string copiedId: ""
    signal setting(string key, string value)
    signal action(string name, string arg)

    function v(k) { return rice[k] !== undefined ? String(rice[k]) : "" }
    function isOn(k) { return rice[k] === "1" }
    function has(t) { return rice["has_" + t] !== "0" }
    readonly property color accent: rice.accent || "#0a84ff"

    component Card: Column {
        id: card
        property string title: ""
        default property alias rows: box.data
        width: parent ? parent.width : 0
        spacing: 7
        Text {
            x: 8
            text: card.title.toUpperCase()
            color: "#66ffffff"
            font.pixelSize: 11; font.weight: Font.DemiBold; font.letterSpacing: 1.2
        }
        Rectangle {
            width: card.width; height: box.height + 8; radius: 18
            color: "#10ffffff"
            Column { id: box; y: 4; width: parent.width }
        }
    }

    component Row_: Item {
        id: row
        property string title: ""
        property string sub: ""
        property bool available: true
        property string missing: "Not installed"
        default property alias control: slot.data
        width: parent ? parent.width : 0
        height: 52
        Text {
            x: 16; y: row.sub !== "" || !row.available ? 9 : (row.height - implicitHeight) / 2
            text: row.title
            color: "white"; font.pixelSize: 14; font.weight: Font.DemiBold
        }
        Text {
            visible: row.sub !== "" || !row.available
            x: 16; y: 29; width: row.width - slot.width - 44
            elide: Text.ElideRight
            text: row.available ? row.sub : row.missing
            color: row.available ? "#80ffffff" : "#ff9f0a"
            font.pixelSize: 11
        }
        Item {
            id: slot
            anchors.right: parent.right; anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: childrenRect.width; height: childrenRect.height
            enabled: row.available
            opacity: row.available ? 1 : 0.4
        }
    }

    component Btn: Rectangle {
        id: btn
        property string label: ""
        property string hint: ""
        signal clicked()
        width: 166; height: 58; radius: 14
        color: bMa.pressed ? "#30ffffff" : bMa.containsMouse ? "#22ffffff" : "#14ffffff"
        scale: bMa.pressed ? 0.95 : 1.0
        opacity: enabled ? 1 : 0.4
        Behavior on color { ColorAnimation { duration: 130 } }
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        Text {
            x: 14; y: 11
            text: btn.label
            color: "white"; font.pixelSize: 13; font.weight: Font.DemiBold
        }
        Text {
            x: 14; y: 31
            text: btn.hint
            color: "#70ffffff"; font.pixelSize: 11
        }
        MouseArea {
            id: bMa
            anchors.fill: parent; hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    Flickable {
        id: flick
        anchors.fill: parent
        clip: true
        contentHeight: (pane.page === "look" ? look.height : sys.height) + 14
        boundsBehavior: Flickable.StopAtBounds
        flickDeceleration: 2200
        maximumFlickVelocity: 2600

        Column {
            id: look
            width: flick.width
            spacing: 16
            visible: pane.page === "look"

            Card {
                title: "Theme"
                Row_ {
                    title: "Mode"
                    sub: "GTK (Thunar…) and Qt apps"
                    RiceChips {
                        options: [{ v: "dark", t: "Dark" }, { v: "light", t: "Light" }]
                        itemWidth: 72
                        value: pane.v("theme")
                        onPicked: x => pane.setting("theme", x)
                    }
                }
                Row_ {
                    title: "Wallpaper colors"
                    sub: "Borders, terminal, app accent"
                    Row {
                        spacing: 12
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: -6
                            Repeater {
                                model: [pane.rice.accent || "#0a84ff", pane.rice.accent2 || "#5e5ce6"]
                                Rectangle {
                                    required property var modelData
                                    width: 22; height: 22; radius: 11
                                    color: modelData
                                    border.width: 2; border.color: "#1c1c1e"
                                    Behavior on color { ColorAnimation { duration: 500 } }
                                }
                            }
                        }
                        NetSwitch {
                            checked: pane.isOn("autocolor")
                            onToggled: x => pane.setting("autocolor", x ? "1" : "0")
                        }
                    }
                }
                Row_ {
                    title: "Wallpaper folder"
                    sub: "~/Pictures/Wallpapers  ·  images and videos"
                    Rectangle {
                        width: 82; height: 30; radius: 15
                        color: openMa.pressed ? "#40ffffff" : openMa.containsMouse ? "#30ffffff" : "#1cffffff"
                        Behavior on color { ColorAnimation { duration: 130 } }
                        Text { anchors.centerIn: parent; text: "Open"; color: "white"; font.pixelSize: 12; font.weight: Font.Medium }
                        MouseArea { id: openMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Walls.openFolder() }
                    }
                }
            }

            Card {
                title: "Icons and cursor"
                Row_ {
                    title: "Icons"
                    sub: pane.has("papirus") ? "Thunar, menus, apps" : "Papirus not installed"
                    RiceChips {
                        options: [{ v: "papirus", t: "Papirus" }, { v: "adwaita", t: "Adwaita" }]
                        itemWidth: 76
                        value: pane.v("icons")
                        onPicked: x => pane.setting("icons", x)
                    }
                }
                Row_ {
                    title: "Cursor"
                    sub: pane.has("bibata") ? "Bibata or Adwaita" : "Bibata not installed"
                    RiceChips {
                        options: [{ v: "classic", t: "Black" }, { v: "ice", t: "White" }, { v: "adwaita", t: "Adwaita" }]
                        itemWidth: 70
                        value: pane.v("cursor")
                        onPicked: x => pane.setting("cursor", x)
                    }
                }
            }

            Card {
                title: "Windows"
                Row_ {
                    title: "Animations"
                    RiceChips {
                        options: [{ v: "smooth", t: "Fluid" }, { v: "fast", t: "Fast" }, { v: "off", t: "None" }]
                        itemWidth: 72
                        value: pane.v("anim")
                        onPicked: x => pane.setting("anim", x)
                    }
                }
                Row_ {
                    title: "Rounding"
                    RiceChips {
                        options: [{ v: "0", t: "Square" }, { v: "8", t: "Light" }, { v: "12", t: "Soft" }, { v: "18", t: "Round" }]
                        value: pane.v("rounding")
                        onPicked: x => pane.setting("rounding", x)
                    }
                }
                Row_ {
                    title: "Spacing"
                    RiceChips {
                        options: [{ v: "compact", t: "Tight" }, { v: "normal", t: "Normal" }, { v: "wide", t: "Roomy" }]
                        itemWidth: 68
                        value: pane.v("gaps")
                        onPicked: x => pane.setting("gaps", x)
                    }
                }
                Row_ {
                    title: "Transparency"
                    sub: "Inactive windows"
                    RiceChips {
                        options: [{ v: "100", t: "None" }, { v: "95", t: "Light" }, { v: "88", t: "Strong" }]
                        itemWidth: 68
                        value: pane.v("transp")
                        onPicked: x => pane.setting("transp", x)
                    }
                }
                Row_ {
                    title: "Blur"
                    sub: "Behind transparent windows"
                    NetSwitch {
                        checked: pane.isOn("blur")
                        onToggled: x => pane.setting("blur", x ? "1" : "0")
                    }
                }
            }

            Card {
                title: "Desktop"
                Row_ {
                    title: "Widgets"
                    sub: "Clock, system info and visualizer, under windows"
                    NetSwitch {
                        checked: pane.isOn("widgets")
                        onToggled: x => pane.setting("widgets", x ? "1" : "0")
                    }
                }
            }
        }

        Column {
            id: sys
            width: flick.width
            spacing: 16
            visible: pane.page === "system"

            Card {
                title: "Sleep and lock"
                Row_ {
                    title: "Lock after"
                    available: pane.has("hypridle")
                    missing: "hypridle not installed"
                    RiceChips {
                        options: [{ v: "0", t: "Never" }, { v: "3", t: "3 min" }, { v: "5", t: "5 min" }, { v: "10", t: "10 min" }, { v: "15", t: "15 min" }]
                        itemWidth: 56
                        value: pane.v("idle_lock")
                        onPicked: x => pane.setting("idle_lock", x)
                    }
                }
                Row_ {
                    title: "Turn off screen"
                    available: pane.has("hypridle")
                    missing: "hypridle not installed"
                    RiceChips {
                        options: [{ v: "0", t: "Never" }, { v: "5", t: "5 min" }, { v: "10", t: "10 min" }, { v: "20", t: "20 min" }, { v: "30", t: "30 min" }]
                        itemWidth: 56
                        value: pane.v("idle_screen")
                        onPicked: x => pane.setting("idle_screen", x)
                    }
                }
                Row_ {
                    title: "Sleep"
                    available: pane.has("hypridle")
                    missing: "hypridle not installed"
                    RiceChips {
                        options: [{ v: "0", t: "Never" }, { v: "30", t: "30 min" }, { v: "60", t: "1 h" }, { v: "120", t: "2 h" }]
                        itemWidth: 60
                        value: pane.v("idle_sleep")
                        onPicked: x => pane.setting("idle_sleep", x)
                    }
                }
            }

            Card {
                title: "Tools"
                Item {
                    width: parent.width; height: 74
                    Row {
                        anchors.centerIn: parent
                        spacing: 9
                        Btn {
                            label: "Color picker"; hint: "Super + Shift + C"
                            enabled: pane.has("hyprpicker")
                            onClicked: pane.action("pick", "")
                        }
                        Btn {
                            label: "Capture"; hint: "Print Screen"
                            onClicked: pane.action("shot", "")
                        }
                        Btn {
                            label: "Lock"; hint: "Super + L"
                            onClicked: pane.action("lock", "")
                        }
                    }
                }
                Row_ {
                    title: "Annotate screenshots"
                    sub: "Open the screenshot in satty before saving"
                    available: pane.has("satty")
                    missing: "satty not installed"
                    NetSwitch {
                        checked: pane.isOn("shot_edit")
                        onToggled: x => pane.setting("shot_edit", x ? "1" : "0")
                    }
                }
            }

            Card {
                title: "Clipboard"
                Row_ {
                    title: "History"
                    sub: "Super + Shift + V to open it here"
                    available: pane.has("cliphist")
                    missing: "cliphist not installed"
                    Row {
                        spacing: 10
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 82; height: 30; radius: 15
                            visible: pane.clips.length > 0
                            color: wipeMa.pressed ? "#55ff453a" : wipeMa.containsMouse ? "#40ff453a" : "#26ff453a"
                            Behavior on color { ColorAnimation { duration: 130 } }
                            Text {
                                anchors.centerIn: parent
                                text: "Clear"; color: "#ff6961"
                                font.pixelSize: 12; font.weight: Font.Medium
                            }
                            MouseArea {
                                id: wipeMa
                                anchors.fill: parent; hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: pane.action("clip-wipe", "")
                            }
                        }
                        NetSwitch {
                            checked: pane.isOn("clipboard")
                            onToggled: x => pane.setting("clipboard", x ? "1" : "0")
                        }
                    }
                }
                Text {
                    visible: pane.clips.length === 0
                    width: parent.width; height: 40
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    text: pane.isOn("clipboard") ? "Nothing copied yet" : "History disabled"
                    color: "#55ffffff"; font.pixelSize: 12
                }
                Column {
                    x: 8; width: parent.width - 16
                    bottomPadding: 6
                    spacing: 2
                    Repeater {
                        model: pane.clips
                        delegate: Rectangle {
                            id: clip
                            required property var modelData
                            readonly property bool copied: pane.copiedId === modelData.id
                            width: parent.width; height: 36; radius: 11
                            color: clipMa.containsMouse ? "#1affffff" : "transparent"
                            Behavior on color { ColorAnimation { duration: 120 } }
                            Text {
                                x: 10; width: parent.width - 80
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight; maximumLineCount: 1
                                text: clip.modelData.text
                                color: clip.modelData.image ? "#99ffffff" : "#e6ffffff"
                                font.pixelSize: 13
                                font.italic: clip.modelData.image
                            }
                            Text {
                                anchors.right: parent.right; anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                text: clip.copied ? "Copied" : "Copy"
                                color: clip.copied ? pane.accent : "#66ffffff"
                                opacity: clip.copied || clipMa.containsMouse ? 1 : 0
                                font.pixelSize: 12; font.weight: Font.Medium
                                Behavior on opacity { NumberAnimation { duration: 140 } }
                            }
                            MouseArea {
                                id: clipMa
                                anchors.fill: parent; hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: pane.action("clip-copy", clip.modelData.id)
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width; height: 22
        visible: flick.contentHeight > flick.height && !flick.atYEnd
        gradient: Gradient {
            GradientStop { position: 0; color: "#00000000" }
            GradientStop { position: 1; color: "#70000000" }
        }
    }
}
