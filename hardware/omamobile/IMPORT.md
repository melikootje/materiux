# Omamobile import

This directory is a history-preserving import of the Pixel 7 Pro hardware
enablement from [Omamobile](https://github.com/derekross/omamobile)
(MIT; see `LICENSE` here and per-file SPDX headers).

| | |
| --- | --- |
| Upstream | https://github.com/derekross/omamobile |
| Imported revision | `f4d7e3c2c99da70cd96ea378f788aadceb64f390` (2026-12-15) |
| Method | `git filter-repo --paths-from-file IMPORT-PATHS --path-rename :hardware/omamobile/`, merged with `--allow-unrelated-histories` |
| History | 679 upstream commits, original authors kept |
| Verified | the imported tree was blob-identical to upstream's paths at that revision (567 files) before any local change |

The upstream layout is kept unchanged under this prefix, so Omamobile's
tools (`bin/omamobile`, `tools/*`) still resolve their paths relative to
this directory.

## Local changes

Every change on top of upstream is its own commit (`git log -- hardware/omamobile`
after the merge). Summary, by porting plan item
([HARDWARE_PORTING_PLAN](../../docs/HARDWARE_PORTING_PLAN.md) §3):

| Item | Change |
| --- | --- |
| C1 | Sensors: Hyprland auto-rotate removed; the iio-sensor-proxy service stays |
| C2 | Fingerprint: PAM service `materiux-lock-fingerprint` instead of Omarchy's |
| C3 | Device: `setup-system` comments no longer describe Omarchy's lifecycle |
| C4 | Device: no `[omamobile]` repository, mirrorlist or install scriptlet |
| C5 | Modem: IMS identity strings name Materiux (**not yet re-validated on a network**) |
| C9 | Package identities `omamobile-*` → `materiux-*` (by `tools/omamobile-rename`) |
| M3 | Device: `omamobile-bootctl` also writes devinfo 3.19 (December 2026 bootloader), checked against Google's boot HAL from the same factory image and on the phone |
| M3 | `linux-omamobile` `stage`/`install`: a Materiux patch series on the release tag (`KERNEL_PATCHES`, checked by patch-id, recorded in `SOURCE`, patches shipped); cheetah `device.conf` drops `SIMPLEFB_TRIG_CON` and `BRINGUP_PROBE` (both `/dev/mem`, refused under lockdown) |
| – | libfprint: neutral driver name; `pkgrel` 2.1 so ALARM's build cannot replace it |
| M3 | `tools/alpine-fetch.py` written by Materiux (Omamobile's was not imported): the initramfs's Alpine packages come only from `tools/alpine.lock`, made with `--lock`, which verifies the APKINDEX signatures with the pinned minirootfs's keys and each package's control hash; builds check every file's SHA-256 |
| M3 | C7: `bin/omamobile initramfs` no longer renders Omarchy's Plymouth logo; the early splash is only `SPLASH_BGRA_GZ`, which Materiux makes with `distribution/splash/make-splash` (`tools/build-boot-files`). `initramfs/init`: comment only |

Not changed yet (tracked): on-disk paths and unit names (`/usr/lib/omamobile`,
`/etc/omamobile`, `omamobile-*.service`); the kernel package name
`linux-omamobile`; directory names under `packages/`. `rootfs/`, `bin/` and
`tools/` are imported for reference and adaptation by our image builder;
they still describe Omamobile's Omarchy-based image and are not run by our
build.

## Syncing from upstream

`tools/omamobile-sync` lists upstream commits since the imported revision
that touch the imported paths. Review each, cherry-pick what applies (the
same filter-repo extraction from a fresh clone makes the commits apply
under this prefix), re-run `tools/omamobile-rename`, and update the
revision above and in `docs/upstream-pins.toml`.
