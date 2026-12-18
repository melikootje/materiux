# Compositor bridge contract (M5 draft)

`org.materiux.Compositor1.xml` is the proposed shell-facing D-Bus contract
for the `WindowManager` API in `shell/qml/Materiux/Wm/`. It describes the
development shell's existing operations, not a running or installed service.
The production broker remains to be implemented in Rust, followed by a
Quickshell adapter. MangoWM's direct `mmsg` adapter remains development-only.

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
