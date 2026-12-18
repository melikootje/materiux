// SPDX-License-Identifier: GPL-3.0-or-later
// The floating desktop dock: one flat capsule (no border or shadow) with
// the launcher, pinned apps with running dots and the workspace overview,
// as in the prototype.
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
    color: Theme.tonal

    readonly property int buttons: pinned.length + 2
    readonly property real buttonWidth: Space.dockButtonHeight

    Row {
        id: row
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.buttons > 1 ? (root.width - 16 - root.buttons * root.buttonWidth) / (root.buttons - 1) : 0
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
            label: "Workspaces"
            onClicked: root.overviewRequested()
        }
    }

    // A dock button (the prototype's dock, Revision 3.3.1): the launcher is
    // a filled primary rounded square; pinned apps and the overview are
    // their icon in their colour on the dock, with a running dot; pressing
    // shows the same rounded square in a tonal fill. One geometry for all.
    component DockButton: Item {
        id: button
        property string icon: "grid"
        property string tone: ""
        property string label: ""
        property bool accent: false
        property bool dot: false
        property bool running: false
        signal clicked()
        width: root.buttonWidth
        height: Space.dockButtonHeight
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: label + (running ? ", running" : "")
        Accessible.onPressAction: button.clicked()
        Keys.onReturnPressed: button.clicked()

        Rectangle {
            anchors.fill: parent
            radius: tap.pressed ? Radius.s : Radius.dockButton
            color: button.accent ? Theme.primary : tap.pressed ? Theme.tonal : "transparent"
        }
        Icon {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: button.dot ? -3 : 0
            name: button.icon
            size: 23
            color: button.accent ? Theme.primaryContent
                 : button.tone === "" ? Theme.surfaceContent
                 : Theme.dark ? Theme.accent(button.tone).fill : Theme.tone(Theme.accent(button.tone).fill, 0.4, 0.9)
        }
        RunningDot {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 5
            visible: button.dot
            running: button.running
        }
        TapHandler { id: tap; onTapped: button.clicked() }
        FocusRing { visible: button.activeFocus; baseRadius: Radius.dockButton }
    }
}
