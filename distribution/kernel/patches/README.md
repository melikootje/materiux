# Materiux kernel patches

Patches Materiux carries on top of the pinned linux-omamobile release tag
([`distribution/kernel.lock`](../../kernel.lock)). Keep the series short: a
patch here is a fix the tag does not have yet, each with its reason in the
commit message. The kernel's code is GPL-2.0-only; so are these patches.

How they are used:

- [`series`](series) lists the `git format-patch` files in order.
- `tools/build-kernel` checks out the tag's commit and applies them with
  `git am`, with a fixed committer (`Materiux build`) and the tag commit's
  date, so the patched commit, and with it the kernel release name
  (`…-omamobile-g<sha12>`), is the same on every build.
- `hardware/omamobile/packages/linux-omamobile/stage` (`KERNEL_PATCHES`)
  accepts the checkout only if its base is the published tag on the
  omamobile branch and each commit on top has the same patch-id as its
  file. It records the base, the tag and each patch's SHA-256 in `SOURCE`.
- `linux-omamobile` ships `SOURCE` and the patch files in
  `/usr/share/omamobile/linux/`, so a phone says exactly what it runs: the
  tag plus these patches.

| Patch | Why | Checked |
| --- | --- | --- |
| 0001 gs-decon: start the DECON trigger on gs201 | Under kernel lockdown the initramfs can't unmask DECON0's trigger through `/dev/mem`, so no frame reached the panel (M3 test plan, k3c) | on the phone (frames under integrity lockdown; splash not yet seen), M3 test plan |
| 0002 gs-decon: probe the panel connector before registering | Without fbdev nothing probed the panel, so Plymouth (which drops DRM master before reading connectors) saw it "unknown" with no modes and drew no animation | on the phone, see the M3 test plan |

The patches are not signed off (Developer Certificate of Origin): before
any is sent upstream, its author signs it off.
