# Materiux (working name)

An independent, mobile-first GNU/Linux distribution for the Google Pixel 7 Pro
(`cheetah`), planned as: Arch Linux ARM, Pixel hardware enablement imported
from Omamobile, Phoc (Catacomb the alternative), a new gesture-first
Quickshell shell in Material 3 Expressive ([SHELL_UX_SPEC](docs/SHELL_UX_SPEC.md):
applications own the screen, the shell owns the edges), Rust system
services and Waydroid.

**State:** Milestone 3 (device bring-up). A headless Materiux image runs
on a physical Pixel 7 Pro since 2026-12-17 (slot B, Android kept on slot
A); what works and what was checked is in the
[M3 device test plan](docs/M3_DEVICE_TEST_PLAN.md). No shell yet. The name
is provisional.

## Milestone 0 documents

| Document | Purpose |
| --- | --- |
| [FOUNDATION_EVALUATION](docs/FOUNDATION_EVALUATION.md) | DanctNIX vs Kupfer vs Catacomb builder vs ALARM; fork vs independent foundation |
| [adr/0001-foundation](docs/adr/0001-foundation.md) | The proposed decision |
| [HARDWARE_PROVENANCE](docs/HARDWARE_PROVENANCE.md) + [inventory.yaml](provenance/inventory.yaml) | What comes from where, under which licence |
| [M3_DEVICE_TEST_PLAN](docs/M3_DEVICE_TEST_PLAN.md) | Recovery preparation, then the device runs: what was checked on the phone, with evidence |
| [KERNEL_AUDIT](docs/KERNEL_AUDIT.md) + [kernel-commits.tsv](provenance/kernel-commits.tsv) | The pinned kernel: history against mainline, licences, configuration baseline, findings |
| [PACKAGE_COMPATIBILITY_MATRIX](docs/PACKAGE_COMPATIBILITY_MATRIX.md) | Omamobile packages vs current ALARM |
| [HARDWARE_PORTING_PLAN](docs/HARDWARE_PORTING_PLAN.md) | How the hardware gets imported and decoupled |
| [DEVICE_BOOT_ARCHITECTURE](docs/DEVICE_BOOT_ARCHITECTURE.md) | The Pixel 7 Pro boot chain and invariants |
| [ARCHITECTURE](docs/ARCHITECTURE.md) | Layers, repos, compositor abstraction, protocol matrix |
| [ROADMAP](docs/ROADMAP.md) | Milestones 0–12 |
| [SHELL_UX_SPEC](docs/SHELL_UX_SPEC.md) | The shell's design target: Gesture-first Hybrid Desktop UX, revision 3 |
| [RECOVERY](docs/RECOVERY.md) | The way back to stock |
| [adr/0002](docs/adr/0002-packages-repositories-channels.md) | Package names, versions, repositories, channels |
| [SIGNING](docs/SIGNING.md) | Key layout and the key ceremony |
| [IMAGE_BUILDER](docs/IMAGE_BUILDER.md) | Build pipeline design |
| [upstream-pins.toml](docs/upstream-pins.toml) | Every inspected upstream revision |

## Building

On an aarch64 Docker host (GitHub's `ubuntu-24.04-arm`, or Apple silicon):

```sh
tools/build-builder      # verified Arch Linux ARM builder image
tools/build-packages     # packages/* into out/repo/aarch64 (unsigned)
tests/static-checks      # shellcheck, data files, forbidden dependencies
```
