// SPDX-License-Identifier: GPL-3.0-or-later
// The Gesture Deck (spec §6, Revision 3.2): header, Desktop and Workspaces,
// running apps as a horizontal strip, search, Controls and Layouts.
// Revision 3.3: one flat surface; Desktop and Workspaces are expressive
// connected shapes, apps sit directly on the surface, the search field is a
// tonal pill and Controls and Layouts a button group.
// apps: as AppStrip.
import QtQuick

Sheet {
    id: root
    property string workspaceName: ""
    property var apps: []
    property bool layoutsAvailable: true   // hidden when the compositor can't (spec §11)
    signal desktopRequested()
    signal overviewRequested()
    signal launcherRequested()
    signal controlsRequested()
    signal layoutsRequested()
    signal appActivated(string appId)

    SheetHeader {
        width: parent.width
        label: "Gesture Deck · " + root.workspaceName
        onCloseRequested: root.dismissRequested()
    }
    Item { width: 1; height: 12 }
    // Desktop and Workspaces: two expressive shapes as one connected group,
    // Desktop in primary, Workspaces in its own accent.
    ButtonGroup {
        width: parent.width
        vertical: true
        iconSize: 24
        model: [{ key: "desktop", text: "Desktop", icon: "home", selected: true },
                { key: "workspaces", text: "Workspaces", icon: "layers", tone: "periwinkle" }]
        onActivated: key => key === "desktop" ? root.desktopRequested() : root.overviewRequested()
    }
    Item { width: 1; height: 11 }
    Item {
        width: parent.width
        height: 16
        TypeText {
            anchors.verticalCenter: parent.verticalCenter
            role: "eyebrow"
            text: "Running applications"
        }
        TypeText {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            role: "small"
            text: root.apps.length + " · swipe ⇆"
        }
    }
    Item { width: 1; height: 8 }
    AppStrip {
        id: strip
        width: parent.width
        model: root.apps
        onActivated: appId => root.appActivated(appId)
    }
    Item { width: 1; height: 6 }
    SearchField {
        width: parent.width
        onActivated: root.launcherRequested()
    }
    Item { width: 1; height: 12 }
    ButtonGroup {
        width: parent.width
        model: root.layoutsAvailable
               ? [{ key: "controls", text: "Controls", icon: "settings" }, { key: "layouts", text: "Layouts", icon: "layout" }]
               : [{ key: "controls", text: "Controls", icon: "settings" }]
        onActivated: key => key === "controls" ? root.controlsRequested() : root.layoutsRequested()
    }
}
