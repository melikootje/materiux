# Third-party notices

Materiux includes code from other projects. Their licences and attribution
are kept with the code; this file lists them in one place.

| Path | Origin | Licence | Notes |
| --- | --- | --- | --- |
| `hardware/omamobile/` | [Omamobile](https://github.com/derekross/omamobile) by Derek Ross and contributors, revision `f4d7e3c2c99da70cd96ea378f788aadceb64f390` | MIT (`hardware/omamobile/LICENSE`), with per-file SPDX headers (scan below): Apache-2.0 bootctl port (`omamobile-bootctl.c`), GPL-2.0-only board overlay (`cheetah-m1-overlay.dts`), LGPL-2.1-or-later libfprint driver and libcamera patches, 0BSD PKGBUILDs derived from Arch | Imported with full history; see `hardware/omamobile/IMPORT.md`. Patched package sources (libfprint, libcamera, neard, mesa, lpac) keep their upstream licences. |
| `tools/install-phone` | Adapted from Omamobile's `tools/install-phone` (same authors and revision as above) | MIT (header in the file; `hardware/omamobile/LICENSE`) | Phone checks, vendor ramdisk rewrite, debugfs writes and flash guard follow the original; the header lists what changed. |
| `distribution/keys/archlinuxarm.gpg` | Arch Linux ARM `archlinuxarm-keyring` 20240419-2 | public keys, distributed by Arch Linux ARM | Used only to verify the ALARM root filesystem. |

Not included: proprietary vendor binaries (GNSS, fingerprint HAL, modem,
speaker protection). They are extracted on the owner's machine from the
owner's own factory image and never committed or redistributed.

Built with Google's Android NDK: the bionic helpers in `materiux-gnss`
(`omamobile-fp-shim.so`, `stubs/*.so`) and `materiux-speaker-tuning`
(`omamobile-waves-host`) are compiled from this repository's sources with
the NDK release pinned in `hardware/omamobile/tools/ndk.lock` (r30,
30.0.16248370, SHA-256 and size checked), by `tools/build-bionic` in CI. The
project owner accepted Google's NDK terms
(https://developer.android.com/ndk/downloads) for that download. The NDK
itself is not committed, not redistributed and not part of any package; the
helpers link only against the NDK's bionic stub libraries (libc, libdl),
which resolve to the phone's own at run time. The NDK's compiler runtime
(Apache-2.0 with LLVM exception) may be linked into them.

## Licence scan of the import

`tools/licence-scan` (run by `tests/static-checks` on every push) counts
the SPDX identifiers in every tracked file under `hardware/omamobile` and
fails on any file that needs one and has none, unless
`provenance/licence-exceptions.txt` lists it with its licence and reason.
Result on 2026-12-16 (570 tracked files; 8 symlinks skipped): MIT 431; LGPL-2.1-or-later 7 (libcamera
patches); CC0-1.0 5; 0BSD 5 (PKGBUILDs from Arch); GPL-2.0-only 2 (the M1
board overlay and its notes); Apache-2.0 1; 6 listed exceptions; 105 files
that need no tag (patches, LICENSE and version files, documents, keys).
No file carries an unknown or incompatible licence.

Obligations to keep in mind when distributing packages:

- `lpac` is partly **AGPL-3.0-only** (with LGPL-2.1-only, GPL-2.0-only,
  CC0-1.0 and MIT parts). Its corresponding source must be available with
  every binary we distribute: the pinned upstream tarball plus our
  `packages/lpac` directory. We do not modify it to offer a network
  service, so the AGPL's network clause does not apply today.
- The GPL and LGPL packages (`neard`, `libfprint`, `libcamera`, the
  kernel) carry the same source obligation; the repository and the
  pinned upstream sources satisfy it as long as both stay published.
- `omamobile-boot-update/avb/testkey_rsa4096.pem` is AOSP's public AVB
  *test* key (MIT/Apache-2.0). It protects nothing and must never be used
  as a release signing key (docs/SIGNING.md).
- The GPL-3.0-or-later squeekboard layouts the inventory lists belong to
  `omamobile-shell`, which was not imported.
