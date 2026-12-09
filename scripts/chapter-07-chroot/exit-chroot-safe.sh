#!/usr/bin/env bash
set -euo pipefail

# This script is based on:
# docs/chapter-07-entering-chroot-and-temporary-tools.md
#
# Purpose:
# Safely unmount LFS virtual filesystems after exiting chroot.
#
# Run as root on the Debian host, not inside chroot.

echo "=== LFS Chapter 7: Safe Chroot Cleanup ==="

if [[ "$(id -u)" -ne 0 ]]; then
  echo "ERROR: This script must be run as root."
  echo "Use: sudo ./scripts/chapter-07-chroot/exit-chroot-safe.sh"
  exit 1
fi

export LFS="${LFS:-/mnt/lfs}"

echo
echo "[1] Environment check"
echo "LFS=$LFS"

if [[ "$LFS" != "/mnt/lfs" ]]; then
  echo "WARNING: LFS is not /mnt/lfs"
  read -rp "Continue anyway? Type YES: " confirm
  [[ "$confirm" == "YES" ]] || exit 1
fi

if [[ ! -d "$LFS" ]]; then
  echo "ERROR: $LFS does not exist."
  exit 1
fi

echo
echo "[2] Current LFS mounts"
findmnt -R "$LFS" || {
  echo "No active mounts found under $LFS."
  exit 0
}

echo
echo "[3] Checking for processes using $LFS"

if command -v fuser >/dev/null 2>&1; then
  # Use a private temporary file: a fixed name in /tmp, written as root,
  # could be pre-created or symlinked by another user.
  fuser_out="$(mktemp)"
  trap 'rm -f "$fuser_out"' EXIT
  if fuser -vm "$LFS" >"$fuser_out" 2>&1; then
    cat "$fuser_out"
    echo
    echo "WARNING: Some processes may still be using $LFS."
    echo "Close terminals or processes inside chroot before unmounting."
    read -rp "Continue unmount attempt anyway? Type YES: " confirm
    [[ "$confirm" == "YES" ]] || exit 1
  else
    echo "OK: No obvious active process detected by fuser."
  fi
else
  echo "NOTE: fuser is not installed. Skipping process check."
fi

echo
echo "[4] Unmounting virtual filesystems in safe order"

unmount_if_mounted() {
  local target="$1"

  if findmnt "$target" >/dev/null 2>&1; then
    echo "Unmounting: $target"
    umount -v "$target"
  else
    echo "OK: not mounted: $target"
  fi
}

unmount_if_mounted "$LFS/dev/shm"
unmount_if_mounted "$LFS/dev/pts"
unmount_if_mounted "$LFS/dev"
unmount_if_mounted "$LFS/run"
unmount_if_mounted "$LFS/proc"
unmount_if_mounted "$LFS/sys"

echo
echo "[5] Final verification"

# Check each virtual filesystem by exact mount point. A plain
# `findmnt | grep "$LFS"` would also match unrelated paths such as /mnt/lfs2,
# and would always match $LFS itself, which stays mounted on purpose.
still_mounted=0
for target in "$LFS/dev/shm" "$LFS/dev/pts" "$LFS/dev" "$LFS/run" "$LFS/proc" "$LFS/sys"; do
  if findmnt "$target" >/dev/null 2>&1; then
    echo "Still mounted: $target"
    still_mounted=1
  fi
done

if [[ "$still_mounted" -eq 1 ]]; then
  echo
  echo "WARNING: Some LFS mounts are still active."
  echo "Review the remaining mounts above before shutting down."
  exit 1
else
  echo "OK: All LFS virtual filesystems are unmounted."
fi

echo
echo "=== Cleanup completed ==="