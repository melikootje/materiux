// SPDX-License-Identifier: GPL-3.0-or-later
// A floating sheet (Revision 3.3 §8): one flat surface, no outline or
// shadow (the tonal scrim behind it separates it from the app), radius 32,
// padding 16, with an optional drag handle; rises 25 px and fades in when
// shown. Sheets are
// overlays: showing one never resizes the application under it.
// The entrance animates an inner panel, so the sheet's own opacity, scale
// and `rise` stay free for whoever places it (e.g. the desktop-stage fade).
import QtQuick
import Materiux.Theme

Item {
    id: root
    default property alias content: body.data
    property bool handle: true
    property real spacing: 0
    property real rise: 0
    property real radius: Radius.sheet
    signal dismissRequested()
    signal expandRequested()

    implicitHeight: panel.implicitHeight

    function present() { riseIn.restart() }
    Component.onCompleted: present()

    Rectangle {
        id: panel
        property real presentRise: 0
        width: root.width
        implicitHeight: column.implicitHeight + 2 * Space.sheetPadding
        height: implicitHeight
        color: Theme.surface
        radius: root.radius
        transform: Translate { y: root.rise + panel.presentRise }

        Column {
            id: column
            x: Space.sheetPadding
            y: Space.sheetPadding
            width: panel.width - 2 * Space.sheetPadding
            SheetHandle {
                width: parent.width
                visible: root.handle
                height: visible ? implicitHeight : 0
                onDismissRequested: root.dismissRequested()
                onExpandRequested: root.expandRequested()
            }
            Column {
                id: body
                width: parent.width
                spacing: root.spacing
            }
        }
    }

    ParallelAnimation {
        id: riseIn
        NumberAnimation {
            target: panel; property: "presentRise"
            from: Motion.sheetRiseDistance; to: 0
            duration: Motion.ms(Motion.sheetRise)
            easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized
        }
        NumberAnimation {
            target: panel; property: "opacity"
            from: Motion.reduced ? 1 : 0; to: 1
            duration: Motion.ms(Motion.sheetRise)
            easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized
        }
    }
}
