// SPDX-License-Identifier: GPL-3.0-or-later
// Type styles (reference §1). TypeText.qml applies one by name.
pragma Singleton
import QtQuick

QtObject {
    readonly property string family: "sans-serif"
    readonly property int emphasis: 650
    readonly property var styles: ({
        clock:      { size: 45, weight: 650, spacing: -3,   lineHeight: 1.12, muted: false, upper: false },
        value:      { size: 28, weight: 650, spacing: -1,   lineHeight: 1.2,  muted: false, upper: false },
        appTitle:   { size: 25, weight: 650, spacing: -0.7, lineHeight: 1.2,  muted: false, upper: false },
        sheetTitle: { size: 23, weight: 650, spacing: -0.7, lineHeight: 1.2,  muted: false, upper: false },
        body:       { size: 14, weight: 400, spacing: 0,    lineHeight: 1.4,  muted: false, upper: false },
        label:      { size: 12, weight: 400, spacing: 0,    lineHeight: 1.3,  muted: false, upper: false },
        small:      { size: 11, weight: 400, spacing: 0,    lineHeight: 1.3,  muted: true,  upper: false },
        eyebrow:    { size: 10, weight: 650, spacing: 1.3,  lineHeight: 1.3,  muted: true,  upper: true  },
        status:     { size: 12, weight: 650, spacing: 0,    lineHeight: 1.2,  muted: false, upper: false }
    })
    function style(name) { return styles[name] || styles.body }
}
