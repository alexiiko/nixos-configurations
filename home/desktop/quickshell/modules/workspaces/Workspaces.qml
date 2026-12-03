import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../theme"
import "../../widgets"

// Existing workspaces, sorted by id, focused one filled. Mirrors waybar's
// hyprland/workspaces: only workspaces that exist are shown, click focuses.
// Right-click removes a workspace: Hyprland drops a workspace once it is
// empty and unfocused, so its windows move to the neighbour (never closed)
// and focus follows. The trailing + opens the next workspace after the last.
// Monochrome: state is carried by fill and text weight, not colour.
Row {
    id: root
    spacing: 6

    readonly property var sorted: [...Hyprland.workspaces.values]
        .filter(w => w.id > 0)               // drop special/scratch workspaces
        .sort((a, b) => a.id - b.id)

    function remove(ws) {
        const i = sorted.indexOf(ws);
        const target = sorted[i - 1] ?? sorted[i + 1];
        if (!target) return;                 // last one left: nothing to merge into
        for (const t of Hyprland.toplevels.values.filter(t => t.workspace === ws)) {
            const addr = t.address.startsWith("0x") ? t.address : `0x${t.address}`;
            Hyprland.dispatch(`hl.dsp.window.move({ workspace = ${target.id}, follow = false, window = "address:${addr}" })`);
        }
        if (ws.focused) target.activate();
    }

    Repeater {
        model: root.sorted

        delegate: Rectangle {
            id: pill
            required property var modelData
            readonly property bool focused: modelData.focused
            readonly property bool urgent: modelData.urgent
            readonly property bool hovered: mouse.containsMouse
            // title of the leftmost window on this workspace (hyprctl's "at")
            readonly property string title: {
                const wins = Hyprland.toplevels.values.filter(t => t.workspace === modelData);
                wins.sort((a, b) => (a.lastIpcObject?.at?.[0] ?? 0) - (b.lastIpcObject?.at?.[0] ?? 0));
                return wins[0]?.title ?? "";
            }

            width: 28
            height: 28
            radius: 8

            color: focused ? Theme.c.onyx
                 : urgent  ? Theme.c.clay
                 : hovered ? Theme.c.sand
                 : Theme.c.linen     // panel bg, not "transparent": that is black@0 and
                                     // the animation would pass through it
            border.width: focused || urgent ? 0 : 1
            border.color: hovered ? Theme.c.cement : Theme.c.pebble

            Behavior on color        { ColorAnimation { duration: 200 } }
            Behavior on border.color { ColorAnimation { duration: 200 } }

            Text {
                anchors.centerIn: parent
                text: pill.modelData.id
                color: pill.focused || pill.urgent ? Theme.c.ivory
                     : pill.hovered ? Theme.c.onyx
                     : Theme.c.charcoal
                Behavior on color { ColorAnimation { duration: 200 } }
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.weight: pill.focused ? Font.DemiBold : Font.Normal
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (e) => e.button === Qt.RightButton ? root.remove(pill.modelData)
                                                              : pill.modelData.activate()
            }
            Tooltip { target: pill; text: pill.title; hovered: pill.hovered; above: true }
        }
    }

    Rectangle {
        id: plus
        readonly property bool hovered: plusMouse.containsMouse
        width: 28
        height: 28
        radius: 8
        color: hovered ? Theme.c.sand : Theme.c.linen
        border.width: 1
        border.color: hovered ? Theme.c.cement : Theme.c.pebble
        Behavior on color        { ColorAnimation { duration: 200 } }
        Behavior on border.color { ColorAnimation { duration: 200 } }

        Text {
            anchors.centerIn: parent
            text: "+"
            color: plus.hovered ? Theme.c.onyx : Theme.c.charcoal
            Behavior on color { ColorAnimation { duration: 200 } }
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }

        MouseArea {
            id: plusMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${(root.sorted[root.sorted.length - 1]?.id ?? 0) + 1} })`)
        }
    }
}
