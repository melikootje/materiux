// SPDX-License-Identifier: GPL-3.0-or-later
// The running indicator under an app (Revision 3.3 §8): a 5 px dot, a
// 18 px pill when the app is focused (shape, not glow); transparent when
// the app isn't running.
import QtQuick
import Materiux.Theme

Rectangle {
    property bool running: false
    property bool focused: false
    width: focused ? 18 : 5
    height: 5
    radius: 2.5
    color: running || focused ? Theme.primary : "transparent"
    Behavior on width {
        NumberAnimation { duration: Motion.ms(Motion.shapeMorph); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot }
    }
}
