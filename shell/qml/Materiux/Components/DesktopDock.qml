// SPDX-License-Identifier: GPL-3.0-or-later
// The floating desktop dock (Revision 3.3 §8): one flat capsule, no border
// or shadow. The launcher is a primary circle; pinned apps draw their icon
// in their accent tone with a running dot; the workspace overview button
// closes the row. Desktop only: hidden while an app is focused.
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

        MorphShape {   // the launcher's primary circle; others show a shape only while pressed
            anchors.fill: parent
            visible: button.accent || tap.pressed
            kind: tap.pressed ? "squircle" : "circle"
            color: button.accent ? Theme.primary : button.tone !== "" ? Theme.accent(button.tone).fill : Theme.surface
        }
        Icon {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: button.dot ? -3 : 0
            name: button.icon
            size: 24
            color: button.accent ? Theme.primaryContent
                 : button.tone !== "" && !tap.pressed ? (Theme.dark ? Theme.accent(button.tone).fill : Theme.tone(Theme.accent(button.tone).fill, 0.42, 0.9))
                 : button.tone !== "" ? Theme.accent(button.tone).content : Theme.tonalContent
        }
        RunningDot {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 4
            visible: button.dot
            running: button.running
        }
        TapHandler { id: tap; onTapped: button.clicked() }
        FocusRing { visible: button.activeFocus; baseRadius: button.width / 2 }
    }
}
