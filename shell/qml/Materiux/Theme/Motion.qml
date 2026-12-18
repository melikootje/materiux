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
    // cubic-bezier(.2,.8,.2,1) as a Qt bezier spline
    readonly property var emphasized: [0.2, 0.8, 0.2, 1, 1, 1]
    function ms(duration) { return reduced ? 0 : duration }
}
