# Kernel Configuration and Hardening Decisions

> **Status:** Linux 6.18.10 is built and boots (`#1 SMP PREEMPT_DYNAMIC`, 9 Dec 2026). The final `.config` is still in the build VM. The sections marked `TODO` are filled once it has been copied into this repository. Nothing here is claimed until it has been checked against that file.

## 1. Goals

1. Boot the LFS system under systemd inside VirtualBox, with only the drivers that VM needs.
2. Reduce the attack surface by leaving out subsystems the system does not use.
3. Keep the protections that cost little at run time.
4. Make every choice reproducible: the final `.config` is committed to this repository.

## 2. Hardening already in the userspace toolchain

These protections come from how the LFS book builds GCC. They apply to every package compiled in Chapter 8.

| Mechanism | Where it comes from | Effect |
|---|---|---|
| PIE by default | GCC `--enable-default-pie` (Chapters 5, 6, 8) | Executables are position-independent, so ASLR also randomizes the executable itself, not only shared libraries |
| Stack protector by default | GCC `--enable-default-ssp` (Chapters 5, 6, 8) | Stack canaries detect stack buffer overflows before a function returns |
| PIE compiler binaries | GCC `--enable-host-pie` (Chapter 8) | The compiler's own binaries are built as PIE |

Ways to check this on the finished system (results go here once captured):

```bash
# PIE: the ELF type should be DYN for normal executables
readelf -h /usr/bin/bash | grep Type

# SSP: look for the stack-check symbol
readelf -s /usr/bin/bash | grep __stack_chk_fail

# RELRO / BIND_NOW
readelf -l /usr/bin/bash | grep GNU_RELRO
readelf -d /usr/bin/bash | grep -E 'BIND_NOW|FLAGS'
```

| Check | Result |
|---|---|
| `bash` is PIE | TODO |
| `bash` uses SSP | TODO |
| `bash` has RELRO | TODO |

Not enabled by default, and out of scope for this build: `_FORTIFY_SOURCE` and `-fstack-clash-protection`. The LFS book does not set these globally. They are on the roadmap as a possible rebuild experiment.

## 3. Kernel options required by the LFS book (systemd edition)

These come from the LFS 13.0-systemd Chapter 10 kernel page.

| Area | Option | Setting | Why |
|---|---|---|---|
| Build | `CONFIG_WERROR` | off | Do not fail the build on compiler warnings |
| systemd | `CONFIG_CGROUPS`, `CONFIG_MEMCG` | on | systemd manages services through cgroups |
| systemd | `CONFIG_PSI` | on | Pressure stall information, used by systemd-oomd |
| systemd | `CONFIG_INOTIFY_USER`, `CONFIG_TMPFS`, `CONFIG_TMPFS_POSIX_ACL` | on | Required by systemd and udev |
| systemd | `CONFIG_DEVTMPFS`, `CONFIG_DEVTMPFS_MOUNT` | on | `/dev` is populated by the kernel |
| Security | `CONFIG_RELOCATABLE`, `CONFIG_RANDOMIZE_BASE` | on | KASLR: the kernel's own address is randomized |
| Security | `CONFIG_STACKPROTECTOR`, `CONFIG_STACKPROTECTOR_STRONG` | on | Stack canaries inside the kernel |
| Attack surface | `CONFIG_UEVENT_HELPER` | off | Removes a legacy path that ran a user-mode helper for each device event |
| Attack surface | `CONFIG_FW_LOADER_USER_HELPER` | off | Removes the sysfs fallback for firmware loading |
| Attack surface | `CONFIG_IKHEADERS` | off | Do not ship kernel headers inside the running kernel |
| Platform | `CONFIG_PCI_MSI`, `CONFIG_IRQ_REMAP`, `CONFIG_X86_X2APIC` | on | Interrupt handling on x86_64 |

Confirmed in the final `.config`: TODO.

## 4. Extra hardening options (beyond the book)

Each option is checked in the final `.config` before it is marked as applied. The "Applied?" column stays `TODO` until then.

| Option | Purpose | Run-time cost | Applied? |
|---|---|---|---|
| `CONFIG_STRICT_KERNEL_RWX` | Kernel code is read-only and data is non-executable | none | TODO |
| `CONFIG_FORTIFY_SOURCE` | Compile-time and run-time bounds checks on string and memory functions | very low | TODO |
| `CONFIG_HARDENED_USERCOPY` | Checks bounds on copies between kernel and user space | low | TODO |
| `CONFIG_INIT_ON_ALLOC_DEFAULT_ON` | Zeroes memory on allocation, limiting information leaks | low to medium | TODO |
| `CONFIG_RANDOMIZE_KSTACK_OFFSET_DEFAULT` | Randomizes the kernel stack offset on each system call | low | TODO |
| `CONFIG_SECURITY_LOCKDOWN_LSM` | Limits what root can do to the running kernel | none | TODO |
| `CONFIG_SECURITY_YAMA` | Limits `ptrace` between processes | none | TODO |
| `CONFIG_SECCOMP`, `CONFIG_SECCOMP_FILTER` | System-call filtering, used by systemd sandboxing | none | TODO |
| `CONFIG_DEVMEM` off, or `CONFIG_STRICT_DEVMEM` | Blocks raw physical-memory access through `/dev/mem` | none | TODO |
| `CONFIG_MODULE_SIG` | Accept only signed kernel modules | none | TODO |
| `CONFIG_LEGACY_TIOCSTI` off | Removes a terminal-injection path | none | TODO |

After first boot, these results are checked with `kernel-hardening-checker` against the committed `.config`. The results go here: TODO.

## 5. Attack-surface reduction

The target is a VirtualBox guest. Drivers and subsystems that hardware does not need are left out.

| Category | Decision | Notes |
|---|---|---|
| Storage | TODO (for example, AHCI/SATA only) | |
| Network | TODO (for example, the Intel e1000 driver VirtualBox emulates by default) | |
| Graphics | Simple framebuffer, as the book requires | |
| Filesystems | TODO (ext4 plus the virtual filesystems systemd needs) | |
| Wireless, Bluetooth, sound, USB gadget | TODO (planned: disabled) | |
| Loadable modules | TODO: built-in drivers only, or modules allowed | |

Size comparison (filled after the build):

| Metric | Debian host kernel | LFS kernel |
|---|---|---|
| `bzImage` size | TODO | TODO |
| Enabled options (`grep -c '=y' .config`) | TODO | TODO |
| Loaded modules after boot (`lsmod | wc -l`) | TODO | TODO |

## 6. Reproducibility

- Starting point for the config: TODO (`make defconfig`, `make localmodconfig` from the host, or another method).
- Final config: `kernel/config-6.18.10-lfs` (to be committed).
- Diff from the starting point: `scripts/kconfig/diffconfig`, output saved to `kernel/config-diff.txt`.
