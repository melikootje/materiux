# Roadmap

Status as of 2026-12-16. Evidence levels used below: **inspected**
(source read), **built**, **automated tests**, **virtualised**,
**on device**, **qualified**. Nothing has reached "built" yet.

Every milestone ships: implementation, tests, acceptance results, known
limitations, recovery/rollback notes and updated docs.

## M0 — Foundation evaluation · *done (inspection level)*

Done (inspected): Omamobile, DanctNIX, Kupfer, Catacomb builder, ALARM,
Catacomb and Phoc protocol surfaces; pins recorded; provenance inventory
v1; the eight initial documents.

ADR-0001 accepted 2026-12-16. Carried into M2: licence scan of imported
paths; kernel branch audit; Mesa patch upstream check.

## M1 — Architecture selection · *in progress*

Done: ADR-0001 accepted; [ADR-0002](adr/0002-packages-repositories-channels.md)
(names, versions, repositories, channels); [SIGNING](SIGNING.md) procedure;
[IMAGE_BUILDER](IMAGE_BUILDER.md) design; verified rootfs fetch (signature
checked locally); builder container, package build script, `materiux-base`,
CI workflow.

Remaining: CI green on GitHub's arm64 runner; key ceremony (owner);
repository hosting choice.

## M2 — Omamobile hardware extraction · *in progress*

[HARDWARE_PORTING_PLAN](HARDWARE_PORTING_PLAN.md): history-preserving
import, coupling fixes C1–C9, rebuild of patched forks against ALARM.
Exit: all hardware packages **built** in CI.

Done: history-preserving import; C1–C5 and C9; 16 packages built in CI run
49916133035, all passing `check-built-packages` (status table in the porting
plan §7), including gnss, the modem chain and speaker-tuning (opt-in) with
bionic helpers built from source with the pinned Android NDK in the CI
`bionic` job (owner accepted Google's NDK terms). Owner-side build for
`materiux-fingerprint` designed and documented
([OWNER_BUILD_FINGERPRINT](OWNER_BUILD_FINGERPRINT.md)), not run yet. Kernel
built in CI from the pinned tag (run 49905024362) and packaged; Mesa
rebased onto ALARM's 26.3.2 (3 of 10 patches left) and built (run
49924945885). Boot files (pinned initramfs packages, our own splash) moved
to M3. Licence scan done (`tools/licence-scan`, in CI; THIRD_PARTY_NOTICES).
Kernel audit, first pass: [KERNEL_AUDIT](KERNEL_AUDIT.md). Open: running
the fingerprint owner build; raising K1 (licence) upstream. Nothing is tested on a device.

## M3 — Independent device bring-up

Barebones image: kernel, rootfs, pacman, systemd, firmware (extracted on the
user's machine), NetworkManager, SSH over USB, diagnostics, installer and
recovery tooling. No Omarchy, Hyprland or Aquamarine anywhere in the image
manifest. Exit: headless acceptance table **on device**.

Progress (built in CI, nothing on a device): release boot files for cheetah
(initramfs with verified Alpine packages and our own splash, dtbo,
overlays), packaged in `materiux-device-cheetah`. Open: C6 first-boot
service, C8 image package lists and image builder, kernel fragment K2/K3,
and everything that needs the phone.

## M4 — Compositor qualification

Catacomb and Phoc test sessions on the M3 image. Gates (pass/fail, before
scoring): rendering, touch, `ext-session-lock-v1` lock, Waydroid basic
apps. Then the weighted score (hardware 25, Quickshell/Wayland 20,
Waydroid 20, stability 15, animation 10, power 10). Known gaps going in:
Phoc lacks session-lock; Catacomb lacks toplevel management. ADR-0002.

## M5 — Shell foundation

Quickshell session, compositor-bridge service and adapter, design tokens,
app launching, D-Bus service skeletons.

## M6 — Material 3 Expressive design system

Colour (audited Material colour implementation), shapes, motion, type,
accessibility variants, component showcase + tests.

## M7 — Complete mobile experience

Launcher, notifications, quick settings, gestures, lock screen, overview,
widgets, settings app.

## M8 — Waydroid integration

Unified app discovery, per-app windows, notifications, clipboard,
permissions, management UI.

## M9 — Native applications and system services

Telephony/SMS/contacts/camera/etc. selection; Flatpak + portals.

## M10 — Desktop convergence

Landscape/tablet layouts, keyboard and mouse, external display **only after
the Pixel 7 Pro's USB-C display capability is verified**.

## M11 — Hardware, security and performance qualification

Accessibility, security review, battery, thermal, cellular, suspend.
Emergency calling qualification by an approved procedure (never live
emergency test calls).

## M12 — Independent release

Signed images and repos, update + rollback, recovery images, governance
documents, known limitations.

## Not claimed

No milestone above implies primary-phone suitability. Omamobile itself
reports that emergency calls do not work on cheetah today.
