// SPDX-License-Identifier: GPL-3.0-or-later
// Type styles, Visual Design Revision 3.3 (docs/VISUAL_DESIGN.md §4):
// large, confident display type for time and values; plain sentence-case
// labels (no tracked capitals). Sizes are logical pixels.
pragma Singleton
import QtQuick

QtObject {
    readonly property string family: "sans-serif"
    readonly property int emphasis: 600
    readonly property var styles: ({
        display:    { size: 84, weight: 500, spacing: -4,   lineHeight: 0.92, muted: false, upper: false },
        clock:      { size: 84, weight: 500, spacing: -4,   lineHeight: 0.92, muted: false, upper: false },
        headline:   { size: 34, weight: 500, spacing: -1.2, lineHeight: 1.05, muted: false, upper: false },
        value:      { size: 34, weight: 500, spacing: -1.2, lineHeight: 1.05, muted: false, upper: false },
        appTitle:   { size: 25, weight: 600, spacing: -0.7, lineHeight: 1.2,  muted: false, upper: false },
        sheetTitle: { size: 30, weight: 500, spacing: -1,   lineHeight: 1.1,  muted: false, upper: false },
        title:      { size: 16, weight: 600, spacing: -0.2, lineHeight: 1.2,  muted: false, upper: false },
        body:       { size: 14, weight: 400, spacing: 0,    lineHeight: 1.4,  muted: false, upper: false },
        label:      { size: 13, weight: 500, spacing: 0,    lineHeight: 1.3,  muted: false, upper: false },
        small:      { size: 11.5, weight: 400, spacing: 0,  lineHeight: 1.3,  muted: true,  upper: false },
        eyebrow:    { size: 13, weight: 600, spacing: 0,    lineHeight: 1.3,  muted: true,  upper: false },
        status:     { size: 13, weight: 600, spacing: 0,    lineHeight: 1.2,  muted: false, upper: false }
    })
    function style(name) { return styles[name] || styles.body }
}
