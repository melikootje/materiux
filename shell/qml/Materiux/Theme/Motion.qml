// SPDX-License-Identifier: GPL-3.0-or-later
// Durations and easing (reference §1). Every animation takes its duration
// through ms(), so reduced motion turns it off in one place (spec §16).
pragma Singleton
import QtQuick

QtObject {
    property bool reduced: false
    readonly property int sheetRise: 200
    readonly property real sheetRiseDistance: 25
    readonly property int pill: 150
    readonly property int stage: 120
    readonly property int toDesktop: 150
    readonly property int morph: 150
    // Shape morphs (Revision 3.3 §15): a short spring with a little
    // overshoot, flat, no elevation change. Used with Easing.OutBack.
    readonly property int shapeMorph: 320
    readonly property real springOvershoot: 1.4
    // Revision 3.3.1 motion (docs/VISUAL_DESIGN.md §6): every animation
    // follows a real change of state; nothing loops while idle.
    readonly property int sheetLeave: 140        // sheets fall 24 px and fade on dismiss
    readonly property real sheetLeaveDistance: 24
    readonly property int stagger: 28            // delay between a sheet's rows as they appear
    readonly property int staggerItem: 220       // each row's fade and rise
    readonly property real staggerDistance: 10
    readonly property int expand: 340            // compact dock grows into the Gesture Deck
    readonly property int bloom: 520             // desktop widgets and the floral clock on arrival
    readonly property int digitRoll: 300         // a clock digit rolling to its new value
    readonly property int pop: 260               // a mark appearing (check, badge)
    // Leaving: cubic-bezier(.3,0,.8,.15), M3 emphasized accelerate
    readonly property var emphasizedAccelerate: [0.3, 0, 0.8, 0.15, 1, 1]
    // cubic-bezier(.2,.8,.2,1) as a Qt bezier spline
    readonly property var emphasized: [0.2, 0.8, 0.2, 1, 1, 1]
    function ms(duration) { return reduced ? 0 : duration }
}
