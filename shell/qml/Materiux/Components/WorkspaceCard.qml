// SPDX-License-Identifier: GPL-3.0-or-later
// WorkspaceCard (Revision 3.3.1 §7): one workspace in the overview. Every
// card has the same flat rounded rectangle (Radius.workspaceCard), size,
// padding and structure: number, name, preview, app indicators. Cards
// differ only in their colour (`tone`, chosen by the caller). The current
// workspace takes the primary colour role and a check mark; its shape does
// not change.
// workspace: { name, apps: [{ icon }], lastIcon, preview }  (preview: an image url, optional)
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property var workspace: ({ name: "", apps: [] })
    property int number: 1
    property bool current: false
    property string tone: "lavender"
    signal selected()

    readonly property var family: Theme.accent(current ? "primary" : tone)
    readonly property var apps: workspace.apps || []
    implicitHeight: content.implicitHeight + 28
    radius: Radius.workspaceCard
    color: family.fill
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: number + ", " + workspace.name + ", " + apps.length + " apps" + (current ? ", current" : "")
    Accessible.onPressAction: root.selected()
    Keys.onReturnPressed: root.selected()
    Behavior on color { ColorAnimation { duration: Motion.ms(Motion.morph) } }

    Column {
        id: content
        x: 14
        y: 14
        width: parent.width - 28
        spacing: 2
        Item {
            width: parent.width
            height: 32
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.number
                font.family: Type.family
                font.pixelSize: 28
                font.weight: 500
                font.letterSpacing: -1
                color: root.family.content
            }
            Icon {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: scale > 0.01
                scale: root.current ? 1 : 0
                rotation: root.current ? 0 : -90
                Behavior on scale { NumberAnimation { duration: Motion.ms(Motion.pop); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot } }
                Behavior on rotation { NumberAnimation { duration: Motion.ms(Motion.pop); easing.type: Easing.OutCubic } }
                name: "check"
                size: 20
                color: root.family.content
            }
        }
        TypeText {
            width: parent.width
            role: "title"
            text: root.workspace.name
            color: root.family.content
        }
        Item { width: 1; height: 6 }
        // Preview: the compositor's image when it gives one; otherwise the
        // last focused app's icon, or "Empty". Same place and size always.
        Rectangle {
            width: parent.width
            height: 40
            radius: Radius.thumbnail
            color: Theme.tone(root.family.fill, Theme.dark && !root.current ? 0.68 : (root.current ? (Theme.dark ? 0.72 : 0.36) : 0.84), 0.9)
            clip: true
            Image {
                anchors.fill: parent
                visible: !!root.workspace.preview
                source: root.workspace.preview || ""
                fillMode: Image.PreserveAspectCrop
            }
            Icon {
                anchors.centerIn: parent
                visible: !root.workspace.preview && root.apps.length > 0
                name: root.workspace.lastIcon || (root.apps.length > 0 ? root.apps[0].icon : "grid") || "grid"
                size: 24
                color: root.family.content
            }
            TypeText {
                anchors.centerIn: parent
                visible: !root.workspace.preview && root.apps.length === 0
                role: "small"
                text: "Empty"
                color: root.family.content
            }
        }
        Item { width: 1; height: 6 }
        Row {
            height: 18
            spacing: 6
            Repeater {
                model: root.apps.slice(0, 4)
                // Placed by y, not anchors: a delegate briefly has no parent
                // while the list changes.
                delegate: Icon {
                    required property var modelData
                    y: 1
                    name: modelData.icon || "grid"
                    size: 16
                    color: root.family.content
                }
            }
            TypeText {
                anchors.verticalCenter: parent.verticalCenter
                role: "small"
                text: root.apps.length + (root.apps.length === 1 ? " app" : " apps")
                color: root.family.content
            }
        }
    }
    TapHandler { onTapped: root.selected() }
    FocusRing { visible: root.activeFocus; baseRadius: Radius.workspaceCard }
}
