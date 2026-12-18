// SPDX-License-Identifier: GPL-3.0-or-later
// A round icon button (Revision 3.3 §8): a flat circle, primary when it is
// the accent, else tonal or an accent family. `shape` lets an accent action
// take an expressive shape (for example a scalloped play control); pressing
// morphs it towards a squircle.
import QtQuick
import Materiux.Theme

Item {
    id: root
    property string icon: "grid"
    property real iconSize: 22
    property bool accent: false
    property string tone: ""
    property string shape: "circle"
    property string label: ""
    signal clicked()

    readonly property color fill: accent ? Theme.primary : tone !== "" ? Theme.accent(tone).fill : Theme.tonal
    readonly property color contentColor: accent ? Theme.primaryContent : tone !== "" ? Theme.accent(tone).content : Theme.tonalContent
    implicitWidth: Space.roundButton
    implicitHeight: Space.roundButton
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    MorphShape {
        anchors.fill: parent
        kind: tap.pressed ? "squircle" : root.shape
        color: root.fill
    }
    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.contentColor
    }
    TapHandler { id: tap; onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: root.width / 2 }
}
