// SPDX-License-Identifier: GPL-3.0-or-later
// Corner sizes, Visual Design Revision 3.3 (docs/VISUAL_DESIGN.md §3): the
// Material 3 Expressive corner scale plus the shell's named uses. Shapes are
// varied on purpose: pills and circles for actions, large or asymmetric
// corners for blocks, small inner corners where blocks meet in a group.
// `full` is clamped by Rectangle to a pill or circle.
pragma Singleton
import QtQuick

QtObject {
    // Scale
    readonly property real none: 0
    readonly property real xs: 4
    readonly property real s: 8
    readonly property real m: 12
    readonly property real l: 16
    readonly property real lIncreased: 20
    readonly property real xl: 28
    readonly property real xlIncreased: 32
    readonly property real xxl: 48
    readonly property real full: 1000

    // Uses
    readonly property real sheet: xlIncreased
    readonly property real block: xl              // a desktop widget's large corners
    readonly property real blockTight: m          // its one small corner, where it meets its neighbour
    readonly property real tile: lIncreased       // an inactive tonal button
    readonly property real tileActive: full       // selected: morphs to a pill
    readonly property real groupInner: s          // inner corners of a connected button group
    readonly property real dock: full
    readonly property real search: full
    readonly property real workspaceCard: xl
    readonly property real thumbnail: m
    readonly property real appIcon: full          // the app's shape is drawn by MorphShape
}
