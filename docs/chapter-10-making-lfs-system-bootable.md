# Chapter 10: Making the LFS System Bootable

> **Status:** Completed. The system booted for the first time on 9 December 2026.

## Result

```text
$ uname -a
Linux lfs 6.18.10 #1 SMP PREEMPT_DYNAMIC Wed Dec 9 10:07:46 +03 2026 x86_64 GNU/Linux

$ systemd-analyze
Startup finished in 2.758s (kernel) + 9.089s (userspace) = 11.848s
graphical.target reached after 9.088s in userspace.
```

What the first-boot recording shows ([media/first-boot/](../media/first-boot/)):

- GRUB 2.14 loads the LFS kernel from the second AHCI disk.
- `systemd 259.1 running in system mode`, `Detected virtualization oracle`, `Welcome to Linux From Scratch!`, and hostname `lfs`.
- The `e1000` network interface `eth0` comes up, and `systemd-networkd` starts.
- `Kernel 6.18.10 on an x86_64 (tty1)`, and root logs in.
- `poweroff` unmounts every filesystem and remounts `/` (`sdb2`, ext4) read-only before powering off.

## How this chapter was carried out

Chapters 1 to 9 were built by hand by the author.

For Chapter 10, the kernel build and install (`make`, `make modules_install`, copying `bzImage`, `System.map`, and `.config` to `/boot`) and the GRUB install were **run by an AI assistant over a remote session to the build VM, following the LFS book.** The author reviewed the steps and verified the result by booting the system, as shown above.

This is recorded here so the repository describes accurately how the system was built.

## Steps

| Step | Book section | Status | Evidence |
|---|---|---|---|
| `/etc/fstab` | 10.2 | Done | TODO: add `fstab` |
| Kernel configuration | 10.3 | Done | TODO: add final `.config` as `kernel/config-6.18.10-lfs` |
| Kernel build | 10.3 | Done (`#1 SMP PREEMPT_DYNAMIC`, built Wed 9 Dec 10:07 +03) | TODO: `kbuild.log` |
| `make modules_install` | 10.3 | Done | TODO: `kmodinst.log` |
| Install to `/boot` | 10.3 | Done | |
| GRUB install and `grub.cfg` | 10.4 | Done | TODO: add `grub.cfg` |
| First boot | 11 | Done | [recording](../media/first-boot/lfs-boot-to-poweroff.webm) |

The logs and configuration files are kept in the build VM at `/home/abeerithm/LFS-evidence/` (`kbuild.log`, `kmodinst.log`, the final `.config`, a backup of the original `.config`, and `grub.cfg`). They will be copied into this repository. No screenshots were taken during the kernel build itself, so the logs are the evidence for that step.

## Problems met

### Root password

The root password was reset before the first login, so that root could log in on the new system.

**TODO.** Record why the reset was needed and how it was done (for example, `passwd` inside chroot).

### `/etc/os-release` is minimal

Right now `/etc/os-release` contains only `NAME="Linux From Scratch"`. LFS section 11.1 also creates `/etc/lfs-release`, `/etc/lsb-release`, and a fuller `/etc/os-release` (with `VERSION`, `ID`, `PRETTY_NAME`, `VERSION_CODENAME`, and `HOME_URL`).

**TODO.** Complete section 11.1.

### Journal not closed cleanly

On the recorded boot, `systemd-journald` reported that a journal file was "corrupted or uncleanly shut down" and replaced it. This is consistent with an earlier boot that did not shut down cleanly, and it is expected after one. The recorded boot itself ends with a clean `poweroff`.
