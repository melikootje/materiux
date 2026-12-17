// SPDX-License-Identifier: GPL-3.0-or-later
// The running indicator under an app (.dot): 4 px, 16 px wide when focused,
// transparent when the app isn't running.
import QtQuick
import Materiux.Theme

Rectangle {
    property bool running: false
    property bool focused: false
    width: focused ? 16 : 4
    height: 4
    radius: 2
    color: running || focused ? Theme.primary : "transparent"
    Behavior on width { NumberAnimation { duration: Motion.ms(Motion.morph) } }
}
