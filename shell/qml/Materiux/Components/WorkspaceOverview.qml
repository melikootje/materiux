// SPDX-License-Identifier: GPL-3.0-or-later
// The workspace overview (spec §10): workspace cards in two columns, the
// current workspace's apps, return to desktop. One tap from the Gesture
// Deck (Revision 3.2). Workspaces are the compositor's; this only shows
// them. Revision 3.3: flat cards, each workspace in its own accent; the
// current one is primary with larger corners (a shape change, not a frame).
// workspaces: [{ name, apps: [{ icon }], lastIcon, preview }]  (preview: an image url, optional)
// apps: the current workspace's apps, as AppGrid
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Sheet {
    id: root
    property var workspaces: []
    property int current: 0
    property var apps: []
    signal workspaceSelected(int index)
    signal desktopRequested()
    signal appActivated(string appId)

    SheetHeader {
        width: parent.width
        label: "Desktop overview"
        onCloseRequested: root.dismissRequested()
    }
    Item { width: 1; height: 5 }
    TypeText { role: "sheetTitle"; text: "Workspaces" }
    Item { width: 1; height: 15 }
    Grid {
        id: grid
        width: parent.width
        columns: 2
        spacing: 6
        Repeater {
            model: root.workspaces
            delegate: Rectangle {
                id: card
                required property var modelData
                required property int index
                readonly property bool active: index === root.current
                readonly property var family: active ? Theme.accent("primary")
                                                     : Theme.accent(["lavender", "periwinkle", "sage", "peach", "pink"][index % 5])
                width: (grid.width - grid.spacing) / 2
                height: content.implicitHeight + 28
                radius: active ? Radius.xxl : Radius.workspaceCard
                // The card meets the grid's middle column with a small corner.
                topLeftRadius: index % 2 === 1 && !active ? Radius.m : radius
                bottomLeftRadius: index % 2 === 1 && !active ? Radius.m : radius
                topRightRadius: index % 2 === 0 && !active ? Radius.m : radius
                bottomRightRadius: index % 2 === 0 && !active ? Radius.m : radius
                color: family.fill
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: (index + 1) + ", " + modelData.name + ", " + modelData.apps.length + " apps" + (active ? ", current" : "")
                Accessible.onPressAction: root.workspaceSelected(card.index)
                Keys.onReturnPressed: root.workspaceSelected(card.index)
                Behavior on radius { NumberAnimation { duration: Motion.ms(Motion.shapeMorph); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot } }
                Column {
                    id: content
                    x: 16
                    y: 14
                    width: parent.width - 32
                    Item {
                        width: parent.width
                        height: 40
                        Text {   // the workspace number, large
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: card.index + 1
                            font.family: Type.family
                            font.pixelSize: 34
                            font.weight: 500
                            font.letterSpacing: -1
                            color: card.family.content
                        }
                        Icon {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: card.active
                            name: "check"
                            size: 20
                            color: card.family.content
                        }
                    }
                    TypeText {
                        width: parent.width
                        role: "title"
                        text: card.modelData.name
                        color: card.family.content
                    }
                    Item { width: 1; height: 10 }
                    Image {   // a real preview when the compositor gives one
                        width: parent.width
                        height: 70
                        visible: !!card.modelData.preview
                        source: card.modelData.preview || ""
                        fillMode: Image.PreserveAspectFit
                    }
                    Row {     // else the workspace's apps as icons, no sketch
                        visible: !card.modelData.preview
                        spacing: 6
                        Repeater {
                            model: card.modelData.apps.slice(0, 4)
                            delegate: Icon {
                                required property var modelData
                                name: modelData.icon || "grid"
                                size: 18
                                color: card.family.content
                            }
                        }
                        TypeText {
                            visible: card.modelData.apps.length === 0
                            role: "small"
                            text: "Empty"
                            color: card.family.content
                        }
                    }
                }
                TapHandler { onTapped: root.workspaceSelected(card.index) }
                FocusRing { visible: card.activeFocus; baseRadius: card.radius }
            }
        }
    }
    Item { width: 1; height: 17 }
    TypeText { x: 2; role: "eyebrow"; text: "Current workspace" }
    Item { width: 1; height: 12 }
    AppGrid {
        width: parent.width
        model: root.apps
        onActivated: appId => root.appActivated(appId)
    }
    Item { width: 1; height: 12 }
    ButtonGroup {
        width: parent.width
        model: [{ key: "desktop", text: "Return to desktop", icon: "home", selected: true }]
        onActivated: root.desktopRequested()
    }
}
