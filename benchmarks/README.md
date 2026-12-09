# Benchmarks

> **Status: In progress.** The LFS system booted for the first time on 9 December 2026. Boot time has two recorded samples so far. Footprint, memory, and the Debian baseline are still pending.

## Goals

These measurements describe the finished system as an engineering result:

1. How fast it boots.
2. How much disk it uses.
3. How much memory it uses at idle.

The Debian host is measured with the same commands, in the same VM settings, as a baseline.

## Test environment

| Item | Value |
|---|---|
| Hypervisor | VirtualBox (version: TODO) |
| vCPUs / RAM given to the VM | TODO |
| Disk type | TODO |
| LFS kernel | Linux 6.18.10 |
| Init | systemd 259.1 |
| Host baseline | Debian 13, kernel 6.12.90+deb13.1 (seen in build screenshots) |

## Method

The target is the median of 5 cold boots, with the VM fully powered off between runs. Until 5 runs exist, each run is listed on its own.

### Boot time

```bash
systemd-analyze                     # firmware + loader + kernel + userspace
systemd-analyze blame | head -15    # slowest units
systemd-analyze critical-chain      # what is on the critical path
systemd-analyze plot > boot.svg     # timeline, committed as an artifact
```

### Disk footprint

```bash
df -h /
du -sh --exclude=/proc --exclude=/sys --exclude=/dev --exclude=/run /
du -sh /usr /usr/lib /usr/share
ls -lh /boot/vmlinuz-*
```

### Memory at idle

The system is measured 60 seconds after boot, with no user session open.

```bash
free -m
systemd-cgtop -n 1 -b
```

### Attack surface at idle

```bash
systemctl list-units --type=service --state=running | wc -l
ss -tulpn
```

## Results

### Boot time (`systemd-analyze`)

| Run | Date | Kernel | Userspace | Total | `graphical.target` reached | Evidence |
|---|---|---|---|---|---|---|
| 1 | 2026-12-09 | 2.758 s | 9.089 s | 11.848 s | 9.088 s | Screenshot from the author (TODO: add to `media/first-boot/`) |
| 2 | 2026-12-09 | 3.096 s | 10.290 s | 13.386 s | 10.289 s | [recording](../media/first-boot/lfs-boot-to-poweroff.webm), [frame](../media/first-boot/05-systemd-analyze.png) |

Notes:

- Both runs are cold boots under VirtualBox. Neither includes firmware or GRUB time: with legacy BIOS boot, `systemd-analyze` only reports the kernel and userspace phases.
- Run 2 shows `systemd-journald` reporting that a journal file was "corrupted or uncleanly shut down, renaming and replacing it". That points to an unclean shutdown of the previous boot, and the recovery may have added time to the userspace phase.
- Next step: `systemd-analyze blame` and `critical-chain`, to see which units take up most of the ~9 to 10 s of userspace.

### Everything else

| Metric | LFS 13.0-systemd | Debian host | Notes |
|---|---|---|---|
| Root filesystem used | Pending | Pending | |
| Kernel image size | Pending | Pending | |
| RAM used at idle | Pending | Pending | |
| Running services | Pending | Pending | |
| Listening sockets | Pending | Pending | |

Raw outputs go in `benchmarks/results/<date>/`.
