// SPDX-License-Identifier: GPL-3.0-or-later
// The default wallpaper (.wall): the background colour with two soft
// radial glows, as in the prototype. Drawn on a Canvas so translucent
// gradients render the same on every scene-graph backend. User wallpapers
// and wallpaper-derived colour come later (spec §15).
import QtQuick
import Materiux.Theme

Canvas {
    id: root
    function rgba(c) { return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + c.a + ")" }
    function clear(c) { return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + ",0)" }
    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ctx.fillStyle = rgba(Theme.background)
        ctx.fillRect(0, 0, width, height)
        // In a 100x100 space stretched to the item, so the circles become the
        // prototype's ellipses (sized to the farthest corner).
        ctx.save()
        ctx.scale(width / 100, height / 100)
        const glows = [[98, 20, 126.5, 0.42, Theme.wallGlowA], [0, 90, 134.5, 0.5, Theme.wallGlowB]]
        for (const g of glows) {
            const grad = ctx.createRadialGradient(g[0], g[1], 0, g[0], g[1], g[2])
            grad.addColorStop(0, rgba(g[4]))
            grad.addColorStop(g[3], clear(g[4]))
            grad.addColorStop(1, clear(g[4]))
            ctx.fillStyle = grad
            ctx.fillRect(0, 0, 100, 100)
        }
        ctx.restore()
    }
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    Connections {
        target: Theme
        function onVariantChanged() { root.requestPaint() }
    }
}
