import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import "../../theme"
import "../../widgets"

// Workspace pills in their own auto-hide panel: bottom edge, just right of
// the sidebar. Same reveal logic as the sidebar, sliding up.
PanelWindow {
    id: root

    property bool revealed: false
    readonly property int hideDelay: 150
    readonly property int triggerHeight: 6
    readonly property int pad: 8

    anchors { bottom: true; left: true }
    margins.left: 60                          // sidebar width + gap
    implicitWidth: pills.implicitWidth + 2 * pad
    implicitHeight: col.implicitHeight + 2 * pad
    exclusiveZone: 0
    aboveWindows: true
    WlrLayershell.layer: WlrLayer.Overlay   // above fullscreen windows too
    color: "transparent"

    mask: Region { item: root.revealed ? surface : trigger }

    TapGuard { id: guard; anchors.fill: parent }   // taps leave sticky hover; see widgets/TapGuard.qml

    Item {
        id: trigger; x: 0; y: parent.height - root.triggerHeight; width: parent.width; height: root.triggerHeight
        HoverHandler { id: triggerHover; onPointChanged: guard.moved() }
    }

    readonly property bool wantVisible: (triggerHover.hovered || surfaceHover.hovered) && guard.trusted
    onWantVisibleChanged: {
        if (wantVisible) { hideTimer.stop(); revealed = true; }
        else hideTimer.restart();
    }
    Timer { id: hideTimer; interval: root.hideDelay; onTriggered: root.revealed = false }

    Rectangle {
        id: surface
        width: root.width
        height: root.height + 1                 // bottom border hangs off-screen
        y: root.revealed ? 0 : height
        Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        color: Theme.glass(Theme.c.linen)
        border.width: 1
        border.color: Theme.glassRim
        topLeftRadius: 22
        topRightRadius: 22

        HoverHandler { id: surfaceHover; onPointChanged: guard.moved() }
        Column {
            id: col
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            spacing: 6

            // Magic (scratch) workspace, through special-stack.sh like SUPER+S,
            // so other special workspaces underneath survive.
            Rectangle {
                id: magic
                property bool shown: false
                readonly property bool hovered: magicMouse.containsMouse
                width: pills.implicitWidth
                height: 28
                radius: 8
                color: shown ? Theme.c.onyx : hovered ? Theme.c.sand : Theme.c.linen
                border.width: shown ? 0 : 1
                border.color: hovered ? Theme.c.cement : Theme.c.pebble
                Behavior on color        { ColorAnimation { duration: 200 } }
                Behavior on border.color { ColorAnimation { duration: 200 } }

                Connections {
                    target: Hyprland
                    function onRawEvent(event) {
                        if (event.name === "activespecial")
                            magic.shown = event.data.startsWith("special:magic,");
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "\udb83\ude4d"             // nf-md-layers_plus (U+F0E4D): "extra"
                    color: magic.shown ? Theme.c.ivory : magic.hovered ? Theme.c.onyx : Theme.c.charcoal
                    Behavior on color { ColorAnimation { duration: 200 } }
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 2
                }

                Process { id: toggleMagic; command: ["/home/alex/Programming/nixos-config/home/desktop/hyprland/special-stack.sh", "magic"] }
                MouseArea {
                    id: magicMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: toggleMagic.running = true
                }
            }

            Workspaces { id: pills }
        }
    }
}
