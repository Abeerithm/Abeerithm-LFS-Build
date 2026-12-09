#!/usr/bin/env bash
# Shared helpers for the LFS build scripts.
# Source this file; do not run it directly.

# Log directory. Override with LFS_LOG_DIR=/path.
: "${LFS_LOG_DIR:=${LFS:-/mnt/lfs}/var/log/lfs-build}"

_ts() { date '+%Y-%m-%dT%H:%M:%S%z'; }

log_info()  { printf '[%s] INFO  %s\n' "$(_ts)" "$*"; }
log_warn()  { printf '[%s] WARN  %s\n' "$(_ts)" "$*" >&2; }
log_error() { printf '[%s] ERROR %s\n' "$(_ts)" "$*" >&2; }
die()       { log_error "$*"; exit 1; }

require_root() {
  [[ "$(id -u)" -eq 0 ]] || die "This script must be run as root."
}

require_cmd() {
  local c
  for c in "$@"; do
    command -v "$c" >/dev/null 2>&1 || die "Required command not found: $c"
  done
}

# Fail unless $LFS is set and is a mount point.
require_lfs_mounted() {
  [[ -n "${LFS:-}" ]] || die "LFS is not set."
  findmnt "$LFS" >/dev/null 2>&1 || die "$LFS is not mounted."
}
