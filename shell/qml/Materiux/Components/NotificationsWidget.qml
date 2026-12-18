// SPDX-License-Identifier: GPL-3.0-or-later
// Recent notifications on the desktop (Revision 3.3 §8): rows straight on
// the wallpaper side of a tonal block, each led by its app's shape in the
// app's accent. The list comes from the notification service through the
// caller; an empty list says so.
// notifications: [{ app, icon, tone, title, body }]
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Block {
    id: root
    property var notifications: []
    radius: Radius.xl
    padding: 16
    spacing: 12
    Accessible.role: Accessible.List
    Accessible.name: "Notifications"

    TypeText { role: "title"; text: "Notifications"; color: root.contentColor }
    TypeText {
        visible: root.notifications.length === 0
        role: "label"
        text: "No notifications"
        color: Theme.surfaceContentMuted
    }
    Repeater {
        model: root.notifications.slice(0, 3)
        delegate: Row {
            id: note
            required property var modelData
            readonly property var family: Theme.accent(modelData.tone || Theme.toneFor(modelData.app))
            width: root.width - 2 * root.padding
            spacing: 12
            Accessible.role: Accessible.ListItem
            Accessible.name: modelData.app + ": " + modelData.title
            Item {
                width: 40; height: 40
                Rectangle { anchors.fill: parent; radius: Radius.appIcon * 40 / Space.appIcon; color: note.family.fill }   // the app's container, as ApplicationIcon
                Icon { anchors.centerIn: parent; name: note.modelData.icon || "bell"; size: 20; color: note.family.content }
            }
            Column {
                width: parent.width - 52
                anchors.verticalCenter: parent.verticalCenter
                TypeText { width: parent.width; role: "label"; font.weight: Type.emphasis; text: note.modelData.title; color: root.contentColor }
                TypeText { width: parent.width; role: "small"; text: note.modelData.app + " · " + note.modelData.body }
            }
        }
    }
}
