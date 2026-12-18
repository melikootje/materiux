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
- `touch.py`: virtual uinput touchscreen (root) for pre-checking gestures
  through the real input path: `swipe`, `path` (up and back), `tap`, in
  panel pixels.
- `attended.sh`: the attended session (root, `systemd-run`): MangoWM
  wl-only, `shell/session`, squeekboard and `guide/shell.qml`,
  a card that walks the tester through the checks and records Pass /
  Fail / Skip; does the two root actions it asks for (one checked
  suspend, the measurement). Waydroid is off by default after a high-CPU
  thermal run; use `systemd-run -E M4_START_WAYDROID=1 --unit=m4-attended
  --collect /home/meliko/m4/attended.sh` only for a controlled Android
  check, and stop Waydroid afterwards.
- `measure.sh <dir>`, `anim.qml`, `switch.qml`: unplugged comparison of
  MangoWM wl-only and Sway (power, GPU busy, RSS, frame intervals, switch
  latency); method and limits in `docs/M4_COMPOSITOR_QUALIFICATION.md`.
- `../suspend/cycle.sh <cycles> <seconds> <log>`: s2idle cycles, each
  checked for entry, exit, the success counter, brcmfmac errors and Wi-Fi.
- `resize-capture.sh <dir>`: evidence for the keyboard flicker: every
  composited frame (`wf-recorder`) plus Typing test's `WAYLAND_DEBUG`
  while the keyboard opens and closes three times.
