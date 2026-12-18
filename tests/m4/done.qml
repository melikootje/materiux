// SPDX-License-Identifier: GPL-3.0-or-later
// Shown by measure.sh when the measurement is over.
import QtQuick
import QtQuick.Window

Window {
    visible: true
    title: "m4-done"
    color: "#1f1a24"
    Text {
        anchors.centerIn: parent
        width: parent.width - 48
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        color: "#e8def8"; font.pixelSize: 26
        text: "Measurement finished.\nPlug the USB cable back in."
    }
}
