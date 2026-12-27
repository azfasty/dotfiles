import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

ShellRoot {
    id: root

    readonly property string avatarOverride: ""
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property real dim: 0.08
    readonly property int idleSeconds: 15


    readonly property string userName: Quickshell.env("USER") || "user"

    property color accent: "#c4b5fd"
    Behavior on accent { ColorAnimation { duration: 600 } }
    FileView {
        path: Quickshell.env("HOME") + "/.cache/rice/palette"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const c = text().trim().split(/\s+/)[0] || ""
            if (/^[0-9a-f]{6}$/i.test(c)) root.accent = "#" + c
        }
    }

    property string password: ""
    property bool failed: false
    property bool busy: false
    property bool active: false
    property bool powerOpen: false

    property bool unlocking: false
    property bool leaving: false
    property var pendingCmd: []
    readonly property bool fading: unlocking || leaving
    property real reveal: 0

    function wake() {
        active = true
        idleTimer.restart()
    }
    function edit(t) {
        password = t
        failed = false
        wake()
    }
    function cancel() {
        if (powerOpen) powerOpen = false
        else { password = ""; active = false }
    }
    function togglePower() { powerOpen = !powerOpen; wake() }
    function closePower() { powerOpen = false }

    function tryUnlock() {
        if (password === "" || busy) return
        failed = false
        busy = true
        pam.start()
    }

    function runPower(cmd, fade) {
        if (!fade) { Quickshell.execDetached(cmd); return }
        pendingCmd = cmd
        powerOpen = false
        leaving = true
        leaveTimer.restart()
        leaveReset.restart()
    }

    Timer { id: leaveTimer; interval: 1250; onTriggered: Quickshell.execDetached(root.pendingCmd) }

    Timer { id: leaveReset; interval: 7000; onTriggered: root.leaving = false }

    Timer {
        id: idleTimer
        interval: root.idleSeconds * 1000
        onTriggered: if (root.password === "" && !root.busy && !root.powerOpen) root.active = false
    }

    property string detectedAvatar: ""
    readonly property string avatarSource: avatarOverride !== "" ? "file://" + avatarOverride
        : detectedAvatar !== "" ? detectedAvatar
        : "file://" + Quickshell.env("HOME") + "/.face"

    Process {
        running: root.avatarOverride === ""
        command: ["bash", "-c", `
for f in "$1"/avatar.*; do
    case "\${f,,}" in
        *.png|*.jpg|*.jpeg|*.webp) [ -f "$f" ] && { printf '%s' "$f"; exit 0; } ;;
    esac
done
`, "_", Quickshell.shellDir]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim()
                if (p !== "") root.detectedAvatar = "file://" + p
            }
        }
    }

    PamContext {
        id: pam
        configDirectory: "pam"
        config: "password.conf"
        onPamMessage: if (responseRequired) respond(root.password)
        onCompleted: result => {
            root.busy = false
            root.password = ""
            if (result === PamResult.Success) {
                root.powerOpen = false
                root.unlocking = true
                unlockTimer.start()
            } else {
                root.failed = true
            }
        }
    }

    Timer {
        id: unlockTimer
        interval: 600
        onTriggered: { lock.locked = false; revealAnim.start() }
    }
    NumberAnimation {
        id: revealAnim
        target: root; property: "reveal"
        from: 0.1; to: 1; duration: 950
        easing.type: Easing.OutSine
        onFinished: {
            root.unlocking = false
            root.active = false
            root.password = ""

            Qt.quit()
        }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            visible: root.unlocking
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "lock-reveal"
            mask: Region {}
            Item {
                id: cover
                anchors.fill: parent
                LiveWallpaper { id: still; anchors.fill: parent; visible: !isVideo }
                Rectangle { anchors.fill: parent; color: "black"; opacity: still.isVideo ? 1 : 0.08 }
            }
            Item { id: hole; anchors.fill: parent }
            ShaderEffect {
                anchors.fill: parent
                property var before: ShaderEffectSource { sourceItem: cover; hideSource: true }
                property var after: ShaderEffectSource { sourceItem: hole; hideSource: true }
                property real progress: root.reveal
                property real aspect: width / Math.max(1, height)
                property vector2d origin: Qt.vector2d(0.5, 0.42)
                fragmentShader: Qt.resolvedUrl("drop.frag.qsb")
            }
        }
    }

    IpcHandler {
        target: "lock"
        function activate(): void {
            if (lock.locked) return
            revealAnim.stop()
            root.password = ""
            root.failed = false
            root.busy = false
            root.active = false
            root.powerOpen = false
            root.unlocking = false
            root.leaving = false
            root.reveal = 0
            lock.locked = true
        }
    }

    WlSessionLock {
        id: lock
        locked: false
        WlSessionLockSurface {
            color: "#05070f"
            LockScene { anchors.fill: parent; ctl: root }
        }
    }
}
