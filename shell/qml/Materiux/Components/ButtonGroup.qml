// SPDX-License-Identifier: GPL-3.0-or-later
// A connected button group (Material 3 Expressive, Revision 3.3 §8):
// buttons side by side with pill outer ends and small inner corners. A
// selected button morphs to a full pill in the primary colour; pressing
// squeezes its corners. Buttons may carry their own accent tone.
// model: [{ key, text, icon, tone, selected }]
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Item {
    id: root
    property var model: []
    property real gap: 3
    property real iconSize: 20
    property bool vertical: false            // icon above text (taller buttons)
    signal activated(string key)

    implicitHeight: vertical ? 72 : 52
    readonly property int count: model.length

    Row {
        anchors.fill: parent
        spacing: root.gap
        Repeater {
            model: root.model
            delegate: Rectangle {
                id: button
                required property var modelData
                required property int index
                readonly property bool selected: !!modelData.selected
                readonly property bool first: index === 0
                readonly property bool last: index === root.count - 1
                readonly property bool down: tap.pressed
                readonly property var family: modelData.tone ? Theme.accent(modelData.tone) : null
                readonly property color contentColor: selected ? Theme.primaryContent
                                                    : family ? family.content : Theme.tonalContent
                readonly property real outer: height / 2
                readonly property real inner: down ? Radius.xs : selected ? height / 2 : Radius.groupInner

                width: (root.width - root.gap * (root.count - 1)) / Math.max(1, root.count)
                height: root.height
                color: selected ? Theme.primary : family ? family.fill : Theme.tonal
                topLeftRadius: first && !down ? outer : inner
                bottomLeftRadius: first && !down ? outer : inner
                topRightRadius: last && !down ? outer : inner
                bottomRightRadius: last && !down ? outer : inner
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: modelData.text + (selected ? ", selected" : "")
                Accessible.onPressAction: root.activated(button.modelData.key)
                Keys.onReturnPressed: root.activated(button.modelData.key)
                Keys.onSpacePressed: root.activated(button.modelData.key)

                Behavior on topLeftRadius { SpringNumber {} }
                Behavior on bottomLeftRadius { SpringNumber {} }
                Behavior on topRightRadius { SpringNumber {} }
                Behavior on bottomRightRadius { SpringNumber {} }
                Behavior on color { ColorAnimation { duration: Motion.ms(Motion.morph) } }

                Grid {
                    anchors.centerIn: parent
                    columns: root.vertical ? 1 : 2
                    spacing: root.vertical ? 4 : 8
                    horizontalItemAlignment: Grid.AlignHCenter
                    verticalItemAlignment: Grid.AlignVCenter
                    Icon {
                        visible: !!button.modelData.icon
                        name: button.modelData.icon || "grid"
                        size: root.iconSize
                        color: button.contentColor
                    }
                    TypeText {
                        role: "label"
                        font.weight: Type.emphasis
                        text: button.modelData.text
                        color: button.contentColor
                    }
                }
                TapHandler { id: tap; onTapped: root.activated(button.modelData.key) }
                FocusRing { visible: button.activeFocus; baseRadius: button.outer }
            }
        }
    }

    component SpringNumber: NumberAnimation {
        duration: Motion.ms(Motion.shapeMorph)
        easing.type: Easing.OutBack
        easing.overshoot: Motion.springOvershoot
    }
}
