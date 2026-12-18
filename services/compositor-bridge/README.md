# Compositor bridge contract (M5 draft)

`org.materiux.Compositor1.xml` is the proposed shell-facing D-Bus contract
for the `WindowManager` API in `shell/qml/Materiux/Wm/`. The development
shell still uses MangoWM's `mmsg` directly; a Quickshell adapter for this
service is the next step.

## The broker (`materiux-compositor-bridged`, first increment)

A Rust service (zbus, tokio) in this directory serves the contract over
MangoWM's IPC socket. It speaks Mango's line protocol itself (one request
per connection; `watch all-clients` and `watch all-tags` streams) rather
than running `mmsg`.

- **Callers:** every method, reads included (window titles are private),
  checks the caller's UID through the bus daemon
  (`GetConnectionUnixUser`) against `--allow-uid`. No UID is allowed by
  default.
- **Arguments:** a window ID must be a decimal, non-zero u32 that is in
  the current window list; a workspace must be in `1..=--workspaces`
  (the desktop tag is not a workspace); layouts are an allowlist,
  `focused` → Mango `monocle` and `split` → `tile`. `float` is refused as
  `NotSupported`, because Mango has no floating layout, only floating
  windows. Each request becomes one fixed dispatch line built from
  validated numbers and constants; no caller text reaches the compositor.
- **Lock:** state-changing methods are refused while logind's
  `LockedHint` is true for `--lock-session`, and also when that cannot be
  read (fail closed). `--no-lock-source` must be given explicitly to run
  without one; it logs a warning. LockedHint is set by the locker, so this
  is a refusal signal, not a boundary.
- **State:** snapshots come from the watch streams. When a stream ends
  (compositor restart), the state is cleared and the capabilities turn
  false until it is back; signals tell clients to reread.
- **Errors:** `org.materiux.Compositor1.Error.` + `AccessDenied`,
  `Locked`, `InvalidArgs`, `NotSupported`, `Unavailable` (no compositor
  connection) or `Failed` (the compositor refused).

```
materiux-compositor-bridged --session --allow-uid 1000 --no-lock-source
```

**Not a security boundary yet.** Mango creates its socket
`$XDG_RUNTIME_DIR/mango-<pid>.sock` with the default mode and checks no
peer credentials, so every process of the session user can still drive
the compositor directly. The boundary needs the compositor to answer IPC
only from the broker's UID (SO_PEERCRED) or an inherited descriptor, and
the broker to run as its own UID on the system bus with a bus policy.
Neither exists yet.

The broker must own the compositor control connection. The compositor must
restrict IPC to the broker's UID or give it an inherited socket descriptor;
the shell and applications must have no direct control socket. The broker
must authorize callers and refuse state-changing requests while locked.
No QML client may decide that lock state alone makes a request safe. See
`docs/M4_COMPOSITOR_QUALIFICATION.md` ("Privileges by function") and
`docs/ARCHITECTURE.md` §4–5.

The window and workspace dictionaries use the names and types documented
in `WindowManager.qml`: IDs and titles are strings; `workspace`, `index`
and `windows` are unsigned integers; `focused`, `visible`, and `active` are
booleans. Capability keys are `enumerate`, `activate`, `close`, `desktop`,
`workspaces`, `moveToWorkspace`, `layouts`, and `events`. A broker must
reject unsupported methods with a D-Bus error rather than acknowledge a
request it cannot perform. Change signals tell the client to reread a
complete snapshot so a restart can recover state without trusting a stream
of incremental events.

The first implementation should use only the qualified compositor's
capabilities. Window IDs are opaque and become invalid after a compositor
restart. Layout names must be an allowlist, not forwarded as arbitrary IPC
text. App launch, synthetic input, capture, orientation, and locking are
outside this narrow draft interface; each needs its own threat review
before it is exposed.
