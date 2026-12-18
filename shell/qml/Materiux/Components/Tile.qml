// SPDX-License-Identifier: GPL-3.0-or-later
// A tonal control tile (Revision 3.3 §8, quick settings): flat, no
// border. Selecting it morphs it from a rounded square to a pill in the
// primary colour, pressing squeezes its corners (spec §14: state changes
// are shape changes, not just colour). `tone` gives an inactive tile an
// accent family instead of the tonal level.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property string icon: ""
    property real iconSize: Space.iconSize
    property string text: ""
    property string subtext: ""
    property bool active: false
    property bool checkable: false
    property string tone: ""
    signal clicked()

    property color contentColor: active ? Theme.primaryContent
                               : tone !== "" ? Theme.accent(tone).content : Theme.tonalContent
    Behavior on contentColor { ColorAnimation { duration: Motion.ms(Motion.morph) } }
    implicitHeight: Math.max(56, column.implicitHeight + 28)
    implicitWidth: row.implicitWidth + 32
    radius: tap.pressed ? Radius.s : active ? height / 2 : Radius.tile
    color: active ? Theme.primary : tone !== "" ? Theme.accent(tone).fill : Theme.tonal
    activeFocusOnTab: true
    Accessible.role: checkable ? Accessible.CheckBox : Accessible.Button
    Accessible.name: subtext ? text + ", " + subtext : text
    Accessible.checkable: checkable
    Accessible.checked: active
    Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    Behavior on radius {
        NumberAnimation {
            duration: Motion.ms(Motion.shapeMorph)
            easing.type: Easing.OutBack
            easing.overshoot: Motion.springOvershoot
        }
    }
    Behavior on color { ColorAnimation { duration: Motion.ms(Motion.morph) } }
    onActiveChanged: if (!Motion.reduced) turn.restart()

    Row {
        id: row
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        Icon {
            id: glyph
            anchors.verticalCenter: parent.verticalCenter
            // Switching gives the glyph a small spring turn; it rests upright.
            NumberAnimation on rotation {
                id: turn
                running: false
                from: -24; to: 0
                duration: Motion.ms(Motion.shapeMorph)
                easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot
            }
            visible: root.icon !== ""
            name: root.icon
            size: root.iconSize
            color: root.contentColor
        }
        Column {
            id: column
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 32 - (glyph.visible ? glyph.width + row.spacing : 0)
            TypeText {
                width: parent.width
                role: "label"
                font.weight: Type.emphasis
                text: root.text
                color: root.contentColor
            }
            TypeText {
                width: parent.width
                visible: root.subtext !== ""
                role: "small"
                text: root.subtext
                color: root.contentColor
            }
        }
    }
    TapHandler { id: tap; onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: root.radius }
}
