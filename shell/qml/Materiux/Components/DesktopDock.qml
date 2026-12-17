// SPDX-License-Identifier: GPL-3.0-or-later
// The floating desktop dock (.dock): launcher, pinned apps with running
// dots, workspace overview. Desktop only: hidden while an app is focused.
// pinned: [{ id, name, icon, source, tint, running }]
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
    radius: Radius.dock
    color: Theme.surfaceRaised
    border.color: Theme.outline
    border.width: 1

    readonly property int buttons: pinned.length + 2
    readonly property real buttonWidth: 44
    Row {
        id: row
        x: 7
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.buttons > 1 ? (root.width - 14 - root.buttons * root.buttonWidth) / (root.buttons - 1) : 0

        DockButton {
            width: root.buttonWidth
            icon: "grid"
            label: "Applications"
            accent: true
            onClicked: root.launcherRequested()
        }
        Repeater {
            model: root.pinned
            delegate: DockButton {
                required property var modelData
                width: root.buttonWidth
                icon: modelData.icon || "grid"
                tint: modelData.tint || Theme.primary
                label: modelData.name
                dot: true
                running: !!modelData.running
                onClicked: root.appActivated(modelData.id)
            }
        }
        DockButton {
            width: root.buttonWidth
            icon: "layers"
            tint: Theme.primary
            label: "Workspaces"
            onClicked: root.overviewRequested()
        }
    }

    component DockButton: Rectangle {
        id: button
        property string icon: "grid"
        property color tint: Theme.surfaceContent
        property string label: ""
        property bool accent: false
        property bool dot: false
        property bool running: false
        signal clicked()
        height: Space.dockButtonHeight
        radius: Radius.dockButton
        color: accent ? Theme.primary : "transparent"
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: label + (running ? ", running" : "")
        Accessible.onPressAction: button.clicked()
        Keys.onReturnPressed: button.clicked()
        Column {
            anchors.centerIn: parent
            spacing: 3
            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: button.icon
                size: button.accent ? 22 : 23
                color: button.accent ? Theme.primaryContent : Theme.dark ? button.tint : Theme.primary
            }
            RunningDot {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: button.dot
                running: button.running
            }
        }
        TapHandler { onTapped: button.clicked() }
        FocusRing { visible: button.activeFocus; baseRadius: button.radius }
    }
}
