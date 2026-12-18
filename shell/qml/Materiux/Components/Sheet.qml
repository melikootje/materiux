// SPDX-License-Identifier: GPL-3.0-or-later
// A floating sheet (Revision 3.3 §8): one flat surface, no outline or
// shadow (the tonal scrim behind it separates it from the app), radius 32,
// padding 16, with an optional drag handle. Sheets are overlays: showing
// one never resizes the application under it.
//
// Motion (Revision 3.3.1 §6), replayed every time the sheet is shown:
// - it rises 25 px and fades in;
// - or, when `enterFrom` gives the geometry of the surface it replaces
//   (the compact dock becoming the Gesture Deck), it grows from that
//   height and corner to its own, anchored at the bottom;
// - its rows then fade and rise in one after another (a short stagger).
//
// The whole sheet is a drag surface, as its handle: down more than 22 px
// dismisses, up more than 22 px expands. It also takes presses, so a swipe
// or tap on the sheet never falls through to the scrim behind it (which
// would dismiss it). Buttons on it still work; a vertical drag that starts
// on a button takes over from it.
// The animations move an inner panel and the rows' own Translate, so the
// sheet's opacity, scale and `rise` stay free for whoever places it.
import QtQuick
import Materiux.Theme

Item {
    id: root
    default property alias content: body.data
    property bool handle: true
    property real spacing: 0
    property real rise: 0
    property real radius: Radius.sheet
    // { height, radius } of the surface this one grows from, used once.
    property var enterFrom: null
    property real dragThreshold: 22         // px, as the handle
    signal dismissRequested()
    signal expandRequested()

    implicitHeight: panel.implicitHeight

    function present() {
        const from = enterFrom
        enterFrom = null
        riseIn.stop(); grow.stop()
        if (from && !Motion.reduced) {
            panel.presentRise = 0
            panel.opacity = 1
            grow.fromHeight = from.height
            grow.fromRadius = from.radius
            grow.restart()
        } else {
            panel.growHeight = -1
            riseIn.restart()
        }
        stagger()
    }
    // Rows appear one after another once the panel is moving.
    function stagger() { rows.play(rows.children(body)) }
    Stagger { id: rows }
    onVisibleChanged: if (visible) present()
    Component.onCompleted: if (visible) present()

    Rectangle {
        id: panel
        property real presentRise: 0
        property real growHeight: -1            // -1: own height
        width: root.width
        implicitHeight: column.implicitHeight + 2 * Space.sheetPadding
        height: growHeight < 0 ? implicitHeight : growHeight
        y: root.height - height
        color: Theme.surface
        radius: root.radius
        clip: growHeight >= 0
        transform: Translate { y: root.rise + panel.presentRise }

        // Under the content: presses on the sheet's own surface stop here.
        MouseArea { anchors.fill: parent }

        Column {
            id: column
            x: Space.sheetPadding
            // While growing the content stays anchored to the bottom.
            y: panel.height - Space.sheetPadding - implicitHeight
            width: panel.width - 2 * Space.sheetPadding
            SheetHandle {
                width: parent.width
                visible: root.handle
                height: visible ? implicitHeight : 0
                dragEnabled: false
            }
            Column {
                id: body
                width: parent.width
                spacing: root.spacing
            }
        }

        // Over the content: a pointer handler only watches (passive grab)
        // until the drag passes its threshold, so the buttons below still
        // get their presses and clicks.
        Item {
            anchors.fill: parent
            DragHandler {
                id: surfaceDrag
                target: null
                xAxis.enabled: false
                property real lastDy: 0
                onTranslationChanged: lastDy = translation.y
                onActiveChanged: {
                    if (active) {
                        lastDy = 0
                        return
                    }
                    if (lastDy > root.dragThreshold) root.dismissRequested()
                    else if (lastDy < -root.dragThreshold) root.expandRequested()
                }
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
    SequentialAnimation {
        id: grow
        property real fromHeight: 0
        property real fromRadius: 0
        ParallelAnimation {
            NumberAnimation {
                target: panel; property: "growHeight"
                from: grow.fromHeight; to: panel.implicitHeight
                duration: Motion.ms(Motion.expand)
                easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized
            }
            NumberAnimation {
                target: root; property: "radius"
                from: grow.fromRadius; to: Radius.sheet
                duration: Motion.ms(Motion.expand)
                easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized
            }
        }
        ScriptAction { script: panel.growHeight = -1 }
    }
}
