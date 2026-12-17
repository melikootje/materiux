// SPDX-License-Identifier: GPL-3.0-or-later
// A tonal card (the prototype's .card): surface, radius 22, padding 13.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    default property alias content: column.data
    property real padding: Space.cardPadding
    property alias spacing: column.spacing

    color: Theme.surface
    radius: Radius.card
    implicitHeight: column.implicitHeight + 2 * padding
    implicitWidth: column.implicitWidth + 2 * padding

    Column {
        id: column
        x: root.padding
        y: root.padding
        width: root.width - 2 * root.padding
    }
}
