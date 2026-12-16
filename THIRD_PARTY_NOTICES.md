# Third-party notices

Materiux includes code from other projects. Their licences and attribution
are kept with the code; this file lists them in one place.

| Path | Origin | Licence | Notes |
| --- | --- | --- | --- |
| `hardware/omamobile/` | [Omamobile](https://github.com/derekross/omamobile) by Derek Ross and contributors, revision `f4d7e3c2c99da70cd96ea378f788aadceb64f390` | MIT (`hardware/omamobile/LICENSE`), with per-file SPDX headers: GPL-2.0 kernel patches and board overlays, Apache-2.0 bootctl port, GPL-3.0-or-later keyboard layouts | Imported with full history; see `hardware/omamobile/IMPORT.md`. Patched package sources (libfprint, libcamera, neard, mesa, lpac) keep their upstream licences. |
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

A full licence scan of the imported tree is an open Milestone 2 task.
