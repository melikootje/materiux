// SPDX-License-Identifier: GPL-3.0-or-later
// A staggered reveal (Revision 3.3.1 §6): play(items) fades each item in
// and lifts it `distance` px into place, one after another. Used when a
// sheet opens and when the desktop comes back. It moves the items through
// an extra Translate and their opacity, never their layout, and leaves
// them exactly as they were. Off with reduced motion.
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

QtObject {
    id: root
    property int interval: Motion.stagger
    property int duration: Motion.staggerItem
    property real distance: Motion.staggerDistance
    property int initialDelay: interval

    function play(items) {
        for (let i = 0; i < items.length; i++) {
            const item = items[i]
            if (!item || !item.visible || item.height <= 1) continue
            if (Motion.reduced) { item.opacity = 1; continue }
            const a = itemIn.createObject(root, { target: item, delay: root.initialDelay + i * root.interval }) as SequentialAnimation
            a.finished.connect(a.destroy)
            a.start()
        }
    }
    function children(parentItem) {
        const list = []
        for (let i = 0; i < parentItem.children.length; i++) list.push(parentItem.children[i])
        return list
    }

    readonly property Component itemIn: Component {
        SequentialAnimation {
            id: anim
            property Item target
            property int delay: 0
            readonly property Translate shift: Translate {}
            function without(t) {
                const list = []
                for (let i = 0; i < t.length; i++) if (t[i] !== anim.shift) list.push(t[i])
                return list
            }
            ScriptAction {
                script: {
                    anim.target.opacity = 0
                    anim.shift.y = root.distance
                    const list = anim.without(anim.target.transform)
                    list.push(anim.shift)
                    anim.target.transform = list
                }
            }
            PauseAnimation { duration: anim.delay }
            ParallelAnimation {
                NumberAnimation {
                    target: anim.target; property: "opacity"; to: 1
                    duration: root.duration
                    easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized
                }
                NumberAnimation {
                    target: anim.shift; property: "y"; to: 0
                    duration: root.duration
                    easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized
                }
            }
            ScriptAction { script: anim.target.transform = anim.without(anim.target.transform) }
        }
    }
}
