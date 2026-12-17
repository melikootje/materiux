// SPDX-License-Identifier: GPL-3.0-or-later
// M4 measurement load: a list scrolling continuously, logging client frame
// intervals (frameSwapped, ms resolution). Client-side swaps, not panel
// presentation: an approximation of pacing. Run time: the last command-line argument (qml anim.qml -- <seconds>).
import QtQuick
import QtQuick.Window

Window {
    id: win
    visible: true
    title: "m4-anim"
    color: "#1f1a24"
    property var intervals: []
    property real last: 0
    ListView {
        id: list
        anchors.fill: parent
        model: 100000
        delegate: Rectangle {
            required property int index
            width: list.width; height: 64
            color: index % 2 ? "#2a2433" : "#241f2c"
            Text { x: 20; anchors.verticalCenter: parent.verticalCenter; color: "#e8def8"; font.pixelSize: 22; text: "Row " + index }
        }
        NumberAnimation on contentY { from: 0; to: 640000; duration: 1000000; running: true }
    }
    Connections {
        target: win
        function onFrameSwapped() {
            var t = Date.now()
            if (win.last > 0) win.intervals.push(t - win.last)
            win.last = t
        }
    }
    Timer {
        interval: (parseInt(Qt.application.arguments[Qt.application.arguments.length - 1]) || 60) * 1000
        running: true
        onTriggered: {
            var v = win.intervals.slice().sort((a, b) => a - b)
            var n = v.length, sum = v.reduce((a, b) => a + b, 0)
            var q = p => v[Math.min(n - 1, Math.floor(p * n))]
            console.log("m4-anim frames", n, "mean_ms", (sum / n).toFixed(2), "p50", q(0.5), "p95", q(0.95), "p99", q(0.99),
                        "over12ms", v.filter(x => x > 12).length, "over17ms", v.filter(x => x > 17).length)
            Qt.quit()
        }
    }
}
