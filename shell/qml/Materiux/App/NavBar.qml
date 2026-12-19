// SPDX-License-Identifier: GPL-3.0-or-later
// A Material 3 navigation bar (spec §15: expressive pill indicators): the
// items of one screen as icon-plus-label stops; the active one wears a
// primaryContainer pill behind its icon. Tapping a stop selects it.
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme
import Materiux.Components

Item {
    id: root
    // [{ id, icon, label }]
    property var items: []
    property string current: ""
    signal selected(string id)

    // Stretches itself across whatever it is placed in (the AppWindow
    // navigation slot); height is icon pill + label.
    anchors { left: parent.left; right: parent.right }
    implicitHeight: 80

    Repeater {
        model: root.items
        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            readonly property int count: root.items.length
            width: count > 0 ? root.width / count : 0
            x: count > 0 ? index * width : 0
            Column {
                id: stack
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Rectangle {
                    id: pill
                    width: 48
                    height: 48
                    radius: height / 2
                    color: Theme.primaryContainer
                    visible: cell.modelData.id === root.current
                    Icon {
                        anchors.centerIn: parent
                        name: cell.modelData.icon || "grid"
                        size: 24
                        color: cell.modelData.id === root.current
                            ? Theme.primaryContainerContent : Theme.surfaceContentMuted
                    }
                }
                TypeText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: cell.width - 8
                    role: "small"
                    // The label of the active stop keeps the primary tone.
                    muted: cell.modelData.id !== root.current
                    horizontalAlignment: Text.AlignHCenter
                    text: cell.modelData.label || ""
                }
            }
            TapHandler {
                onTapped: {
                    root.current = cell.modelData.id
                    root.selected(cell.modelData.id)
                }
            }
        }
    }
}
