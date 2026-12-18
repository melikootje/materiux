// SPDX-License-Identifier: GPL-3.0-or-later
// The compact contextual dock (spec §5): the first stage of the edge
// gesture, over the focused app. Desktop, up to four running apps of the
// workspace, and the Gesture Deck. Revision 3.3: a flat capsule; apps are
// circles in their accent tone, the focused one a scalloped cookie with a
// pill under it.
// apps: [{ id, name, icon, source, tone, focused }]
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Sheet {
    id: root
    property var apps: []
    signal desktopRequested()
    signal deckRequested()
    signal appActivated(string appId)

    radius: Radius.xxl
    onExpandRequested: root.deckRequested()

    Item {
        width: parent.width
        height: Space.roundButton + 10
        Row {
            id: row
            anchors.top: parent.top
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
                    readonly property var family: Theme.accent(modelData.tone || Theme.toneFor(modelData.name))
                    width: Space.roundButton
                    height: Space.roundButton + 10
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.name + (modelData.focused ? ", focused" : "")
                    Accessible.onPressAction: root.appActivated(app.modelData.id)
                    Keys.onReturnPressed: root.appActivated(app.modelData.id)
                    MorphShape {
                        width: Space.roundButton
                        height: Space.roundButton
                        kind: tap.pressed ? "squircle" : app.modelData.focused ? "cookie9" : "circle"
                        color: app.family.fill
                    }
                    Icon {
                        x: (Space.roundButton - width) / 2
                        y: (Space.roundButton - height) / 2
                        name: app.modelData.icon || "grid"
                        size: 22
                        color: app.family.content
                    }
                    RunningDot {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        running: true
                        focused: !!app.modelData.focused
                    }
                    TapHandler { id: tap; onTapped: root.appActivated(app.modelData.id) }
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
