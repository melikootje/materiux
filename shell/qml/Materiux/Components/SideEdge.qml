// SPDX-License-Identifier: GPL-3.0-or-later
// A side-edge strip (2026-12-18 amendment to UX Revision 3.2, a user
// request): a swipe inward from the left edge goes back, from the right
// edge forward, as Android's edge back gesture. Only touches that start in
// the strip count; a drag that is mostly vertical never arms, so scrolling
// near the edge is safe. In the shell this is a narrow layer-shell surface;
// the indicator is drawn by BackIndicator in the overlay.
import QtQuick
import Materiux.Theme
import Materiux.Gesture

Item {
    id: root
    property string side: "left"          // "left" | "right"
    property var parameters: ({})
    readonly property var tracker: EdgeGesture.sideTracker(parameters)

    signal progressed(real progress, bool armed, real y)   // live, while the finger is down
    signal committed()
    signal cancelled()

    implicitWidth: Space.sideEdgeWidth
    Accessible.ignored: true

    MouseArea {
        id: area
        anchors.fill: parent
        preventStealing: true
        property point start
        function inward(p) { return root.side === "left" ? p.x - start.x : start.x - p.x }
        onPressed: mouse => {
            start = area.mapToItem(null, mouse.x, mouse.y)
            root.tracker.begin(start.x, start.y)
            root.progressed(0, false, start.y)
        }
        onPositionChanged: mouse => {
            const p = area.mapToItem(null, mouse.x, mouse.y)
            const m = root.tracker.move(inward(p), p.y - start.y)
            if (m) root.progressed(m.progress, m.armed, p.y)
        }
        onReleased: mouse => {
            const p = area.mapToItem(null, mouse.x, mouse.y)
            const r = root.tracker.end(inward(p), p.y - start.y)
            if (r && r.commit) root.committed()
            else root.cancelled()
        }
        onCanceled: { root.tracker.cancel(); root.cancelled() }
    }
}
