// SPDX-License-Identifier: GPL-3.0-or-later
// M4 measurement: logs the wall-clock time (ms) at which this window becomes
// active, for app-switch latency. Title: the last command-line argument (qml switch.qml -- <title>).
import QtQuick
import QtQuick.Window

Window {
    visible: true
    title: Qt.application.arguments[Qt.application.arguments.length - 1]
    color: title === "m4-switch-a" ? "#2a2433" : "#3d4a7a"
    onActiveChanged: if (active) console.log("m4-switch active", title, Date.now())
}
