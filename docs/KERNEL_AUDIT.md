# Kernel audit: linux-omamobile `kernel-2026.11.24`

Status: **first pass**, 2026-12-16. Evidence level: source and history
inspection, plus the configuration embedded in the Image that CI built
(run 49939851675). No code review of individual drivers, and nothing booted.

Reproduce with `tools/kernel-audit` (history, licences, commit table) and
by extracting `/proc/config.gz`'s content from the Image (`CONFIG_IKCONFIG`).

## 1. What was audited

| | |
| --- | --- |
| Tag | `kernel-2026.11.24` on derekross/linux-omamobile, peeled `00860bdedea46569f43602dd24fd1ca00ecb8e96` (`distribution/kernel.lock`) |
| Base | `62b3c799e944` "Linux 7.3-rc6": a parentless squash commit |
| Base vs mainline | tree `18cdff87967594810218424b52c69529757a6a78`, **identical** to Linus Torvalds' `v7.3-rc6` |
| On top | 905 commits, no merges, all committed by the maintainer; 462 files changed (279 added, 183 modified), +130,035 / −697 lines |
| Per-commit record | [provenance/kernel-commits.tsv](../provenance/kernel-commits.tsv) |

Because the base tree is exactly mainline, everything specific to this
kernel is in those 905 commits.

## 2. Where the code comes from

The audit can only see what the history and file headers say. It does
not compare code against Google's trees, and it makes no claim about how
any commit was written.

| Signal | Commits |
| --- | --- |
| Message cites Google's Android kernel sources (`android.googlesource.com`, `google-modules`, `gs-6.1`, "downstream") | 109 |
| Adds files whose header names Google, Samsung or another vendor as copyright holder | 32 |
| Either of the two | 127 |
| Neither | 778 |

"Neither" means no stated outside source, not proof of original work.

The largest imports of vendor code, all marked as imports in their subject:

| Commit | Files | What |
| --- | --- | --- |
| `610ba27d99c6` | 51 | Google's S5300 modem interface driver (cpif) |
| `b0148c449400` | 21 | Google's Trusty driver |
| `34fc2dd875a8` | 17 | Google's AoC ALSA driver |
| `76952955f88a` | 16 | Google's AoC core driver |
| `7a4e027ad4b6` | 10 | Google's GNSS SPI interface driver |
| `cf357fb15f22` | 5 | a Broadcom BCM4775x GNSS driver |

The sources most often cited are `kernel/google-modules/soc/gs` (62
references) and the `kernel/devices/google/*` device trees.

By area: device trees and bindings (`arm64`, `dt-bindings`: 451 commits),
`soc` (74), Wi-Fi (46), media (43), clocks (39), PCI (34), input,
power, PHY, UFS, DRM and panels, NFC and ASoC.

## 3. Licences of the added files

Of the 279 added files:

| SPDX identifier | Files |
| --- | --- |
| GPL-2.0-only / GPL-2.0 / GPL-2.0+ | 204 |
| GPL-2.0-only OR BSD-2-Clause (device trees, bindings) | 56 |
| GPL-2.0 OR Apache-2.0 (Google AoC) | 7 |
| MIT (Trusty headers, CI workflow) | 7 |
| GPL-2.0 WITH Linux-syscall-note | 1 |
| none | 4 |

No binary file is added: every added file is text. Nothing under
`firmware/` is added.

The four files without an SPDX tag:

- `drivers/soc/google/aoc/alsa/google-aoc-enum.h`: GPL-2.0-only by its
  full licence text (Linux Foundation, 2019). Fine.
- `drivers/media/platform/samsung/gs201-csis/Makefile`,
  `Documentation/ABI/testing/sysfs-class-backlight-google-tg4c`: build
  file and documentation, no licence issue.
- **`drivers/soc/google/aoc/aoc-interface-gs201.h`: Apache-2.0 only**
  (Google, 2019-2024), imported with Google's AoC core driver
  (`76952955f88a`). GPL-2.0-only code includes it (`aoc_firmware.c`,
  `aoc-interface.h`, `alsa/aoc_alsa.h`, `alsa/aoc_alsa_ctl.c`). The FSF
  considers Apache-2.0 incompatible with GPL-2.0. **Finding K1**, below.

## 4. Sign-offs and attribution

- 762 of 905 commits carry a `Signed-off-by`. The 143 without one are all
  by the maintainer and dated 2026-10-11 to 2026-10-22, early in the
  bring-up. Omamobile's `docs/RELEASES.md` §8 now has its publishing tool
  refuse commits without a human sign-off. Upstream Linux will not take a
  commit without one; this matters only for commits we would send
  upstream.
- 435 commits carry `Assisted-by` and 196 `Co-Authored-By` trailers that
  name AI tools; Omamobile's policy is that a human signs off what AI
  assisted with. We record the trailers as they are.

## 5. Security-relevant configuration

Read from the configuration embedded in the CI-built Image (12,358
lines). This is the baseline Omamobile chose for bring-up. It is **not** a
hardened kernel, and nothing in this project may describe it as one.

| Area | Setting | Note |
| --- | --- | --- |
| `/dev/mem` | `DEVMEM=y`, `STRICT_DEVMEM` **off** | root can read and write all physical memory. The fragment says "register access from userspace during bring-up"; Omamobile's `tools/devmem*` use it |
| Module signing | `MODULE_SIG` **off** | any root process can load any module |
| Lockdown | `SECURITY_LOCKDOWN_LSM` **off** | |
| Yama | `SECURITY_YAMA` **off** | |
| LSM order | `CONFIG_LSM="landlock,lockdown,yama,integrity,bpf"` | **lists lockdown and yama, which are not built**: the string looks stricter than the kernel is |
| Landlock, seccomp | on | |
| SELinux, AppArmor | off | |
| KASLR, stack protector (strong), `INIT_STACK_ALL_ZERO`, `VMAP_STACK`, strict kernel/module RWX, KPTI (`UNMAP_KERNEL_AT_EL0`) | on | |
| Pointer authentication, MTE | on | |
| Shadow call stack, CFI, BTI | off or absent | |
| `HARDENED_USERCOPY`, `FORTIFY_SOURCE`, `INIT_ON_ALLOC/FREE` | off | |
| Freelist hardening and randomisation, `LIST_HARDENED` | off | |
| Unprivileged BPF | off by default (`BPF_UNPRIV_DEFAULT_OFF`) | |
| kexec | `KEXEC`, `KEXEC_FILE` on, `KEXEC_SIG` off | Omamobile's development flow uses kexec |
| debugfs, `KALLSYMS_ALL`, `MAGIC_SYSRQ`, `LEGACY_TIOCSTI` | on | |
| dm-verity | off | no verified root filesystem |

## 6. Findings and actions

| Id | Finding | Action | When |
| --- | --- | --- | --- |
| K1 | Apache-2.0-only header in GPL-2.0-only code (`aoc-interface-gs201.h`) | Ask upstream (Omamobile, and Google for the AoC header) for a GPL-compatible licence, or replace the header with an independently written one. Until resolved, treat redistribution of AoC-built kernels as **under review** | before the first binary release (M12); raise upstream now |
| K2 | `CONFIG_LSM` names LSMs that are not built | A Materiux config fragment that either builds lockdown and Yama or removes them from the string, so the configuration says what it does | M3, tested on device |
| K3 | Bring-up settings: unrestricted `/dev/mem`, no module signing, kexec without signature checks, debugfs | A Materiux release fragment: `STRICT_DEVMEM`, `MODULE_SIG_FORCE` with our own key, `KEXEC_SIG` or no kexec, Yama, lockdown (integrity) | design in M3, enforce by M11; each change booted and checked on the phone |
| K4 | Missing hardening (`HARDENED_USERCOPY`, `FORTIFY_SOURCE`, `INIT_ON_ALLOC`, freelist hardening, shadow call stack, CFI, BTI) | Enable step by step, each change measured on the phone (boot, suspend, performance); no claims before measurement | M11 |
| K5 | No dm-verity | Part of the image and update design (`docs/DEVICE_BOOT_ARCHITECTURE.md`) | M11 |
| K6 | 143 commits without sign-off | Only blocks sending those commits upstream as they are; nothing to do for packaging | when upstreaming |
| K7 | The release configuration is arm64 `defconfig` plus Omamobile's fragment: drivers for nearly every arm64 board are built. On the phone (2026-12-17): 1828 modules built, 87 loaded; 1664 options `=m`, 3410 `=y`; 142 MiB of modules. Most of a 25-30 minute CI build compiles drivers the 7 Pro never loads, and every built driver is attack surface reachable by module autoloading | A device configuration that builds what cheetah needs: start from the loaded set plus every package's modules (camera, modem, suspend, USB accessories), boot and run the full device test plan, then keep it as the release config. A deliberate departure from Omamobile's release config, recorded here | after the K3 groups; M3/M4 |

K2 to K5 and K7 change the kernel configuration, so they need device testing.
None of them is applied by this audit.

## 7. Not covered yet

- Line-by-line review of any driver, including the imported Google drivers
  (cpif, Trusty, AoC, GNSS), for memory safety or for interfaces they
  expose to userspace.
- Whether the 778 commits without a stated outside source are original.
  Settling that needs code comparison against Google's trees.
- The 183 modified mainline files, beyond their count.
- The kernel's firmware requests (`request_firmware` names) against what
  the image ships.

## Materiux kernel patches

Since 2026-12-17 the packaged kernel is linux-omamobile's pinned tag plus a
short Materiux patch series ([`distribution/kernel/patches`](../distribution/kernel/patches/README.md)),
recorded per patch in the package's `SOURCE`. 0001 makes `gs-decon` start
DECON0's trigger on gs201, so the display works under K3-c's integrity
lockdown without the initramfs writing `/dev/mem`.
