// SPDX-License-Identifier: GPL-3.0-or-later
// The scrim behind a sheet (.shade). It takes every touch, so a tap that
// dismisses the sheet never also reaches the application (spec §7).
// It fades in with the sheet (appear()) and follows a change of strength
// (the light dock scrim deepening as the dock becomes the deck).
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property real strength: 1
    property real presence: 1
    signal dismissRequested()

    function appear() { fadeIn.restart() }

    color: Theme.scrim
    opacity: strength * presence
    Behavior on strength { NumberAnimation { duration: Motion.ms(Motion.expand); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized } }
    NumberAnimation {
        id: fadeIn
        target: root; property: "presence"
        from: Motion.reduced ? 1 : 0; to: 1
        duration: Motion.ms(Motion.sheetRise)
        easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized
    }
    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissRequested()
    }
}
