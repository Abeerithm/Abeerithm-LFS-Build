# First boot evidence

A recording of the LFS system starting from power-on, made with VirtualBox's built-in recorder (`View → Recording`):

**[lfs-boot-to-poweroff.webm](lfs-boot-to-poweroff.webm)** · 50 s · 1024×768 · 0.75 MB

It shows the VirtualBox firmware, the boot-device menu, GRUB, the kernel and systemd start-up, a root login on `tty1`, `systemd-analyze`, and a clean `poweroff`.

**[lfs-boot.gif](lfs-boot.gif)** · the same boot at 2.5× speed, cropped to the text area (1.1 MB), used at the top of the main README.

| # | Frame | What it shows |
|---|---|---|
| 1 | [01-virtualbox-firmware.png](01-virtualbox-firmware.png) | VM power-on |
| 2 | [02-boot-device-selection.png](02-boot-device-selection.png) | VirtualBox boot menu: two disks on the AHCI controller |
| 3 | [03-grub-loading.png](03-grub-loading.png) | GRUB 2.14 loading |
| 4 | [04-welcome-to-lfs.png](04-welcome-to-lfs.png) | `systemd 259.1 running in system mode`, `Detected virtualization oracle`, **Welcome to Linux From Scratch!**, hostname `lfs` |
| 5 | [05-systemd-analyze.png](05-systemd-analyze.png) | `Kernel 6.18.10 on an x86_64 (tty1)`, root login, `systemd-analyze`: 3.096 s kernel + 10.290 s userspace = 13.386 s |
| 6 | [06-clean-poweroff.png](06-clean-poweroff.png) | `systemd-shutdown`: filesystems unmounted, `/` (sdb2) remounted read-only, powering off |

The frames were taken from the recording at one-second intervals with `ffmpeg`.

**About the recording itself:** the "Press F12 to select boot device." line and the cut-off copy of the text at the right edge stay on every frame. They appear to be left-over image areas from the VirtualBox recorder, not output from the LFS system.
