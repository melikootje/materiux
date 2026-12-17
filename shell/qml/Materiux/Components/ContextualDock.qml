// SPDX-License-Identifier: GPL-3.0-or-later
// The compact contextual dock (spec §5): the first stage of the edge
// gesture, over the focused app. Desktop, up to four running apps of the
// workspace, and the Gesture Deck.
// apps: [{ id, name, icon, source, tint, focused }]
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Sheet {
    id: root
    property var apps: []
    signal desktopRequested()
    signal deckRequested()
    signal appActivated(string appId)

    onExpandRequested: root.deckRequested()

    Item {
        width: parent.width
        height: Space.roundButton + 8
        Row {
            id: row
            anchors.verticalCenter: parent.verticalCenter
            readonly property int n: Math.min(root.apps.length, 4) + 2
            spacing: (parent.width - n * Space.roundButton) / (n - 1)
            RoundButton {
                icon: "home"
                accent: true
                label: "Desktop"
                onClicked: root.desktopRequested()
            }
            Repeater {
                model: root.apps.slice(0, 4)
                delegate: Item {
                    id: app
                    required property var modelData
                    width: Space.roundButton
                    height: Space.roundButton + 8
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.name + (modelData.focused ? ", focused" : "")
                    Accessible.onPressAction: root.appActivated(app.modelData.id)
                    Keys.onReturnPressed: root.appActivated(app.modelData.id)
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 4
                        name: app.modelData.icon || "grid"
                        size: 22
                        color: Theme.primary
                    }
                    RunningDot {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        running: true
                        focused: !!app.modelData.focused
                    }
                    TapHandler { onTapped: root.appActivated(app.modelData.id) }
                    FocusRing { visible: app.activeFocus; baseRadius: 8 }
                }
            }
            RoundButton {
                icon: "layers"
                label: "Expand Gesture Deck"
                onClicked: root.deckRequested()
            }
        }
    }
}
