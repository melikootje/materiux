# Materiux UX prototype (Revision 3.2)`materiux-prototype.html`: the owner's interactive prototype, the
**authoritative visual and behavioural reference** for the shell, together
with [SHELL_UX_SPEC](../../docs/SHELL_UX_SPEC.md). Revision 3.2 is the
baseline.

History: added 2026-12-17 as the owner supplied it (Revision 3, SHA-256
`03d7e7557d89f834a9482e949bc0ea9943279a6b8766f8c68225abd46c0ed9bd`, commit
`113423a`); revised the same day at the owner's request to Revision 3.2:
one upward swipe with three stages (dock, Gesture Deck, desktop)
committed on release, with cancellation and a stage indicator;
horizontal edge switching and swipe-and-hold removed; running apps
browsed sideways inside the Gesture Deck; sheet tiles that shrink in
narrow frames. Look and everything else unchanged.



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

## Visual Revision 3.3

Since 2026-12-18 the prototype carries a second stylesheet
(`<style id="visual-3-3">`) that restyles it to
[Visual Design Revision 3.3](../../docs/VISUAL_DESIGN.md): flat, expressive,
dark first. The markup, gestures and behaviour of Revision 3.2 are
unchanged; the original stylesheet is still there, overridden.
