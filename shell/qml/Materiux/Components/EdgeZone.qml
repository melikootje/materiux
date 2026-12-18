// SPDX-License-Identifier: GPL-3.0-or-later
// The bottom-edge activation strip with its gesture pill. Only touches that
// start here drive navigation; this item never takes a touch that began
// elsewhere. In the shell it is a layer-shell surface whose input region
// is just this strip (reference §4); the compositor decides ownership.
import QtQuick
import Materiux.Theme
import Materiux.Gesture

Item {
    id: root
    property real screenHeight: 800
    property bool sheetOpen: false
    property bool pillVisible: true      // users may hide the pill, not the gesture (spec §4)
    property var parameters: ({})
    property bool highlighted: false     // show the active look without a touch (keyboard focus, previews)
    readonly property bool active: area.pressed || highlighted
    property string stage: ""

    signal stagePreviewed(string stage)  // live, while the finger is down
    signal committed(string stage)       // on release
    signal cancelled()
    signal dismissRequested()
    signal toggleRequested()             // keyboard: Enter or Space
    signal appSwitchRequested(int step)  // sideways along the edge: +1 next, -1 previous

    implicitHeight: Space.edgeHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Bottom edge gesture navigation"
    Accessible.onPressAction: root.toggleRequested()
    Keys.onReturnPressed: root.toggleRequested()
    Keys.onSpacePressed: root.toggleRequested()

    property var tracker: EdgeGesture.tracker(screenHeight, parameters)
    onScreenHeightChanged: tracker = EdgeGesture.tracker(screenHeight, parameters)

    Rectangle {
        anchors.centerIn: parent
        visible: root.pillVisible
        width: root.active ? Space.edgePillActiveWidth : Space.edgePillWidth
        height: Space.pillHeight
        radius: height / 2
        color: root.active ? Theme.primary : Theme.surfaceContentMuted
        opacity: root.active ? 1 : 0.8
        Behavior on width { NumberAnimation { duration: Motion.ms(Motion.pill) } }
        Behavior on color { ColorAnimation { duration: Motion.ms(Motion.pill) } }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        preventStealing: true
        function scene(mouse) { return area.mapToItem(null, mouse.x, mouse.y) }
        onPressed: mouse => {
            var p = scene(mouse)
            root.tracker.begin(0, p.x, p.y, true)
            root.stage = ""
            root.stagePreviewed("")
        }
        onPositionChanged: mouse => {
            var p = scene(mouse)
            var r = root.tracker.move(0, p.x, p.y)
            if (r && r.stage !== root.stage) {
                root.stage = r.stage
                root.stagePreviewed(r.stage)
            }
        }
        onReleased: mouse => {
            var p = scene(mouse)
            var r = root.tracker.end(0, p.x, p.y, root.sheetOpen)
            root.stage = ""
            if (!r) return
            if (r.commit !== "") root.committed(r.commit)
            else if (r.dismiss) root.dismissRequested()
            else {
                root.cancelled()
                if (r.switchApp !== 0 && !root.sheetOpen) root.appSwitchRequested(r.switchApp)
            }
        }
        onCanceled: {
            root.tracker.cancel()
            root.stage = ""
            root.cancelled()
        }
    }
}
