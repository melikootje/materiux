// SPDX-License-Identifier: GPL-3.0-or-later
// Text in one of the type styles of Materiux.Theme.Type.
import QtQuick
import Materiux.Theme

Text {
    property string role: "body"
    property bool muted: Type.style(role).muted
    readonly property var typeStyle: Type.style(role)

    font.family: Type.family
    font.pixelSize: typeStyle.size
    font.weight: typeStyle.weight
    font.letterSpacing: typeStyle.spacing
    font.capitalization: typeStyle.upper ? Font.AllUppercase : Font.MixedCase
    lineHeight: typeStyle.lineHeight
    color: muted ? Theme.surfaceContentMuted : Theme.surfaceContent
    elide: Text.ElideRight
}
