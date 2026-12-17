// SPDX-License-Identifier: GPL-3.0-or-later
// The Gesture Deck (spec §6, Revision 3.2): header, Desktop and Workspaces,
// running apps as a horizontal strip, search, Controls and Layouts.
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
    Item { width: 1; height: 11 }
    Row {
        width: parent.width
        spacing: 7
        Tile {
            width: (parent.width - 7) / 2
            icon: "home"
            text: "Desktop"
            active: true
            onClicked: root.desktopRequested()
        }
        Tile {
            width: (parent.width - 7) / 2
            icon: "layers"
            text: "Workspaces"
            onClicked: root.overviewRequested()
        }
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
    Item { width: 1; height: 4 }
    SearchField {
        width: parent.width
        onActivated: root.launcherRequested()
    }
    Item { width: 1; height: 11 }
    Row {
        width: parent.width
        spacing: 7
        Tile {
            width: root.layoutsAvailable ? (parent.width - 7) / 2 : parent.width
            icon: "settings"
            iconSize: 18
            text: "Controls"
            onClicked: root.controlsRequested()
        }
        Tile {
            visible: root.layoutsAvailable
            width: (parent.width - 7) / 2
            icon: "layout"
            iconSize: 18
            text: "Layouts"
            onClicked: root.layoutsRequested()
        }
    }
}
