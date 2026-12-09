# Linux From Scratch 13.0-systemd: Build Notes

A Linux system built from source, package by package, following the [Linux From Scratch](https://www.linuxfromscratch.org/) 13.0-systemd book, with the engineering record kept alongside it: the build stages, the design decisions, every test failure and how it was diagnosed, and the hardening choices for the kernel.

> **Status:** Chapters 1 to 8 are complete. The permanent userspace (GCC 15.2.0, Glibc 2.43, systemd 259.1) is built and verified. **Linux 6.18.10 is being configured and built now** (Chapter 10). The system has not booted yet.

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
                BOOT["Stage 5: kernel 6.18.10 + GRUB 2.14<br/>(in progress)"]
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
| 5. System configuration | 9 | Network, locale, systemd defaults | ⏳ Next |
| 6. Kernel and bootloader | 10 | Linux 6.18.10, `/etc/fstab`, GRUB | 🔧 In progress |
| 7. First boot | 11 | Bootable system | ⏳ |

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

**Kernel (in progress).** On top of the options the book requires (KASLR, `STACKPROTECTOR_STRONG`, no uevent helper, no firmware user-helper), additional hardening options are evaluated one by one, and drivers the VirtualBox guest does not need are left out to reduce the attack surface. Nothing is marked as applied until it is confirmed in the final `.config`.

**Build process.** Sources are verified against checksums, Chapters 5 and 6 run as an unprivileged user, and the chroot starts with an empty environment.

## Verification and testing

Every Chapter 8 package was tested where the book provides a test suite. Failures were classified as one of:

- **Real defect, fixed.** Example: Kbd failed because `libbz2.so.1` was missing; the cause was traced through `dlopen` in the source.
- **Environment issue.** Examples: Glibc timeouts under VM load; Perl ICMPv6 depending on the VM's network.
- **Flaky under parallel load.** Examples: util-linux `script/options` and a systemd fuzz test both passed when re-run alone.
- **Known and documented by the LFS book.** Examples: tar capabilities, e2fsprogs `m_assume_storage_prezeroed`, systemd `test-namespace`.

The full log, with screenshots, is in [`docs/engineering-challenges.md`](docs/engineering-challenges.md). The Chapter 8 evidence index is in [`docs/chapter-08-installing-basic-system-software.md`](docs/chapter-08-installing-basic-system-software.md).

## Benchmarks

**Pending until first boot.** Boot time (`systemd-analyze`), disk footprint, idle RAM, and running services will be measured on the LFS system and on the Debian host with the same method. See [`benchmarks/`](benchmarks/).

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
└── .github/workflows/                   ShellCheck CI
```

## Roadmap

- [x] Cross-toolchain and temporary system (Chapters 5 to 7)
- [x] Final system: about 80 packages, all tested (Chapter 8)
- [ ] Kernel 6.18.10: configure, harden, build, and commit `.config`
- [ ] System configuration and GRUB (Chapters 9 and 10)
- [ ] First boot
- [ ] Benchmarks: boot time, footprint, RAM against the Debian baseline
- [ ] Run `kernel-hardening-checker` and record the results
- [ ] systemd service sandboxing review (`systemd-analyze security`)
- [ ] Rebuild experiment with `_FORTIFY_SOURCE=3` and `-fstack-clash-protection`
- [ ] Beyond LFS: SSH, firewall, and a minimal network stack

## Reference and disclaimer

This is a personal engineering record, not a replacement for the official [LFS book](https://www.linuxfromscratch.org/lfs/view/13.0-systemd/). The commands reflect one specific build environment and may need changes on other systems.

## License

Documentation and screenshots are under [CC BY 4.0](LICENSE-docs). Scripts are under the [MIT License](LICENSE).
