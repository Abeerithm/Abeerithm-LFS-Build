#!/usr/bin/env bash
# Chapter 3: verify every downloaded package and patch against the book's
# md5sums file, and keep a log of the result.
#
# Usage: ./scripts/01-verify-sources.sh [sources-dir]
#   sources-dir defaults to $LFS/sources and must contain the book's `md5sums`.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source-path=SCRIPTDIR source=lib/common.sh
source "$script_dir/lib/common.sh"

export LFS="${LFS:-/mnt/lfs}"
src="${1:-$LFS/sources}"

require_cmd md5sum
[[ -d "$src" ]]         || die "Sources directory not found: $src"
[[ -f "$src/md5sums" ]] || die "md5sums not found in $src (download it from the LFS book)."

mkdir -p "$LFS_LOG_DIR"
log="$LFS_LOG_DIR/verify-sources-$(date +%Y%m%d-%H%M%S).log"

log_info "Checking $(grep -c . "$src/md5sums") files in $src"

# The full per-file result is kept in the log; only failures are shown.
if (cd "$src" && md5sum -c md5sums) >"$log" 2>&1; then
  log_info "All checksums OK. Log: $log"
else
  grep -v ': OK$' "$log" >&2 || true
  die "Checksum verification failed. Remove the files above and download them again. Log: $log"
fi
