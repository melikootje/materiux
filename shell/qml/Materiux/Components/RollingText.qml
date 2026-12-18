// SPDX-License-Identifier: GPL-3.0-or-later
// Display text whose characters roll to their new value (Revision 3.3.1
// §6): when the clock's minute changes, only the digits that changed
// slide up and out while the new ones spring in from below. A real change
// of state, nothing moves in between. Off with reduced motion.
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Row {
    id: root
    property string text: ""
    property string role: "display"
    property color color: Theme.surfaceContent
    Accessible.role: Accessible.StaticText
    Accessible.name: text

    Repeater {
        model: root.text.length
        delegate: Item {
            id: glyph
            required property int index
            readonly property string ch: root.text.charAt(index)
            property string shown: ch
            width: now.implicitWidth
            height: now.implicitHeight
            clip: true
            Behavior on width { NumberAnimation { duration: Motion.ms(Motion.digitRoll); easing.type: Easing.OutCubic } }
            onChChanged: {
                if (ch === shown) return
                before.text = shown
                shown = ch
                if (!Motion.reduced) roll.restart()
            }
            TypeText {
                id: now
                role: root.role
                elide: Text.ElideNone
                text: glyph.shown
                color: root.color
            }
            TypeText {
                id: before
                role: root.role
                elide: Text.ElideNone
                color: root.color
                opacity: 0
            }
            ParallelAnimation {
                id: roll
                NumberAnimation { target: now; property: "y"; from: glyph.height * 0.7; to: 0; duration: Motion.ms(Motion.digitRoll); easing.type: Easing.OutBack; easing.overshoot: 1.1 }
                NumberAnimation { target: now; property: "opacity"; from: 0; to: 1; duration: Motion.ms(Motion.digitRoll) * 0.6 }
                NumberAnimation { target: before; property: "y"; from: 0; to: -glyph.height * 0.7; duration: Motion.ms(Motion.digitRoll); easing.type: Easing.InCubic }
                NumberAnimation { target: before; property: "opacity"; from: 1; to: 0; duration: Motion.ms(Motion.digitRoll) * 0.8 }
            }
        }
    }
}
