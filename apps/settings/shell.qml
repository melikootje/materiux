// SPDX-License-Identifier: GPL-3.0-or-later
// Settings foundation. Device controls use the same services as quick settings.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Networking
import Materiux.Components
import Materiux.App
import Materiux.Services

ShellRoot {
    SystemControls { id: controls }
    StatusData { id: status }
    Connections { target: controls; function onWifiChanged() { win.updateWifiScan() } }
    AppWindow {
        id: win
        property string page: ""
        readonly property var wifiDevice: Models.values(Networking.devices).find(d => d.type === DeviceType.Wifi) || null
        readonly property var wifiNetworks: wifiDevice ? Models.values(wifiDevice.networks) : []
        readonly property var bluetoothDevices: controls.adapter ? Models.values(controls.adapter.devices) : []
        function updateWifiScan() {
            if (wifiDevice) wifiDevice.scannerEnabled = page === "Network and internet" && !!controls.wifi
        }
        onWifiDeviceChanged: updateWifiScan()
        onPageChanged: {
            updateWifiScan()
            if (controls.adapter && page !== "Connected devices") controls.adapter.discovering = false
        }
        appTitle: page === "" ? "Settings" : page
        onBackRequested: { if (page !== "") page = ""; else Qt.quit() }
        Component.onCompleted: controls.refresh()
        readonly property var categories: [
            { title: "Network and internet", icon: "wifi", subtitle: "Wi-Fi, mobile network, hotspot, VPN and DNS" },
            { title: "Connected devices", icon: "bluetooth", subtitle: "Bluetooth, USB and external devices" },
            { title: "Display", icon: "sun", subtitle: "Brightness, orientation and external displays" },
            { title: "Sound and vibration", icon: "volume", subtitle: "Volume, output, input and feedback" },
            { title: "Battery and power", icon: "battery", subtitle: "Battery, charging and power management" },
            { title: "Appearance", icon: "moon", subtitle: "Theme, wallpaper, fonts and motion" },
            { title: "Notifications", icon: "bell", subtitle: "App alerts and quiet mode" },
            { title: "Privacy and security", icon: "lock", subtitle: "Screen lock, permissions and privacy" },
            { title: "Apps", icon: "grid", subtitle: "Installed apps, defaults and permissions" },
            { title: "Storage", icon: "folder", subtitle: "Device storage and removable media" },
            { title: "Accessibility", icon: "accessibility", subtitle: "Text, visual, hearing and input assistance" },
            { title: "Input and language", icon: "keyboard", subtitle: "Keyboard, languages, mouse and touchpad" },
            { title: "Location", icon: "location", subtitle: "Location services and permissions" },
            { title: "Accounts", icon: "person", subtitle: "Users, accounts and sync" },
            { title: "Date and time", icon: "clock", subtitle: "Time zone and automatic time" },
            { title: "System", icon: "settings", subtitle: "Updates, backup, recovery and device information" }
        ]
        Flickable {
            anchors.fill: parent
            contentHeight: content.implicitHeight + 40
            clip: true
            Column {
                id: content
                x: 16; y: 12
                width: parent.width - 32
                spacing: 10
                Repeater {
                    model: win.page === "" ? win.categories : []
                    delegate: ListRow {
                        required property var modelData
                        width: content.width
                        title: modelData.title
                        subtitle: modelData.subtitle
                        icon: modelData.icon
                        onClicked: { win.page = modelData.title; controls.refresh() }
                    }
                }
                TypeText {
                    width: parent.width
                    visible: win.page !== ""
                    role: "body"
                    wrapMode: Text.Wrap
                    text: win.page === "Network and internet" ? "Choose a saved or open network. Password entry, hotspot, VPN, DNS and mobile network settings are still being integrated."
                        : win.page === "Connected devices" ? "Manage paired Bluetooth devices. New-device pairing and USB settings are still being integrated."
                        : win.page === "Display" ? "Orientation, sleep and external display settings are still being integrated."
                        : win.page === "Sound and vibration" ? "Audio devices and vibration settings are still being integrated."
                        : win.page === "Battery and power" ? "Charging and power management settings are still being integrated."
                        : "Settings for this area are still being integrated."
                }
                Tile {
                    width: parent.width
                    visible: win.page === "Network and internet" && controls.wifi !== undefined
                    icon: "wifi"; text: "Wi-Fi"; subtext: controls.wifi ? "Radio on" : "Radio off"
                    checkable: true; active: !!controls.wifi
                    onClicked: controls.toggleWifi()
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Network and internet" && !!controls.wifi
                    role: "label"
                    text: "Available Wi-Fi networks"
                }
                Repeater {
                    model: win.page === "Network and internet" && !!controls.wifi ? win.wifiNetworks : []
                    delegate: ListRow {
                        required property var modelData
                        width: content.width
                        icon: "wifi"
                        title: modelData.name || "Hidden network"
                        subtitle: modelData.connected ? "Connected" : modelData.known ? "Saved — tap to connect" : modelData.security === WifiSecurityType.Open ? "Open — tap to connect" : "Password setup not available yet"
                        onClicked: {
                            if (!modelData.connected && (modelData.known || modelData.security === WifiSecurityType.Open)) modelData.connect()
                        }
                    }
                }
                Tile {
                    width: parent.width
                    visible: win.page === "Connected devices" && controls.bluetooth !== undefined
                    icon: "bluetooth"; text: "Bluetooth"; subtext: controls.bluetooth ? "On" : "Off"
                    checkable: true; active: !!controls.bluetooth
                    onClicked: controls.toggleBluetooth()
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Connected devices" && !!controls.bluetooth
                    role: "label"
                    text: "Paired Bluetooth devices"
                }
                Repeater {
                    model: win.page === "Connected devices" && !!controls.bluetooth ? win.bluetoothDevices.filter(d => d.paired) : []
                    delegate: ListRow {
                        required property var modelData
                        width: content.width
                        icon: "bluetooth"
                        title: modelData.name || "Bluetooth device"
                        subtitle: modelData.connected ? "Connected — tap to disconnect" : "Paired — tap to connect"
                        onClicked: modelData.connected = !modelData.connected
                    }
                }
                Column {
                    width: parent.width; spacing: 8
                    visible: win.page === "Display" && controls.brightness >= 0
                    TypeText { role: "label"; text: "Brightness  " + controls.brightness + "%" }
                    Slider { width: parent.width; label: "Brightness"; value: controls.brightness; onMoved: value => controls.setBrightness(value) }
                }
                Column {
                    width: parent.width; spacing: 8
                    visible: win.page === "Sound and vibration" && controls.volume >= 0
                    TypeText { role: "label"; text: "Volume  " + controls.volume + "%" }
                    Slider { width: parent.width; label: "Volume"; value: controls.volume; onMoved: value => controls.setVolume(value) }
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Battery and power" && status.battery >= 0
                    role: "title"
                    text: "Battery  " + status.battery + "%"
                }
            }
        }
    }
}
