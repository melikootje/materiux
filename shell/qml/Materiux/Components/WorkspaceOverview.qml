// SPDX-License-Identifier: GPL-3.0-or-later
// The workspace overview (spec §10): workspace cards in two columns, the
// current workspace's apps, return to desktop. One tap from the Gesture
// Deck (Revision 3.2). Workspaces are the compositor's; this only shows
// them. Revision 3.3.1: every workspace is the same WorkspaceCard; only
// the colour differs, and the current one is primary with a check.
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
            delegate: WorkspaceCard {
                required property var modelData
                required property int index
                width: (grid.width - grid.spacing) / 2
                workspace: modelData
                number: index + 1
                current: index === root.current
                // Colour only (never shape) differs between workspaces.
                tone: Theme.toneNames[index % Theme.toneNames.length]
                onSelected: root.workspaceSelected(index)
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
    PrimaryNavigationButton {
        width: parent.width
        icon: "home"
        text: "Return to desktop"
        role: "primary"
        onClicked: root.desktopRequested()
    }
}
