// SPDX-License-Identifier: GPL-3.0-or-later
// A control tile (.tile). Active tiles morph: radius 18 -> 26 and the
// primary colour (spec §14: state changes are shape changes, not just
// colour).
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
    signal clicked()

    readonly property color contentColor: active ? Theme.primaryContent : Theme.surfaceContent
    implicitHeight: Math.max(45, column.implicitHeight + 24)
    implicitWidth: row.implicitWidth + 24
    radius: active ? Radius.tileActive : Radius.tile
    color: active ? Theme.primary : Theme.surfaceRaised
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
            duration: Motion.ms(Motion.morph)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.emphasized
        }
    }
    Behavior on color { ColorAnimation { duration: Motion.ms(Motion.morph) } }

    Row {
        id: row
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
        Icon {
            id: glyph
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            name: root.icon
            size: root.iconSize
            color: root.contentColor
        }
        Column {
            id: column
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 24 - (glyph.visible ? glyph.width + row.spacing : 0)
            TypeText {
                width: parent.width
                role: "label"
                text: root.text
                color: root.contentColor
            }
            TypeText {
                width: parent.width
                visible: root.subtext !== ""
                role: "small"
                text: root.subtext
                color: root.contentColor
                opacity: 0.85
            }
        }
    }
    TapHandler { onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: root.radius }
}
