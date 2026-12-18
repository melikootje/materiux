// SPDX-License-Identifier: GPL-3.0-or-later
// Connectivity for the status area from Quickshell's Networking devices
// (NetworkManager backend). Pure, so it is tested without a bus.
.pragma library

// True when a Wi-Fi device is connected. `model` is Networking.devices (its
// `values` list; qmllint cannot see `values` on Quickshell's untyped model,
// so it is read here) or a plain list; `wifiType` is DeviceType.Wifi. The
// model is empty for about a second after start-up (it fills
// asynchronously): that reads as not connected, and the binding updates
// when the devices arrive.
function wifiConnected(model, wifiType) {
    const devices = !model ? [] : Array.isArray(model) ? model : (model.values || [])
    for (let i = 0; i < devices.length; i++) {
        const d = devices[i]
        if (d && d.type === wifiType && d.connected) return true
    }
    return false
}
