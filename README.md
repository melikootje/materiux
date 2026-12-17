# Materiux (working name)

An independent, mobile-first GNU/Linux distribution for the Google Pixel 7 Pro
(`cheetah`), planned as: Arch Linux ARM, Pixel hardware enablement imported
from Omamobile, Catacomb or Phoc, a new Quickshell Material 3 Expressive
shell, Rust system services and Waydroid.

**State:** Milestone 1 (architecture selection). Build infrastructure is
being set up; nothing has been run on a device. The name is provisional.

## Milestone 0 documents

| Document | Purpose |
| --- | --- |
| [FOUNDATION_EVALUATION](docs/FOUNDATION_EVALUATION.md) | DanctNIX vs Kupfer vs Catacomb builder vs ALARM; fork vs independent foundation |
| [adr/0001-foundation](docs/adr/0001-foundation.md) | The proposed decision |
| [HARDWARE_PROVENANCE](docs/HARDWARE_PROVENANCE.md) + [inventory.yaml](provenance/inventory.yaml) | What comes from where, under which licence |
| [M3_DEVICE_TEST_PLAN](docs/M3_DEVICE_TEST_PLAN.md) | What must exist, recovery preparation and the checks for the first boot on the phone (not run) |
| [KERNEL_AUDIT](docs/KERNEL_AUDIT.md) + [kernel-commits.tsv](provenance/kernel-commits.tsv) | The pinned kernel: history against mainline, licences, configuration baseline, findings |
| [PACKAGE_COMPATIBILITY_MATRIX](docs/PACKAGE_COMPATIBILITY_MATRIX.md) | Omamobile packages vs current ALARM |
| [HARDWARE_PORTING_PLAN](docs/HARDWARE_PORTING_PLAN.md) | How the hardware gets imported and decoupled |
| [DEVICE_BOOT_ARCHITECTURE](docs/DEVICE_BOOT_ARCHITECTURE.md) | The Pixel 7 Pro boot chain and invariants |
| [ARCHITECTURE](docs/ARCHITECTURE.md) | Layers, repos, compositor abstraction, protocol matrix |
| [ROADMAP](docs/ROADMAP.md) | Milestones 0–12 |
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
