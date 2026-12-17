# M4 compositor test files

Copied to `/home/meliko/m4/` on the test phone; every client and compositor
runs as the owner's user through seatd. Results and the reasoning are in
`docs/M4_COMPOSITOR_QUALIFICATION.md`.

- `app.qml`, `app2.qml`: plain Qt Quick windows (the "applications").
- `lock/shell.qml`: Quickshell `WlSessionLock` client; `M4_UNLOCK_AFTER=<s>`
  unlocks after that many seconds, unset stays locked.
- `lock/keys.qml`: lock surface that logs the keys it receives (synthetic
  input test with `wtype`).
- `edge/shell.qml`: the Materiux bottom-edge strip as a 15 px overlay layer
  surface with no exclusive zone.
- `locktest.sh <wayland display>`: exclusive ownership, takeover, fail
  closed and recovery, with captures.
- `mango-suite.sh <mango binary> <label> [config]`: the whole MangoWM suite.
- `mango/config.conf`: monocle, borderless, gapless, no animations or
  bindings, `monocle_tab_mode=0`, `allow_lock_transparent=0`.
  `mango/config-scenefx.conf` adds the SceneFX-only keys (all off) for
  builds with SceneFX.
- `sway/config`: tabbed, no borders or title bars, no bindings.
