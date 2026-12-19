// SPDX-License-Identifier: GPL-3.0-or-later
// Settings foundation. Device controls use the same services as quick settings.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Materiux.Components
import Materiux.App
import Materiux.Services

ShellRoot {
    SystemControls { id: controls }
    StatusData { id: status }
    Connections { target: controls; function onWifiChanged() { win.updateWifiScan() } }
    Process {
        id: diskInfo
        command: ["df", "-Pk", "/"]
        stdout: StdioCollector { onStreamFinished: win.readDisk(text) }
    }
    Process {
        id: timeInfo
        command: ["timedatectl", "show", "-p", "Timezone", "-p", "NTP", "-p", "NTPSynchronized"]
        stdout: StdioCollector { onStreamFinished: win.readTime(text) }
    }
    Process {
        id: kernelInfo
        command: ["uname", "-srmo"]
        stdout: StdioCollector { onStreamFinished: win.kernel = text.trim() }
    }
    Process {
        id: queryHttpDefault
        command: ["xdg-mime", "query", "default", "x-scheme-handler/http"]
        stdout: StdioCollector { onStreamFinished: win.httpDefault = text.trim() }
    }
    Process {
        id: queryHttpsDefault
        command: ["xdg-mime", "query", "default", "x-scheme-handler/https"]
        stdout: StdioCollector { onStreamFinished: win.httpsDefault = text.trim() }
    }
    Process {
        id: setBrowserDefault
        stdout: StdioCollector { onStreamFinished: win.refreshBrowserDefaults() }
        onExited: code => {
            win.browserStatus = code === 0 ? "Default browser updated" : "Could not update the default browser"
        }
    }
    FileView {
        id: osInfo
        path: "/etc/os-release"
        onLoaded: win.readOs(text())
    }
    Timer { id: discoveryTimeout; interval: 30000; onTriggered: win.stopDiscovery() }
    AppWindow {
        id: win
        property string page: ""
        property bool discoveryRequested: false
        property string diskSummary: ""
        property string timezone: ""
        property string timeSync: ""
        property string kernel: ""
        property string operatingSystem: ""
        property string httpDefault: ""
        property string httpsDefault: ""
        property string browserStatus: ""
        readonly property var installedApps: DesktopApps.toLauncher(DesktopEntries.applications.values,
                                                                    name => Quickshell.iconPath(name, true), [])
        readonly property var browsers: DesktopEntries.applications.values.filter(e =>
            e && !e.noDisplay && e.categories && e.categories.indexOf("WebBrowser") >= 0)
        function refreshBrowserDefaults() {
            queryHttpDefault.running = true
            queryHttpsDefault.running = true
        }
        function chooseBrowser(id) {
            if (!id || setBrowserDefault.running) return
            browserStatus = ""
            const desktopId = id.endsWith(".desktop") ? id : id + ".desktop"
            setBrowserDefault.command = ["xdg-mime", "default", desktopId,
                                         "x-scheme-handler/http", "x-scheme-handler/https"]
            setBrowserDefault.running = true
        }
        function readOs(text) {
            for (const line of text.split("\n")) {
                if (!line.startsWith("PRETTY_NAME=")) continue
                let value = line.slice(12).trim()
                if (value.startsWith('"') && value.endsWith('"')) value = value.slice(1, -1)
                operatingSystem = value
                return
            }
        }
        function stopDiscovery() {
            if (discoveryRequested && controls.adapter) controls.adapter.discovering = false
            discoveryRequested = false
            discoveryTimeout.stop()
        }
        function readDisk(text) {
            const lines = text.trim().split("\n")
            if (lines.length < 2) return
            const fields = lines[lines.length - 1].trim().split(/\s+/)
            if (fields.length < 6) return
            const total = Number(fields[1]), free = Number(fields[3])
            if (total > 0 && free >= 0)
                diskSummary = (free * 1024 / 1e9).toFixed(1) + " GB free of " + (total * 1024 / 1e9).toFixed(1) + " GB"
        }
        function readTime(text) {
            const values = {}
            for (const line of text.trim().split("\n")) {
                const index = line.indexOf("=")
                if (index >= 0) values[line.slice(0, index)] = line.slice(index + 1)
            }
            timezone = values.Timezone || ""
            timeSync = values.NTP === "yes" ? (values.NTPSynchronized === "yes" ? "Automatic time is synchronized" : "Automatic time is enabled") : values.NTP === "no" ? "Automatic time is off" : ""
        }
        readonly property var wifiDevice: Models.values(Networking.devices).find(d => d.type === DeviceType.Wifi) || null
        readonly property var wifiNetworks: wifiDevice ? Models.values(wifiDevice.networks) : []
        readonly property var bluetoothDevices: controls.adapter ? Models.values(controls.adapter.devices) : []
        readonly property var audioOutputs: Pipewire.ready ? Models.values(Pipewire.nodes).filter(n => n.audio && !n.isStream && n.isSink) : []
        readonly property var audioInputs: Pipewire.ready ? Models.values(Pipewire.nodes).filter(n => n.audio && !n.isStream && !n.isSink) : []
        function updateWifiScan() {
            if (wifiDevice) wifiDevice.scannerEnabled = page === "Network and internet" && !!controls.wifi
        }
        onWifiDeviceChanged: updateWifiScan()
        onPageChanged: {
            settingsScroll.contentY = 0
            updateWifiScan()
            if (page !== "Connected devices") stopDiscovery()
            if (page === "Storage") diskInfo.running = true
            if (page === "Date and time") timeInfo.running = true
            if (page === "System") { kernelInfo.running = true; osInfo.reload() }
            if (page === "Apps") refreshBrowserDefaults()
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
            id: settingsScroll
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
                        : win.page === "Connected devices" ? "Manage paired Bluetooth devices or look for nearby devices. Pairing and USB settings are still being integrated."
                        : win.page === "Display" ? "Orientation, sleep and external display settings are still being integrated."
                        : win.page === "Sound and vibration" ? "Select an available output or input. Vibration settings are still being integrated."
                        : win.page === "Battery and power" ? "Charging and power management settings are still being integrated."
                        : win.page === "Apps" ? "Installed applications from desktop entries. Browser defaults use the desktop MIME association. Uninstall and permissions are still being integrated."
                        : win.page === "System" ? "Device information. Updates, backup and recovery are still being integrated."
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
                Tile {
                    width: parent.width
                    visible: win.page === "Connected devices" && !!controls.bluetooth && !!controls.adapter
                    icon: "search"; text: win.discoveryRequested ? "Stop looking" : "Find nearby devices"
                    subtext: win.discoveryRequested ? "Searching for 30 seconds" : "Search for Bluetooth devices"
                    onClicked: {
                        if (win.discoveryRequested) win.stopDiscovery()
                        else if (controls.adapter && !controls.adapter.discovering) {
                            win.discoveryRequested = true
                            controls.adapter.discovering = true
                            discoveryTimeout.restart()
                        }
                    }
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
                TypeText {
                    width: parent.width
                    visible: win.page === "Connected devices" && win.discoveryRequested
                    role: "label"
                    text: "Nearby devices (pairing coming soon)"
                }
                Repeater {
                    model: win.page === "Connected devices" && win.discoveryRequested ? win.bluetoothDevices.filter(d => !d.paired) : []
                    delegate: ListRow {
                        required property var modelData
                        width: content.width
                        icon: "bluetooth"
                        title: modelData.name || "Bluetooth device"
                        subtitle: "Pairing is not available yet"
                    }
                }
                Repeater {
                    model: win.page === "Apps" ? win.installedApps : []
                    delegate: ListRow {
                        required property var modelData
                        width: content.width
                        icon: "grid"
                        title: modelData.name
                        subtitle: "Installed application"
                    }
                }
                Column {
                    width: parent.width
                    spacing: 8
                    visible: win.page === "Apps"
                    TypeText { role: "label"; text: "Default browser" }
                    TypeText {
                        width: parent.width
                        visible: win.browsers.length === 0
                        role: "body"
                        wrapMode: Text.Wrap
                        text: "No installed application declares itself as a web browser. Install a browser to choose a default."
                    }
                    Repeater {
                        model: win.browsers
                        delegate: ListRow {
                            required property var modelData
                            width: content.width
                            title: modelData.name
                            subtitle: {
                                const id = modelData.id.endsWith(".desktop") ? modelData.id : modelData.id + ".desktop"
                                return id === win.httpDefault && id === win.httpsDefault
                                    ? "Current default for web links" : "Tap to set as default for web links"
                            }
                            onClicked: win.chooseBrowser(modelData.id)
                        }
                    }
                    TypeText {
                        width: parent.width
                        visible: win.page === "Apps" && win.browserStatus !== ""
                        role: "body"
                        text: win.browserStatus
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
                    visible: win.page === "Sound and vibration"
                    role: "label"
                    text: "Output devices"
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Sound and vibration" && win.audioOutputs.length === 0
                    role: "body"
                    text: "No output devices available"
                }
                Repeater {
                    model: win.page === "Sound and vibration" ? win.audioOutputs : []
                    delegate: ListRow {
                        required property var modelData
                        width: content.width
                        icon: "volume"
                        title: modelData.description || modelData.nickname || modelData.name
                        subtitle: Pipewire.defaultAudioSink === modelData ? "Current output" : "Tap to prefer this output"
                        onClicked: Pipewire.preferredDefaultAudioSink = modelData
                    }
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Sound and vibration"
                    role: "label"
                    text: "Input devices"
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Sound and vibration" && win.audioInputs.length === 0
                    role: "body"
                    text: "No input devices available"
                }
                Repeater {
                    model: win.page === "Sound and vibration" ? win.audioInputs : []
                    delegate: ListRow {
                        required property var modelData
                        width: content.width
                        icon: "mic"
                        title: modelData.description || modelData.nickname || modelData.name
                        subtitle: Pipewire.defaultAudioSource === modelData ? "Current input" : "Tap to prefer this input"
                        onClicked: Pipewire.preferredDefaultAudioSource = modelData
                    }
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Battery and power" && status.battery >= 0
                    role: "title"
                    text: "Battery  " + status.battery + "%"
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Storage" && win.diskSummary !== ""
                    role: "title"
                    text: win.diskSummary
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Date and time" && win.timezone !== ""
                    role: "title"
                    text: "Time zone: " + win.timezone
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "Date and time" && win.timeSync !== ""
                    role: "body"
                    text: win.timeSync
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "System" && win.operatingSystem !== ""
                    role: "title"
                    text: win.operatingSystem
                }
                TypeText {
                    width: parent.width
                    visible: win.page === "System" && win.kernel !== ""
                    role: "body"
                    wrapMode: Text.Wrap
                    text: win.kernel
                }
            }
        }
    }
}
