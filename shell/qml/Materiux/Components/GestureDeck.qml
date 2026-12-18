// SPDX-License-Identifier: GPL-3.0-or-later
// The Gesture Deck (spec §6, Revision 3.2), in the prototype's arrangement
// (restored by Revision 3.3.1 §4):
//   A. header: drag handle, "Gesture Deck · workspace", dismiss
//   B. primary navigation: Desktop and Workspaces, two equal
//      PrimaryNavigationButtons side by side
//   C. running applications: a label and the sideways strip of
//      ApplicationIcons (never Desktop or Workspaces)
//   D. universal search, full width
//   E. secondary actions: Controls and Layouts (SecondaryActionButtons;
//      Layouts only when the compositor offers layouts, spec §11)
// apps: as AppStrip.
import QtQuick

Sheet {
    id: root
    property string workspaceName: ""
    property var apps: []
    property bool layoutsAvailable: true
    signal desktopRequested()
    signal overviewRequested()
    signal launcherRequested()
    signal controlsRequested()
    signal layoutsRequested()
    signal appActivated(string appId)

    // A
    SheetHeader {
        width: parent.width
        label: "Gesture Deck · " + root.workspaceName
        onCloseRequested: root.dismissRequested()
    }
    Item { width: 1; height: 12 }
    // B
    Row {
        width: parent.width
        spacing: 8
        PrimaryNavigationButton {
            width: (parent.width - 8) / 2
            icon: "home"
            text: "Desktop"
            role: "primary"
            onClicked: root.desktopRequested()
        }
        PrimaryNavigationButton {
            width: (parent.width - 8) / 2
            icon: "layers"
            text: "Workspaces"
            role: "container"
            onClicked: root.overviewRequested()
        }
    }
    Item { width: 1; height: 18 }
    // C
    Item {
        width: parent.width
        height: 18
        TypeText {
            anchors.verticalCenter: parent.verticalCenter
            role: "eyebrow"
            text: "Running applications"
        }
        TypeText {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            role: "small"
            text: root.apps.length + (root.apps.length > 4 ? " · swipe ⇆" : "")
        }
    }
    Item { width: 1; height: 10 }
    AppStrip {
        width: parent.width
        model: root.apps
        onActivated: appId => root.appActivated(appId)
    }
    Item { width: 1; height: 8 }
    // D
    SearchField {
        width: parent.width
        onActivated: root.launcherRequested()
    }
    Item { width: 1; height: 8 }
    // E
    Row {
        width: parent.width
        spacing: 8
        SecondaryActionButton {
            width: root.layoutsAvailable ? (parent.width - 8) / 2 : parent.width
            icon: "settings"
            text: "Controls"
            onClicked: root.controlsRequested()
        }
        SecondaryActionButton {
            visible: root.layoutsAvailable
            width: (parent.width - 8) / 2
            icon: "layout"
            text: "Layouts"
            onClicked: root.layoutsRequested()
        }
    }
}
