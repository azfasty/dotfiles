pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string lockCmd: Quickshell.env("HOME") + "/.config/quickshell/lock/activate.sh"
    readonly property var actions: [
        { id: "lock",     label: "Lock", icon: "lock",    fade: false, cmd: ["bash", lockCmd] },
        { id: "suspend",  label: "Sleep",      icon: "moon",    fade: false, cmd: ["systemctl", "suspend"] },
        { id: "logout",   label: "Quit",     icon: "logout",  fade: true,  cmd: ["bash", "-c", "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"] },
        { id: "reboot",   label: "Restart",  icon: "restart", fade: true,  cmd: ["systemctl", "reboot"] },
        { id: "poweroff", label: "Shut down",    icon: "power",   fade: true,  cmd: ["systemctl", "poweroff"] }
    ]
    function find(id) { for (const x of actions) if (x.id === id) return x; return null }
    function run(id) { const x = find(id); if (x) Quickshell.execDetached(x.cmd) }
    function lock() { run("lock") }
}
