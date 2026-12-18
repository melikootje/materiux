// SPDX-License-Identifier: GPL-3.0-or-later
// The floating desktop dock (Revision 3.3): one flat capsule, no border or
// shadow, holding places as circles: the launcher in primary, pinned apps
// in their colours with running dots, the workspace overview tonal.
// Desktop only: hidden while an app is focused.
// pinned: [{ id, name, icon, source, tone, running }]
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property var pinned: []
    signal launcherRequested()
    signal overviewRequested()
    signal appActivated(string appId)

    implicitHeight: Space.dockButtonHeight + 16
    radius: height / 2
    color: Theme.surface

    readonly property int buttons: pinned.length + 2
    readonly property real buttonWidth: Space.roundButton

    Row {
        id: row
        x: 10
        y: 8
        spacing: root.buttons > 1 ? (root.width - 20 - root.buttons * root.buttonWidth) / (root.buttons - 1) : 0
        DockButton {
            icon: "grid"
            label: "Applications"
            accent: true
            onClicked: root.launcherRequested()
        }
        Repeater {
            model: root.pinned
            delegate: DockButton {
                required property var modelData
                icon: modelData.icon || "grid"
                tone: modelData.tone || Theme.toneFor(modelData.name)
                label: modelData.name
                dot: true
                running: !!modelData.running
                onClicked: root.appActivated(modelData.id)
            }
        }
        DockButton {
            icon: "layers"
            tone: "tonal"
            label: "Workspaces"
            onClicked: root.overviewRequested()
        }
    }

    // A place in the dock (Revision 3.3 shape rule): a circle in the app's
    // colour, the launcher in primary, the overview tonal; a running dot
    // under it.
    component DockButton: Item {
        id: button
        property string icon: "grid"
        property string tone: "tonal"
        property string label: ""
        property bool accent: false
        property bool dot: false
        property bool running: false
        signal clicked()
        readonly property var family: Theme.accent(accent ? "primary" : tone)
        width: root.buttonWidth
        height: Space.dockButtonHeight
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: label + (running ? ", running" : "")
        Accessible.onPressAction: button.clicked()
        Keys.onReturnPressed: button.clicked()

        MorphShape {
            id: disc
            width: root.buttonWidth
            height: root.buttonWidth
            kind: tap.pressed ? "squircle" : "circle"
            color: button.family.fill
        }
        Icon {
            anchors.centerIn: disc
            name: button.icon
            size: 22
            color: button.family.content
        }
        RunningDot {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            visible: button.dot
            running: button.running
        }
        TapHandler { id: tap; onTapped: button.clicked() }
        FocusRing { visible: button.activeFocus; baseRadius: button.width / 2 }
    }
}
