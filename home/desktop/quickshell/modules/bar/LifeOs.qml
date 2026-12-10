import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../../theme"
import "../../widgets"

// Life OS button. Same script as SUPER+SHIFT+L: shows/hides the app's own
// special workspace and starts the app first if it is not running. The mark
// is the sparkles glyph from the app's icon, without its dark tile.
Item {
    id: root
    implicitWidth: 28
    implicitHeight: 28

    // Identify by the Wayland toplevel's appId, like the WhatsApp button.
    readonly property bool running: Hyprland.toplevels.values.some(t => t.wayland?.appId === "life-os")

    Component.onCompleted: Hyprland.refreshToplevels()
    Timer { interval: 30000; running: true; repeat: true; onTriggered: Hyprland.refreshToplevels() }

    Process { id: toggle; command: ["/home/alex/Programming/nixos-config/home/desktop/hyprland/toggle-app.sh", "life-os", "life-os"] }

    BarButton {
        id: btn
        anchors.fill: parent
        icon: ""                       // glyph replaced by the logo below
        iconColor: root.running ? Theme.c.onyx : Theme.c.graphite
        tooltip: root.running ? "Life OS" : "Life OS: not running"
        onClicked: toggle.running = true
    }

    Image {
        anchors.centerIn: btn
        anchors.alignWhenCentered: false   // odd size: do not round to a whole pixel
        width: 17
        height: 17
        sourceSize: Qt.size(34, 34)   // only scales down: the svg needs a large width/height or it blurs
        source: "data:image/svg+xml;utf8," + encodeURIComponent(
            `<svg xmlns="http://www.w3.org/2000/svg" width="960" height="960" viewBox="0 0 24 24" fill="none" stroke="${btn.iconColor.toString()}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M11.017 2.814a1 1 0 0 1 1.966 0l1.051 5.558a2 2 0 0 0 1.594 1.594l5.558 1.051a1 1 0 0 1 0 1.966l-5.558 1.051a2 2 0 0 0-1.594 1.594l-1.051 5.558a1 1 0 0 1-1.966 0l-1.051-5.558a2 2 0 0 0-1.594-1.594l-5.558-1.051a1 1 0 0 1 0-1.966l5.558-1.051a2 2 0 0 0 1.594-1.594z"/><path d="M20 2v4M22 4h-4"/><circle cx="4" cy="20" r="2"/></svg>`)
        smooth: true
        mipmap: true
    }
}
