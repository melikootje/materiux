// SPDX-License-Identifier: GPL-3.0-or-later
// Running applications as a horizontal, snapping strip (Revision 3.2:
// horizontal app browsing happens inside the Gesture Deck). Items are
// 23 % of the width so the next one peeks in; opens with the focused app
// in view (scrolling only if it isn't); arrow keys move between apps.
// model: [{ id, name, icon, source, tone, android, running, focused }]
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

ListView {
    id: root
    property real itemFraction: 0.23
    signal activated(string appId)

    orientation: ListView.Horizontal
    snapMode: ListView.SnapToItem
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    spacing: 4
    implicitHeight: 98
    keyNavigationEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.List
    Accessible.name: "Running applications"

    function focusedIndex() {
        for (let i = 0; i < count; i++)
            if (model[i] && model[i].focused) return i
        return -1
    }
    // Bring the focused app into view, scrolling only if it is out of view.
    // Computed from the geometry rather than with positionViewAtIndex, which
    // uses item positions that are stale while the strip is first laid out.
    // Re-run on every resize until the user scrolls.
    property bool userScrolled: false
    function showFocused() {
        const i = focusedIndex()
        if (i < 0 || width <= 0) return
        currentIndex = i
        const itemWidth = width * itemFraction
        const left = i * (itemWidth + spacing)
        const right = left + itemWidth
        const maxX = Math.max(0, count * (itemWidth + spacing) - spacing - width)
        contentX = originX + Math.min(maxX, right > width ? right - width : 0)
    }
    onMovementStarted: userScrolled = true
    onModelChanged: userScrolled = false
    onWidthChanged: if (!userScrolled) Qt.callLater(showFocused)
    onCountChanged: if (!userScrolled) Qt.callLater(showFocused)

    delegate: AppIcon {
        required property var modelData
        width: root.width * root.itemFraction
        name: modelData.name
        icon: modelData.icon || "grid"
        source: modelData.source || ""
        tone: modelData.tone || Theme.toneFor(modelData.name)
        android: !!modelData.android
        running: modelData.running !== false
        focused: !!modelData.focused
        onClicked: root.activated(modelData.id)
    }
}
