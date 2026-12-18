// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest
import Materiux.Services

TestCase {
    name: "NetworkStatus"
    readonly property int wifi: 1
    readonly property int wired: 2

    function test_wifi_connected_only_for_a_connected_wifi_device() {
        compare(NetworkStatus.wifiConnected([], wifi), false)          // model not filled yet
        compare(NetworkStatus.wifiConnected([{ type: wired, connected: true }], wifi), false)
        compare(NetworkStatus.wifiConnected([{ type: wifi, connected: false }], wifi), false)
        compare(NetworkStatus.wifiConnected([{ type: wired, connected: false },
                                            { type: wifi, connected: true }], wifi), true)
        // Networking.devices itself: its values list
        compare(NetworkStatus.wifiConnected({ values: [{ type: wifi, connected: true }] }, wifi), true)
        compare(NetworkStatus.wifiConnected(null, wifi), false)
    }
}
