import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../widgets"

// Top-centre dashboard. Same auto-hide as the sidebar (see Bar.qml for the
// hover/mask reasoning), sliding down from the top edge.
PanelWindow {
    id: root

    property bool revealed: false
    property int currentTab: 0
    readonly property int hideDelay: 150
    readonly property int triggerHeight: 6

    anchors { top: true }           // top only: layer-shell centres it horizontally
    implicitWidth: 680
    implicitHeight: 470
    exclusiveZone: 0
    aboveWindows: true
    WlrLayershell.layer: WlrLayer.Overlay   // above fullscreen windows too
    color: "transparent"

    mask: Region { item: root.revealed ? surface : trigger }

    TapGuard { id: guard; anchors.fill: parent }   // taps leave sticky hover; see widgets/TapGuard.qml

    Item {
        id: trigger; x: 0; y: 0; width: parent.width; height: root.triggerHeight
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
        height: root.height + 1        // 1px past the top edge clips the rim
        y: root.revealed ? -1 : -height
        Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        color: Theme.glass(Theme.c.linen)
        border.width: 1
        border.color: Theme.glassRim
        bottomLeftRadius: 22
        bottomRightRadius: 22
        clip: true                 // content can never draw outside the panel

        HoverHandler { id: surfaceHover; onPointChanged: guard.moved() }

        // --- tab header ---------------------------------------------------
        RowLayout {
            id: tabs
            anchors { top: parent.top; left: parent.left; right: parent.right }
            anchors.topMargin: 14
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            spacing: 0

            Repeater {
                model: [
                    { label: "General", icon: "dashboard" },
                    { label: "Media",   icon: "queue_music" },
                    { label: "Performance", icon: "speed" },
                ]
                delegate: TabButton {
                    required property int index
                    required property var modelData
                    Layout.fillWidth: true
                    label: modelData.label
                    icon: modelData.icon
                    selected: root.currentTab === index
                    onClicked: root.currentTab = index
                }
            }
        }

        Rectangle {
            id: divider
            anchors { top: tabs.bottom; left: parent.left; right: parent.right }
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            height: 1
            color: Theme.c.silverBirch
        }

        // --- tab content ------------------------------------------------
        // tabs sit side by side as a strip that slides; no fading
        Item {
            id: tabHost
            anchors { top: divider.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
            anchors.margins: 16
            clip: true

            GeneralTab {
                width: parent.width; height: parent.height
                x: (0 - root.currentTab) * tabHost.width
                Behavior on x { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
            }
            MediaTab {
                width: parent.width; height: parent.height; active: root.revealed && root.currentTab === 1
                x: (1 - root.currentTab) * tabHost.width
                Behavior on x { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
            }
            // plain Item around the tab: PerformanceTab is a RowLayout and would
            // try to lay out the restart button as a fourth column
            Item {
                width: parent.width; height: parent.height
                x: (2 - root.currentTab) * tabHost.width
                Behavior on x { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

                PerformanceTab { anchors.fill: parent }

                // restart the whole shell; shown only while the bottom-left
                // corner is hovered. Detached and via Hyprland, so it outlives
                // the instance it kills.
                // The button is a CHILD of the corner: a HoverHandler on an
                // ancestor still sees the pointer over the button's MouseArea,
                // a sibling's does not (that toggled it on and off = flicker).
                Item {
                    id: restartCorner
                    anchors { left: parent.left; bottom: parent.bottom }
                    width: 64; height: 64
                    HoverHandler { id: perfHover }

                    BarButton {
                        anchors { left: parent.left; bottom: parent.bottom }
                        icon: "restart_alt"
                        tooltip: "Restart shell"
                        opacity: perfHover.hovered ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                        // the notification waits for the new instance: it is the notification server
                        onClicked: Quickshell.execDetached(["sh", "-c", "qs kill; sleep 0.5; hyprctl dispatch \'hl.dsp.exec_cmd(\"qs\")\'; sleep 3; notify-send -a Shell 'Shell restarted' 'Quickshell was reloaded'"])
                    }
                }
            }
        }
    }
}
