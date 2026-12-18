// SPDX-License-Identifier: GPL-3.0-or-later
// The Gesture Deck (spec §6, Revision 3.2): header, Desktop and Workspaces,
// running apps browsed sideways, search, Controls and Layouts.
//
// Revision 3.3 shape rule (docs/VISUAL_DESIGN.md §3): everything you go
// to is a place, drawn the same way: a circle with its label, the current
// one a scalloped cookie. Desktop and Workspaces are the first two places
// of one row (fixed), the running apps follow in the sideways strip.
// Everything you do is an action: a pill (search, Controls, Layouts).
// apps: as AppStrip.
import QtQuick
import Materiux.Theme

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
    Item {
        id: places
        width: parent.width
        height: Math.max(desktop.implicitHeight, strip.implicitHeight)
        // One place width for all: five fit, the sixth peeks in.
        readonly property real placeWidth: width / 5.2
        Row {
            id: fixedPlaces
            AppIcon {
                id: desktop
                width: places.placeWidth
                name: "Desktop"
                icon: "home"
                tone: "primary"
                onClicked: root.desktopRequested()
            }
            AppIcon {
                width: places.placeWidth
                name: "Workspaces"
                icon: "layers"
                tone: "tonal"
                onClicked: root.overviewRequested()
            }
        }
        AppStrip {
            id: strip
            x: fixedPlaces.width + 4
            width: parent.width - x
            itemFraction: places.placeWidth / width
            model: root.apps
            onActivated: appId => root.appActivated(appId)
        }
    }
    TypeText {
        x: strip.x
        width: parent.width - x
        role: "small"
        horizontalAlignment: Text.AlignHCenter
        visible: root.apps.length > 4
        text: root.apps.length + " running · swipe ⇆"
    }
    Item { width: 1; height: 12 }
    SearchField {
        width: parent.width
        onActivated: root.launcherRequested()
    }
    Item { width: 1; height: 8 }
    Row {
        width: parent.width
        spacing: 8
        ActionPill {
            width: root.layoutsAvailable ? (parent.width - 8) / 2 : parent.width
            icon: "settings"
            text: "Controls"
            onClicked: root.controlsRequested()
        }
        ActionPill {
            visible: root.layoutsAvailable
            width: (parent.width - 8) / 2
            icon: "layout"
            text: "Layouts"
            onClicked: root.layoutsRequested()
        }
    }
}
