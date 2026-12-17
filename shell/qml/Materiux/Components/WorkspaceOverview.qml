// SPDX-License-Identifier: GPL-3.0-or-later
// The workspace overview (spec §10): workspace cards in two columns, the
// current workspace's apps, return to desktop. One tap from the Gesture
// Deck (Revision 3.2). Workspaces are the compositor's; this only shows
// them.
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
        spacing: 8
        Repeater {
            model: root.workspaces
            delegate: Rectangle {
                id: card
                required property var modelData
                required property int index
                readonly property bool active: index === root.current
                width: (grid.width - grid.spacing) / 2
                height: content.implicitHeight + 20
                radius: Radius.workspaceCard
                color: active ? Theme.primaryContainer : Theme.surfaceRaised
                border.width: 1
                border.color: active ? Theme.primary : "transparent"
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: (index + 1) + ", " + modelData.name + ", " + modelData.apps.length + " apps" + (active ? ", current" : "")
                Accessible.onPressAction: root.workspaceSelected(card.index)
                Keys.onReturnPressed: root.workspaceSelected(card.index)

                Column {
                    id: content
                    x: 10
                    y: 10
                    width: parent.width - 20
                    Item {
                        width: parent.width
                        height: 18
                        TypeText {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 20
                            role: "label"
                            text: (card.index + 1) + " · " + card.modelData.name
                        }
                        Icon {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: card.active
                            name: "check"
                            size: 15
                            color: Theme.primary
                        }
                    }
                    Item { width: 1; height: 7 }
                    Rectangle {
                        width: parent.width
                        height: 100
                        radius: Radius.workspacePreview
                        gradient: Gradient {
                            GradientStop { position: 0; color: Theme.background }
                            GradientStop { position: 1; color: Theme.workspacePreviewEnd }
                        }
                        Image {
                            anchors.fill: parent
                            anchors.margins: 9
                            visible: !!card.modelData.preview
                            source: card.modelData.preview || ""
                            fillMode: Image.PreserveAspectFit
                        }
                        Rectangle {   // no preview: the last focused app's icon on a sketch
                            visible: !card.modelData.preview && card.modelData.apps.length > 0
                            anchors.centerIn: parent
                            width: parent.width * 0.63
                            height: parent.height - 18
                            radius: 8
                            color: Theme.surface
                            Column {
                                id: lines
                                x: 8; y: 8; width: parent.width - 16; spacing: 6
                                Icon { name: card.modelData.lastIcon || "grid"; size: 17; color: Theme.primary }
                                Repeater {
                                    model: [1, 0.7, 1]
                                    delegate: Rectangle {
                                        required property real modelData
                                        width: lines.width * modelData; height: 4; radius: 2
                                        color: Theme.surfaceContentMuted; opacity: 0.45
                                    }
                                }
                            }
                        }
                    }
                    Item { width: 1; height: 7 }
                    Row {
                        spacing: 5
                        Repeater {
                            model: card.modelData.apps.slice(0, 4)
                            delegate: Icon {
                                required property var modelData
                                name: modelData.icon || "grid"
                                size: 15
                                color: Theme.primary
                            }
                        }
                        TypeText { role: "small"; text: card.modelData.apps.length }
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
    Tile {
        width: parent.width
        icon: "home"
        iconSize: 19
        text: "Return to desktop"
        active: true
        onClicked: root.desktopRequested()
    }
}
