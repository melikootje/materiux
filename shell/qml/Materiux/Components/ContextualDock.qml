// SPDX-License-Identifier: GPL-3.0-or-later
// The compact contextual dock (spec §5): the first stage of the edge
// gesture, over the focused app. Desktop, up to four running apps of the
// workspace, and the Gesture Deck. A deliberately condensed, icon-only
// surface (Revision 3.3.1 §5): Desktop and the deck are round buttons, the
// apps compact ApplicationIcons (same container and focus treatment as in
// the deck, without labels).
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

    radius: Radius.compactDock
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
                delegate: AppIcon {
                    required property var modelData
                    width: Space.roundButton
                    compact: true
                    name: modelData.name
                    icon: modelData.icon || "grid"
                    source: modelData.source || ""
                    tone: modelData.tone || Theme.toneFor(modelData.name)
                    running: true
                    focused: !!modelData.focused
                    onClicked: root.appActivated(modelData.id)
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
