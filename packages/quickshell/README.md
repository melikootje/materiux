# quickshell (Materiux build)

Arch Linux's `quickshell` 0.3.2-1 packaging (0BSD), rebuilt for aarch64
against Qt 6.12.1. See the header of `PKGBUILD` for what differs.

**Why.** Quickshell builds against Qt's private API, which can change
between Qt patch releases. ALARM's 0.3.2-1 was built against Qt 6.12.0,
and the phone has Qt 6.12.1, so `qs` warns at every start:

> Quickshell was built against Qt 6.12.0 but the system has updated to
> Qt 6.12.1 without rebuilding the package.

No crash attributable to this had been seen on the phone; the rebuild
removes the mismatch rather than fixing an observed fault.

**Build.** It depends on `qt6-base`, so build it in the same run as
`packages/qt6-base`, or after it, so that our 6.12.1-2.2 is in the
build-time repository:

    tools/build-packages packages/qt6-base packages/quickshell

**Build status (2026-12-18).** `quickshell-0.3.2-1.1-aarch64.pkg.tar.zst`
was built on the owner's Linux PC. SHA-256:
`f1f72e480449318009954e1225d2fe5c41e7ee609935eba749bd864c9b7aeb5a`.
The same hash was checked after staging it in the phone's pacman cache.
**Installed (2026-12-18)** together with `qt6-base` 6.12.1-2.2 in one
`pacman -U` (see `packages/qt6-base/README.md`). `qs --version` reports
"distributed by Materiux", and the attended session's shell and guide
started without the Qt 6.12.0 warning or any other warning. ALARM's
signed 0.3.2-1 stays in the phone's cache for rollback.

**Drop it** once ALARM ships a Quickshell built against the Qt it ships.
