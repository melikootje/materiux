// SPDX-License-Identifier: GPL-3.0-or-later
// Live values for the shell status area. Unknown battery data stays unknown.
// Wi-Fi comes from NetworkManager through Quickshell.Networking.
import QtQuick
import Quickshell.Services.UPower
import Quickshell.Networking
import "NetworkStatus.js" as NetworkStatus

QtObject {
    id: root
    property string time: ""
    readonly property int battery: UPower.displayDevice && UPower.displayDevice.isPresent
                                   ? Math.round(UPower.displayDevice.percentage * 100) : -1
    readonly property bool batteryDischarging: UPower.onBattery
    readonly property bool wifiConnected: NetworkStatus.wifiConnected(Networking.devices, DeviceType.Wifi)

    function updateClock() {
        time = Qt.formatTime(new Date(), "hh:mm")
    }

    Component.onCompleted: updateClock()
    property Timer clock: Timer {
        interval: 30000
        repeat: true
        running: true
        onTriggered: root.updateClock()
    }
}
