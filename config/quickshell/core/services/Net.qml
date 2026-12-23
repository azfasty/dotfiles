pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: n
    property int users: 0
    property string type: ""
    property string name: ""
    property int signal: 0
    property bool btOn: false
    property int btConnected: 0
    readonly property bool online: type !== ""

    function refresh() { if (!proc.running) proc.running = true }
    Process {
        id: proc
        command: ["bash", "-c", `
nmcli -t -f TYPE,STATE,CONNECTION device 2>/dev/null | awk -F: '$2=="connected"{print "dev\\t"$1"\\t"$3; exit}'
nmcli -t -f IN-USE,SIGNAL device wifi list --rescan no 2>/dev/null | awk -F: '$1=="*"{print "sig\\t"$2; exit}'
if command -v bluetoothctl >/dev/null; then
  bluetoothctl show 2>/dev/null | awk '/Powered:/{print "bt\\t"$2}'
  printf 'btc\\t%s\\n' "$(bluetoothctl devices Connected 2>/dev/null | wc -l)"
fi`]
        stdout: StdioCollector {
            onStreamFinished: {
                let t = "", nm = "", sg = 0, bo = false, bc = 0
                text.split("\n").forEach(l => {
                    const p = l.split("\t")
                    if (p[0] === "dev") { t = p[1] === "802-11-wireless" || p[1] === "wifi" ? "wifi" : "ethernet"; nm = p[2] }
                    else if (p[0] === "sig") sg = parseInt(p[1]) || 0
                    else if (p[0] === "bt") bo = p[1] === "yes"
                    else if (p[0] === "btc") bc = parseInt(p[1]) || 0
                })
                n.type = t; n.name = nm; n.signal = sg; n.btOn = bo; n.btConnected = bc
            }
        }
    }
    Timer { interval: 10000; repeat: true; triggeredOnStart: true; running: n.users > 0; onTriggered: n.refresh() }
}
