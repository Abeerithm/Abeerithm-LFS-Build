# Linux From Scratch 13.0-systemd: Build Notes

![LFS](https://img.shields.io/badge/LFS-13.0--systemd-1f6feb)
![Kernel](https://img.shields.io/badge/kernel-6.18.10-orange)
![Init](https://img.shields.io/badge/init-systemd%20259.1-blue)
![Boot](https://img.shields.io/badge/boot-11.8%20s-success)
![Status](https://img.shields.io/badge/status-boots%20%E2%9C%85-brightgreen)
![ShellCheck](https://github.com/abeeralkhalifa/LFS-13.0-Systemd-Build-Notes/actions/workflows/shellcheck.yml/badge.svg)

<p align="center">
  <img src="media/first-boot/lfs-boot.gif" alt="LFS 13.0-systemd booting from power-on to login and systemd-analyze" width="648">
  <br>
  <em>First boot, 9 December 2026: power-on → GRUB 2.14 → Linux 6.18.10 → systemd 259.1 → login → <code>systemd-analyze</code> (2.5× speed). <a href="media/first-boot/">Full recording and frames</a></em>
</p>

A Linux system built from source, package by package, following the [Linux From Scratch](https://www.linuxfromscratch.org/) 13.0-systemd book, with the engineering record kept alongside it: the build stages, the design decisions, every test failure and how it was diagnosed, and the hardening choices for the kernel.

## 🎉 Milestone: first boot

> *"Welcome to Linux From Scratch!"*

On **9 December 2026**, the system booted for the first time on its own kernel and bootloader. Every one of the roughly 80 packages in its userspace was compiled from source in this project.

```text
Linux lfs 6.18.10 #1 SMP PREEMPT_DYNAMIC Wed Dec 9 10:07:46 +03 2026 x86_64 GNU/Linux
Startup finished in 2.758s (kernel) + 9.089s (userspace) = 11.848s
```

| | |
|---|---|
| Toolchain | GCC 15.2.0 · Glibc 2.43 · Binutils |
| Init | systemd 259.1 |
| Kernel / bootloader | Linux 6.18.10 · GRUB 2.14 |
| Platform | x86_64, VirtualBox |
| Journey | Host prep → cross-toolchain → chroot → 80+ packages built and tested → kernel → **boot** |

Maintained by **Abeer Alkhalifa**.

---

## Contents

- [Architecture](#architecture)
- [Build pipeline](#build-pipeline)
- [Design decisions](#design-decisions)
- [Security and hardening](#security-and-hardening)
- [Verification and testing](#verification-and-testing)
- [Benchmarks](#benchmarks)
- [Repository layout](#repository-layout)
- [Roadmap](#roadmap)

---

## Architecture

The build runs across three nested environments. Each layer is used to build the next one, and is then left behind.

```mermaid
flowchart TB
    subgraph WS["Workstation (Zorin OS)"]
        DOCS["Documentation and Git"]
        subgraph VM["VirtualBox VM: Debian 13 host"]
            HOSTTC["Host toolchain<br/>(Debian GCC, Binutils)"]
            subgraph LFSP["/mnt/lfs: dedicated LFS partition"]
                CROSS["Stage 1: cross-toolchain<br/>$LFS/tools · x86_64-lfs-linux-gnu"]
                TEMP["Stage 2: temporary tools<br/>cross-compiled into $LFS/usr"]
                CHROOT["Stage 3: chroot<br/>temporary system, isolated from the host"]
                FINAL["Stage 4: final system<br/>Glibc 2.43 · GCC 15.2.0 · systemd 259.1"]
                BOOT["Stage 5: kernel 6.18.10 + GRUB 2.14<br/>boots ✔"]
            end
        end
    end
    HOSTTC --> CROSS --> TEMP --> CHROOT --> FINAL --> BOOT
```

The key property is **isolation from the host**. The cross-toolchain uses a custom target triplet (`x86_64-lfs-linux-gnu`), so the host's compiler and libraries cannot leak into the new system. After Chapter 7, every build runs inside `chroot` with a clean environment (`env -i`), and `/tools` is deleted once the final system can rebuild itself.

## Build pipeline

| Stage | Book chapters | What is produced | Status |
|---|---|---|---|
| 0. Host preparation | 2 to 4 | Partition, `lfs` user, clean environment, verified sources | ✅ Done |
| 1. Cross-toolchain | 5 | Binutils and GCC pass 1, Linux API headers, Glibc, Libstdc++ | ✅ Done |
| 2. Temporary tools | 6 | Core utilities cross-compiled into `$LFS` | ✅ Done |
| 3. Chroot and temporary system | 7 | Virtual filesystems, directory tree, Perl, Python, and others | ✅ Done |
| 4. Final system | 8 | About 80 packages built natively, each with its test suite | ✅ Done (31 Jul 2026) |
| 5. System configuration | 9 | Network, locale, systemd defaults | ✅ Done (boots with hostname `lfs` and `systemd-networkd`) |
| 6. Kernel and bootloader | 10 | Linux 6.18.10, `/etc/fstab`, GRUB | ✅ Done (9 Dec 2026), see [how](docs/chapter-10-making-lfs-system-bootable.md#how-this-chapter-was-carried-out) |
| 7. First boot | 11 | Bootable system | ✅ Booted ([recording](media/first-boot/)); section 11.1 release files still TODO |

Each chapter has a detailed write-up in [`docs/`](docs/), and [`docs/lfs-build-flow.md`](docs/lfs-build-flow.md) explains how the stages connect.

## Design decisions

| Decision | Alternative | Rationale |
|---|---|---|
| systemd edition | SysVinit edition | cgroup-based service management, per-service sandboxing (`ProtectSystem=`, `NoNewPrivileges=`), and `systemd-analyze` for measurable boot performance |
| Build inside a VirtualBox VM | Bare metal | Snapshots before risky steps, no risk to a working machine, and a reproducible hardware profile |
| Dedicated partition at `/mnt/lfs` | Directory on the host root | The target filesystem stays separate and can later be booted directly |
| Unprivileged `lfs` user for Chapters 5 and 6 | Building as root | A mistake in a build script cannot overwrite host files |
| Run every test suite, and diagnose each failure | Skip tests to save time | Known failures are confirmed against the book, and new ones are investigated (see [engineering challenges](docs/engineering-challenges.md)) |
| `-j1` and `TIMEOUTFACTOR=30` for timing-sensitive tests | Accept timeouts as failures | Separates VM resource contention from real defects |
| Checksums verified before any build | Trust the mirrors | Integrity of every source tarball and patch ([`01-verify-sources.sh`](scripts/01-verify-sources.sh)) |
| Screenshot evidence for each verification step | Notes only | Every claim in the docs can be traced to captured output |

## Security and hardening

Full details: [`docs/kernel-and-hardening.md`](docs/kernel-and-hardening.md).

**Userspace (already in place).** GCC is built with `--enable-default-pie` and `--enable-default-ssp`, so every Chapter 8 binary is a position-independent executable (full ASLR) with stack canaries by default.

**Kernel.** On top of the options the book requires (KASLR, `STACKPROTECTOR_STRONG`, no uevent helper, no firmware user-helper), additional hardening options are evaluated one by one, and drivers the VirtualBox guest does not need are left out to reduce the attack surface. Nothing is marked as applied until it is confirmed in the final `.config`.

**Build process.** Sources are verified against checksums, Chapters 5 and 6 run as an unprivileged user, and the chroot starts with an empty environment.

## Verification and testing

Every Chapter 8 package was tested where the book provides a test suite. Failures were classified as one of:

- **Real defect, fixed.** Example: Kbd failed because `libbz2.so.1` was missing; the cause was traced through `dlopen` in the source.
- **Environment issue.** Examples: Glibc timeouts under VM load; Perl ICMPv6 depending on the VM's network.
- **Flaky under parallel load.** Examples: util-linux `script/options` and a systemd fuzz test both passed when re-run alone.
- **Known and documented by the LFS book.** Examples: tar capabilities, e2fsprogs `m_assume_storage_prezeroed`, systemd `test-namespace`.

The full log, with screenshots, is in [`docs/engineering-challenges.md`](docs/engineering-challenges.md). The Chapter 8 evidence index is in [`docs/chapter-08-installing-basic-system-software.md`](docs/chapter-08-installing-basic-system-software.md).

## Benchmarks

| Boot run | Kernel | Userspace | Total |
|---|---|---|---|
| 1 | 2.758 s | 9.089 s | **11.848 s** |
| 2 | 3.096 s | 10.290 s | **13.386 s** |

Both runs were measured with `systemd-analyze` under VirtualBox. Disk footprint, idle RAM, running services, and the Debian baseline are still pending. Method and notes: [`benchmarks/`](benchmarks/).

## Repository layout

```text
.
├── README.md
├── docs/
│   ├── chapter-01 … chapter-11 *.md    detailed notes for each chapter
│   ├── engineering-challenges.md        failures, diagnosis, fixes
│   ├── kernel-and-hardening.md          kernel config and security decisions
│   ├── lfs-build-flow.md                how the build stages connect
│   └── lfs-glossary.md                  glossary of terms (Arabic)
├── scripts/                             helper scripts (see scripts/README.md)
├── benchmarks/                          method and results (pending)
├── screenshots/chapter-08/              verification evidence
├── media/first-boot/                    boot recording and frames
└── .github/workflows/                   ShellCheck CI
```

## Roadmap

- [x] Cross-toolchain and temporary system (Chapters 5 to 7)
- [x] Final system: about 80 packages, all tested (Chapter 8)
- [x] Kernel 6.18.10 and GRUB 2.14 (Chapter 10)
- [x] First boot (9 Dec 2026)
- [ ] Commit the kernel `.config`, the build logs, and `grub.cfg`
- [ ] Complete section 11.1 release files (`/etc/os-release` and others)
- [ ] Benchmarks: 5 boot runs, footprint, RAM against the Debian baseline
- [ ] Run `kernel-hardening-checker` and record the results
- [ ] systemd service sandboxing review (`systemd-analyze security`)
- [ ] Rebuild experiment with `_FORTIFY_SOURCE=3` and `-fstack-clash-protection`
- [ ] Beyond LFS: SSH, firewall, and a minimal network stack

## Reference and disclaimer

This is a personal engineering record, not a replacement for the official [LFS book](https://www.linuxfromscratch.org/lfs/view/13.0-systemd/). The commands reflect one specific build environment and may need changes on other systems.

## License

Documentation and screenshots are under [CC BY 4.0](LICENSE-docs). Scripts are under the [MIT License](LICENSE).
