# Kernel hardening groups (audit K2, K3)

Findings K2 and K3 of [docs/KERNEL_AUDIT.md](../../../docs/KERNEL_AUDIT.md),
one Kconfig fragment per group. `tools/build-kernel` merges the groups named
in [`ENABLED`](ENABLED), in that order, on top of Omamobile's release
configuration, and stops if any option of an enabled group did not end up in
the final `.config` (Kconfig drops options whose dependencies are missing
without failing).

A group is enabled on its own, booted on the phone and checked with the test
written in its file before the next one is added
([M3 device test plan](../../../docs/M3_DEVICE_TEST_PLAN.md) §4). Groups not
listed are staged, not built.

| Group | What | Needs |
| --- | --- | --- |
| `k2-lsm` | build lockdown (mode none) and Yama, which `CONFIG_LSM` already names | - |
| `k3a-devmem` | `STRICT_DEVMEM`, `IO_STRICT_DEVMEM` | k2 |
| `k3b-modsig` | modules signed with Materiux's key, unsigned refused | the key ceremony (docs/SIGNING.md) |
| `k3c-lockdown` | no kexec; lockdown in integrity mode | k2 |
| `k3d-tiocsti` | no TIOCSTI without `CAP_SYS_ADMIN` | - |
| `k3e-debugfs` | no debugfs | device bring-up finished: the bring-up plans read debugfs by hand |
