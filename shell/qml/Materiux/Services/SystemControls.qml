// SPDX-License-Identifier: GPL-3.0-or-later
// Live values and actions for the quick settings, each from its system
// service. A value with no source is undefined (toggles) or -1 (levels),
// and the panel hides that control; nothing is shown as if it worked.
//   Wi-Fi       NetworkManager (Quickshell.Networking)
//   Bluetooth   BlueZ default adapter
//   Volume      PipeWire default sink
//   Brightness  the backlight's sysfs files, when the session user may
//               write them (a udev rule gives the video group access)
//   Media       the first MPRIS player
import QtQuick
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import "Models.js" as Models

QtObject {
    id: root

    // Wi-Fi: the radio switch, and whether a network is connected.
    readonly property var wifi: Networking.backend === NetworkBackendType.NetworkManager
                                ? Networking.wifiEnabled : undefined
    function toggleWifi() { if (wifi !== undefined) Networking.wifiEnabled = !Networking.wifiEnabled }

    readonly property var adapter: Models.get(Bluetooth, "defaultAdapter", null)
    readonly property var bluetooth: adapter ? adapter.enabled : undefined
    function toggleBluetooth() { if (adapter) adapter.enabled = !adapter.enabled }

    readonly property var sink: Pipewire.ready ? Pipewire.defaultAudioSink : null
    property PwObjectTracker sinkTracker: PwObjectTracker { objects: root.sink ? [root.sink] : [] }
    readonly property int volume: sink && sink.ready && sink.audio ? Math.round(sink.audio.volume * 100) : -1
    function setVolume(percent) {
        if (sink && sink.ready && sink.audio) sink.audio.volume = Math.max(0, Math.min(100, percent)) / 100
    }

    readonly property var player: Models.values(Mpris.players)[0] || null
    readonly property var media: player ? { title: player.trackTitle || player.identity,
                                            artist: player.trackArtist || "",
                                            playing: player.isPlaying } : null
    function playPause() { if (player && player.canTogglePlaying) player.togglePlaying() }

    // Brightness. The device is found once; the level is read again each
    // time the panel opens (sysfs files do not report changes). The
    // floor keeps the panel from being switched off by the slider.
    property string backlight: ""
    property bool backlightWritable: false
    readonly property int brightnessFloor: 5
    readonly property int brightness: backlightWritable && maxRaw > 0 ? Math.round(raw * 100 / maxRaw) : -1
    property int raw: 0
    property int maxRaw: 0
    function refresh() { if (backlight !== "") current.reload() }
    function setBrightness(percent) {
        if (brightness < 0) return
        const p = Math.max(brightnessFloor, Math.min(100, Math.round(percent)))
        const value = Math.round(p * maxRaw / 100)
        raw = value
        current.setText(String(value))
    }

    property Process findBacklight: Process {
        command: ["ls", "/sys/class/backlight"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const name = text.split("\n").filter(s => s !== "")[0] || ""
                if (name === "") return
                root.backlight = "/sys/class/backlight/" + name
                root.checkWritable.running = true
            }
        }
    }
    property Process checkWritable: Process {
        command: ["test", "-w", root.backlight + "/brightness"]
        onExited: code => root.backlightWritable = code === 0
    }
    property FileView maximum: FileView {
        path: root.backlight === "" ? "" : root.backlight + "/max_brightness"
        onLoaded: root.maxRaw = parseInt(text()) || 0
    }
    property FileView current: FileView {
        path: root.backlight === "" ? "" : root.backlight + "/brightness"
        atomicWrites: false
        onLoaded: root.raw = parseInt(text()) || 0
        onSaveFailed: { console.warn("materiux: brightness not written"); root.backlightWritable = false }
    }
}
