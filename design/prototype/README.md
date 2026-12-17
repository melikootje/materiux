# Materiux UX prototype (Revision 3)

`materiux-prototype.html`: the owner's interactive prototype, added
2026-12-17 unchanged (SHA-256
`03d7e7557d89f834a9482e949bc0ea9943279a6b8766f8c68225abd46c0ed9bd`), is
the **authoritative visual and behavioural reference** for the
shell, together with [SHELL_UX_SPEC](../../docs/SHELL_UX_SPEC.md)
(Revision 3). Both supersede all earlier interface concepts.

Open it in any browser; it is self-contained (no network, no external
files). The phone frame on the left is the reference; the "Interaction
lab" on the right is test shortcuts only, not part of the phone UI.

What it is and is not (its own words): applications, weather, metrics and
controls are simulations; it implements no Wayland, Waydroid, compositor
input arbitration, live capture or window management; gesture thresholds
are illustrative, not production values.

How the shell translates it into native QML, element by element, and what
each element needs from the system and the compositor:
[SHELL_PROTOTYPE_REFERENCE](../../docs/SHELL_PROTOTYPE_REFERENCE.md). The
shell is never this HTML in a WebView.

Licence: the file carries no licence notice; the owner states one before
it is distributed beyond this repository.
