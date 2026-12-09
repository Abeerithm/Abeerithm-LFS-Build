# Benchmarks

> **Status: Pending.** The LFS system has not booted yet (Chapter 10 is in progress). Every number below is a placeholder until it is measured on the real system.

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

Each value is the median of 5 cold boots. The VM is fully powered off between runs.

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

| Metric | LFS 13.0-systemd | Debian host | Notes |
|---|---|---|---|
| Boot: kernel | Pending | Pending | |
| Boot: userspace | Pending | Pending | |
| Boot: total | Pending | Pending | |
| Root filesystem used | Pending | Pending | |
| Kernel image size | Pending | Pending | |
| RAM used at idle | Pending | Pending | |
| Running services | Pending | Pending | |
| Listening sockets | Pending | Pending | |

Raw outputs go in `benchmarks/results/<date>/`.
