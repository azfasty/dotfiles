import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property bool shown: false
    property real slide: 8
    signal back()
    signal closeIsland()

    readonly property bool typing: askSsid !== ""

    readonly property string dir: decodeURIComponent(Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, ""))
    readonly property color blue: "#0a84ff"
    readonly property color danger: "#ff453a"

    opacity: 0
    scale: 0.95
    visible: opacity > 0.01
    transformOrigin: Item.Top
    transform: Translate { id: tr; y: root.slide }

    states: State {
        name: "on"
        when: root.shown
        PropertyChanges { target: root; opacity: 1; scale: 1 }
        PropertyChanges { target: tr; y: 0 }
    }
    transitions: [
        Transition {
            to: "on"
            SequentialAnimation {
                PauseAnimation { duration: 140 }
                ParallelAnimation {
                    NumberAnimation { target: root; property: "opacity"; duration: 240 }
                    NumberAnimation { target: root; property: "scale"; duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.1 }
                    NumberAnimation { target: tr; property: "y"; duration: 380; easing.type: Easing.OutCubic }
                }
            }
        },
        Transition {
            from: "on"
            ParallelAnimation {
                NumberAnimation { target: root; property: "opacity"; duration: 90 }
                NumberAnimation { target: root; property: "scale"; duration: 140 }
                NumberAnimation { target: tr; property: "y"; duration: 140 }
            }
        }
    ]

    property int tab: 0

    readonly property string riceSh: Quickshell.env("HOME") + "/.config/hypr/scripts/rice.sh"
    property var rice: ({})
    property var clips: []

    property string wifiStatus: "loading"
    property bool wifiOn: false
    property var wifiList: []
    property string wifiActive: ""

    property string btStatus: "loading"
    property bool btOn: false
    property var btList: []
    property int btConnected: 0

    property string busyKey: ""
    property string errorKey: ""
    property string askSsid: ""

    readonly property bool scanning: tab === 0 ? wifiRescan.running : btScan.running

    function lvl(s) { return s >= 67 ? 3 : s >= 34 ? 2 : s > 0 ? 1 : 0 }

    function parseWifi(text) {
        var lines = text.split("\n")
        var st = "ok", on = false, saved = {}, aps = {}, active = ""
        for (var i = 0; i < lines.length; i++) {
            if (lines[i] === "") continue
            var p = lines[i].split("\t")
            if (p[0] === "nonm") st = "nonm"
            else if (p[0] === "nodev") st = "nodev"
            else if (p[0] === "radio") on = (p[1] === "enabled")
            else if (p[0] === "saved") saved[p[1]] = true
            else if (p[0] === "ap") {
                var inuse = p[1] === "*"
                var sig = parseInt(p[2]) || 0
                var sec = (p[3] || "").trim()
                var ssid = p[4]
                var cur = aps[ssid]
                if (!cur) aps[ssid] = { ssid: ssid, signal: sig, secure: sec !== "" && sec !== "--", active: inuse }
                else {
                    if (sig > cur.signal) cur.signal = sig
                    if (inuse) cur.active = true
                }
            }
        }
        var out = []
        for (var k in aps) {
            aps[k].saved = !!saved[k]
            if (aps[k].active) active = k
            out.push(aps[k])
        }
        out.sort(function (a, b) {
            if (a.active !== b.active) return a.active ? -1 : 1
            if (a.saved !== b.saved) return a.saved ? -1 : 1
            return b.signal - a.signal
        })
        wifiStatus = st
        if (busyKey !== "wifi-power") wifiOn = on
        wifiList = out
        wifiActive = active
    }

    function parseBt(text) {
        var lines = text.split("\n")
        var st = "ok", on = false, devs = [], conn = 0
        for (var i = 0; i < lines.length; i++) {
            if (lines[i] === "") continue
            var p = lines[i].split("\t")
            if (p[0] === "nobt") st = "nobt"
            else if (p[0] === "noadapter") st = "noadapter"
            else if (p[0] === "power") on = (p[1] === "on")
            else if (p[0] === "dev") {
                var c = p[4] === "yes"
                if (c) conn++
                devs.push({ addr: p[1], name: p[2], paired: p[3] === "yes", connected: c, battery: parseInt(p[5]) })
            }
        }
        devs.sort(function (a, b) {
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            if (a.paired !== b.paired) return a.paired ? -1 : 1
            return a.name.localeCompare(b.name)
        })
        btStatus = st
        if (busyKey !== "bt-power") btOn = on
        btList = devs
        btConnected = conn
    }

    Process {
        id: wifiListProc
        command: ["bash", root.dir + "/net-scan.sh"]
        stdout: StdioCollector { onStreamFinished: root.parseWifi(text) }
    }
    Process {
        id: btListProc
        command: ["bash", root.dir + "/bt-list.sh"]
        stdout: StdioCollector { onStreamFinished: root.parseBt(text) }
    }
    Process {
        id: wifiRescan
        command: ["bash", root.dir + "/net-action.sh", "wifi-rescan"]
        onExited: delayedRefresh.restart()
    }
    Process {
        id: btScan
        command: ["bash", root.dir + "/net-action.sh", "bt-scan"]
        onExited: root.refresh()
    }
    Process {
        id: actProc
        onExited: (code, status) => {
            var k = root.busyKey
            root.busyKey = ""
            if (code !== 0) {
                root.errorKey = k
                errTimer.restart()
            }
            root.refresh()
            delayedRefresh.restart()
        }
    }

    Process {
        id: riceGet
        command: ["bash", root.riceSh, "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                var r = {}
                text.split("\n").forEach(l => {
                    var i = l.indexOf("=")
                    if (i > 0) r[l.slice(0, i)] = l.slice(i + 1)
                })
                root.rice = r
            }
        }
    }
    Process {
        id: clipGet
        command: ["bash", root.riceSh, "clip-list", "12"]
        stdout: StdioCollector {
            onStreamFinished: {
                var out = []
                text.split("\n").forEach(l => {
                    var i = l.indexOf("\t")
                    if (i <= 0) return
                    var t = l.slice(i + 1).trim()
                    var img = /^\[\[ binary data/.test(t)
                    out.push({ id: l.slice(0, i), text: img ? "Image" : t.replace(/\s+/g, " "), image: img })
                })
                root.clips = out
            }
        }
    }
    Timer { id: riceAgain; interval: 1800; onTriggered: root.loadRice() }
    Timer { id: clipAgain; interval: 300; onTriggered: root.loadClips() }
    Timer { id: copiedReset; interval: 900; onTriggered: { ricePane.copiedId = ""; root.closeIsland() } }

    function loadRice() { if (!riceGet.running) riceGet.running = true }
    function loadClips() { if (!clipGet.running) clipGet.running = true }

    function riceSet(k, v) {
        var r = Object.assign({}, rice)
        r[k] = v
        rice = r
        Quickshell.execDetached(["bash", riceSh, "set", k, v])
        riceAgain.restart()
    }

    function riceAction(name, arg) {
        if (name === "pick") {
            closeIsland()
            Quickshell.execDetached(["bash", riceSh, "pick"])
        } else if (name === "shot") {
            closeIsland()
            Quickshell.execDetached(["bash", "-c", "sleep 0.4; exec \"$HOME/.config/hypr/scripts/screenshot.sh\""])
        } else if (name === "lock") {
            closeIsland()
            Quickshell.execDetached(["bash", Quickshell.env("HOME") + "/.config/quickshell/lock/activate.sh"])
        } else if (name === "clip-copy") {
            ricePane.copiedId = arg
            Quickshell.execDetached(["bash", riceSh, "clip-copy", arg])
            copiedReset.restart()
        } else if (name === "clip-wipe") {
            clips = []
            Quickshell.execDetached(["bash", riceSh, "clip-wipe"])
            clipAgain.restart()
        }
    }

    Timer { id: errTimer; interval: 3500; onTriggered: root.errorKey = "" }
    Timer { id: delayedRefresh; interval: 2200; onTriggered: root.refresh() }
    Timer {
        interval: 3000; repeat: true
        running: root.shown
        onTriggered: root.refresh()
    }

    function refresh() {
        if (tab === 0) { if (!wifiListProc.running) wifiListProc.running = true }
        else if (tab === 1) { if (!btListProc.running) btListProc.running = true }
        else { loadRice(); if (tab === 3) loadClips() }
    }

    function scan() {
        if (tab === 0) { if (!wifiRescan.running) wifiRescan.running = true }
        else if (tab === 1 && btOn) { if (!btScan.running) btScan.running = true }
    }

    function setTab(i) {
        if (tab === i) return
        askSsid = ""
        tab = i
        refresh()
        scan()
    }

    onShownChanged: {
        if (shown) {
            askSsid = ""
            errorKey = ""
            refresh()
            scan()
        } else {
            askSsid = ""
        }
    }

    function run(key, args) {
        if (actProc.running) return
        busyKey = key
        errorKey = ""
        actProc.command = ["bash", dir + "/net-action.sh"].concat(args)
        actProc.running = true
    }

    function setWifi(on) { wifiOn = on; run("wifi-power", ["wifi-power", on ? "on" : "off"]) }
    function setBt(on)   { btOn = on;   run("bt-power",   ["bt-power",   on ? "on" : "off"]) }

    function clickWifi(ap) {
        if (busyKey !== "") return
        var key = "wifi:" + ap.ssid
        if (ap.active) run(key, ["wifi-disconnect"])
        else if (ap.saved) run(key, ["wifi-up", ap.ssid])
        else if (!ap.secure) run(key, ["wifi-connect", ap.ssid])
        else askSsid = (askSsid === ap.ssid) ? "" : ap.ssid
    }

    function joinWifi(ssid, pw) {
        if (pw === "" || busyKey !== "") return
        askSsid = ""
        run("wifi:" + ssid, ["wifi-connect", ssid, pw])
    }

    function clickBt(d) {
        if (busyKey !== "") return
        if (d.connected) run("bt:" + d.addr, ["bt-disconnect", d.addr])
        else run("bt:" + d.addr, ["bt-connect", d.addr])
    }

    Rectangle {
        id: backBtn
        x: 22; y: 18; width: 34; height: 34; radius: 17
        color: backMa.pressed ? "#40ffffff" : backMa.containsMouse ? "#26ffffff" : "#1affffff"
        scale: backMa.pressed ? 0.88 : 1.0
        Behavior on color { ColorAnimation { duration: 130 } }
        Behavior on scale { NumberAnimation { duration: 110 } }
        NetIcon { anchors.centerIn: parent; anchors.horizontalCenterOffset: -1; name: "back"; size: 18 }
        MouseArea {
            id: backMa
            anchors.fill: parent; hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.back()
        }
    }

    Rectangle {
        id: tabs
        x: (600 - width) / 2; y: 18; width: 4 * 104 + 4; height: 34; radius: 17
        color: "#14ffffff"

        Rectangle {
            y: 2; width: 104; height: 30; radius: 15
            x: 2 + root.tab * 104
            color: "#2effffff"
            Behavior on x { SpringAnimation { spring: 6; damping: 0.5; epsilon: 0.1 } }
        }
        Row {
            x: 2; height: parent.height
            Repeater {
                model: ["Wi-Fi", "Bluetooth", "Appearance", "System"]
                delegate: Item {
                    required property string modelData
                    required property int index
                    width: 104; height: 34
                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        color: root.tab === index ? "white" : "#99ffffff"
                        font.pixelSize: 13; font.weight: Font.Medium
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.setTab(index)
                    }
                }
            }
        }
    }

    Rectangle {
        x: 600 - 22 - 34; y: 18; width: 34; height: 34; radius: 17
        color: scanMa.pressed ? "#40ffffff" : scanMa.containsMouse ? "#26ffffff" : "#1affffff"
        scale: scanMa.pressed ? 0.88 : 1.0
        opacity: root.tab >= 2 ? 0 : (root.tab === 1 && !root.btOn) ? 0.4 : 1.0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Behavior on color { ColorAnimation { duration: 130 } }
        Behavior on scale { NumberAnimation { duration: 110 } }
        NetIcon { anchors.centerIn: parent; name: "refresh"; size: 18; spinning: root.scanning }
        MouseArea {
            id: scanMa
            anchors.fill: parent; hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.refresh(); root.scan() }
        }
    }

    Rectangle {
        id: card
        x: 22; y: 68; width: 556; height: 62; radius: 20
        color: "#12ffffff"
        opacity: root.tab < 2 ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        readonly property bool wifi: root.tab === 0
        readonly property bool ok: wifi ? root.wifiStatus === "ok" : root.btStatus === "ok"
        readonly property bool on: wifi ? root.wifiOn : root.btOn

        Rectangle {
            id: badge
            x: 14; anchors.verticalCenter: parent.verticalCenter
            width: 38; height: 38; radius: 19
            color: (card.ok && card.on) ? root.blue : "#2c2c2e"
            Behavior on color { ColorAnimation { duration: 200 } }
            NetIcon {
                anchors.centerIn: parent
                name: card.wifi ? "wifi" : "bluetooth"
                size: 22
                level: 3
                color: (card.ok && card.on) ? "white" : "#8e8e93"
            }
        }

        Text {
            x: 64; y: 11
            text: card.wifi ? "Wi-Fi" : "Bluetooth"
            color: "white"; font.pixelSize: 16; font.weight: Font.DemiBold
        }
        Text {
            x: 64; y: 33; width: 400
            elide: Text.ElideRight
            color: "#99ffffff"; font.pixelSize: 12
            text: {
                if (card.wifi) {
                    if (root.wifiStatus === "loading") return "Loading…"
                    if (root.wifiStatus === "nonm") return "NetworkManager not found (nmcli)"
                    if (root.wifiStatus === "nodev") return "No Wi-Fi card found"
                    if (!root.wifiOn) return "Off"
                    return root.wifiActive !== "" ? "Connected to " + root.wifiActive : "Not connected"
                }
                if (root.btStatus === "loading") return "Loading…"
                if (root.btStatus === "nobt") return "bluetoothctl not found"
                if (root.btStatus === "noadapter") return "No Bluetooth adapter found"
                if (!root.btOn) return "Off"
                return root.btConnected > 0
                    ? root.btConnected + (root.btConnected > 1 ? " devices connected" : " device connected")
                    : "On"
            }
        }

        NetSwitch {
            x: parent.width - width - 16
            anchors.verticalCenter: parent.verticalCenter
            visible: card.ok
            enabled: root.busyKey !== "wifi-power" && root.busyKey !== "bt-power"
            checked: card.on
            onToggled: v => card.wifi ? root.setWifi(v) : root.setBt(v)
        }
    }

    Item {
        id: listArea
        x: 22; y: 142; width: 556; height: 480 - 142 - 16
        opacity: root.tab < 2 ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        Text {
            anchors.centerIn: parent
            width: parent.width - 40
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: "#66ffffff"; font.pixelSize: 13
            visible: text !== ""
            text: {
                if (root.tab === 0) {
                    if (root.wifiStatus !== "ok") return ""
                    if (!root.wifiOn) return "Turn on Wi-Fi to see networks"
                    if (root.wifiList.length === 0) return "Scanning for networks…"
                    return ""
                }
                if (root.btStatus !== "ok") return ""
                if (!root.btOn) return "Turn on Bluetooth to see devices"
                if (root.btList.length === 0) return root.scanning ? "Scanning for devices…" : "No devices. Put your device in pairing mode, then hit refresh."
                return ""
            }
        }

        ListView {
            id: wifiView
            anchors.fill: parent
            visible: root.tab === 0 && root.wifiOn
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.wifiList
            delegate: Item {
                id: wd
                required property var modelData
                readonly property bool asking: root.askSsid === modelData.ssid
                readonly property bool busy: root.busyKey === "wifi:" + modelData.ssid
                readonly property bool failed: root.errorKey === "wifi:" + modelData.ssid

                width: ListView.view.width
                height: (asking ? 118 : 54) + 6
                Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 6
                    radius: 16
                    color: rowMa.containsMouse || wd.asking ? "#1cffffff" : "#0fffffff"
                    Behavior on color { ColorAnimation { duration: 120 } }
                    clip: true

                    NetIcon {
                        x: 16; y: 16; size: 22
                        name: "wifi"
                        level: root.lvl(wd.modelData.signal)
                    }
                    Text {
                        x: 52; y: 8; width: parent.width - 52 - 70
                        text: wd.modelData.ssid
                        color: "white"; font.pixelSize: 15; font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        x: 52; y: 28; width: parent.width - 52 - 70
                        color: wd.failed ? root.danger : "#99ffffff"
                        font.pixelSize: 12
                        text: wd.busy ? "Connecting…"
                            : wd.failed ? "Connection failed"
                            : wd.modelData.active ? "Connected"
                            : wd.modelData.saved ? "Saved"
                            : wd.modelData.secure ? "Secured" : "Open"
                    }
                    NetIcon {
                        visible: wd.modelData.secure && !wd.modelData.active && !wd.busy
                        x: parent.width - 14 - 16; y: 17; size: 16
                        name: "lock"; color: "#8e8e93"
                    }
                    NetIcon {
                        visible: wd.modelData.active && !wd.busy
                        x: parent.width - 14 - 20; y: 15; size: 20
                        name: "check"; color: root.blue
                    }
                    NetIcon {
                        visible: wd.busy
                        x: parent.width - 14 - 20; y: 15; size: 20
                        name: "spinner"; spinning: wd.busy; color: "white"
                    }

                    MouseArea {
                        id: rowMa
                        x: 0; y: 0; width: parent.width; height: 54
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.clickWifi(wd.modelData)
                    }

                    Rectangle {
                        x: 14; y: 60; height: 40; radius: 20
                        width: parent.width - 28 - 96
                        color: "#1affffff"
                        opacity: wd.asking ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 160 } }
                        TextInput {
                            id: pw
                            anchors.fill: parent
                            anchors.leftMargin: 16; anchors.rightMargin: 16
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: TextInput.Password
                            passwordCharacter: "•"
                            color: "white"; font.pixelSize: 14
                            selectionColor: root.blue
                            clip: true
                            enabled: wd.asking
                            onAccepted: root.joinWifi(wd.modelData.ssid, text)
                            Keys.onEscapePressed: root.askSsid = ""
                            Connections {
                                target: wd
                                function onAskingChanged() {
                                    if (wd.asking) { pw.text = ""; pw.forceActiveFocus() }
                                }
                            }
                            Text {
                                anchors.fill: parent
                                verticalAlignment: Text.AlignVCenter
                                visible: pw.text === ""
                                text: "Password"
                                color: "#66ffffff"; font.pixelSize: 14
                            }
                        }
                    }
                    Rectangle {
                        x: parent.width - 14 - 84; y: 60; width: 84; height: 40; radius: 20
                        color: joinMa.pressed ? "#0869c9" : root.blue
                        opacity: wd.asking ? (pw.text === "" ? 0.5 : 1) : 0
                        Behavior on opacity { NumberAnimation { duration: 160 } }
                        Text {
                            anchors.centerIn: parent
                            text: "Join"
                            color: "white"; font.pixelSize: 13; font.weight: Font.DemiBold
                        }
                        MouseArea {
                            id: joinMa
                            anchors.fill: parent
                            enabled: wd.asking
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.joinWifi(wd.modelData.ssid, pw.text)
                        }
                    }
                }
            }
        }

        ListView {
            id: btView
            anchors.fill: parent
            visible: root.tab === 1 && root.btOn && root.btStatus === "ok"
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.btList
            delegate: Item {
                id: bd
                required property var modelData
                readonly property bool busy: root.busyKey === "bt:" + modelData.addr
                readonly property bool failed: root.errorKey === "bt:" + modelData.addr

                width: ListView.view.width
                height: 54 + 6

                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 6
                    radius: 16
                    color: btMa.containsMouse ? "#1cffffff" : "#0fffffff"
                    Behavior on color { ColorAnimation { duration: 120 } }

                    NetIcon {
                        x: 16; y: 16; size: 22
                        name: "bluetooth"
                        color: bd.modelData.connected ? root.blue : "white"
                    }
                    Text {
                        x: 52; y: 8; width: parent.width - 52 - 60
                        text: bd.modelData.name
                        color: "white"; font.pixelSize: 15; font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        x: 52; y: 28; width: parent.width - 52 - 60
                        color: bd.failed ? root.danger : "#99ffffff"
                        font.pixelSize: 12
                        text: bd.busy ? (bd.modelData.paired ? "Connecting…" : "Pairing…")
                            : bd.failed ? "Connection failed"
                            : bd.modelData.connected
                                ? "Connected" + (bd.modelData.battery >= 0 ? " · " + bd.modelData.battery + " %" : "")
                            : bd.modelData.paired ? "Paired" : "Available"
                    }
                    NetIcon {
                        visible: bd.modelData.connected && !bd.busy
                        x: parent.width - 14 - 20; y: 15; size: 20
                        name: "check"; color: root.blue
                    }
                    NetIcon {
                        visible: bd.busy
                        x: parent.width - 14 - 20; y: 15; size: 20
                        name: "spinner"; spinning: bd.busy; color: "white"
                    }
                    MouseArea {
                        id: btMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.clickBt(bd.modelData)
                    }
                }
            }
        }
    }

    RicePane {
        id: ricePane
        x: 22; y: 68; width: 556; height: 480 - 68 - 10
        page: root.tab === 3 ? "system" : "look"
        rice: root.rice
        clips: root.clips
        onSetting: (k, v) => root.riceSet(k, v)
        onAction: (n, a) => root.riceAction(n, a)

        opacity: root.tab >= 2 ? 1 : 0
        visible: opacity > 0.01
        transform: Translate { y: root.tab >= 2 ? 0 : 10; Behavior on y { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } } }
        Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    }
}
