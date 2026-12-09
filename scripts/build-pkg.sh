#!/usr/bin/env bash
# Run one package's build commands with full logging and timing.
#
# The commands themselves are still taken from the LFS book and written by
# hand. This wrapper only standardizes extraction, logging, and cleanup, so
# every package leaves the same evidence behind.
#
# Usage (inside chroot, from /sources):
#   build-pkg.sh <tarball> <commands-file>
#
# Example:
#   build-pkg.sh sed-4.9.tar.xz /root/steps/sed.sh
#
# Writes: $LFS_LOG_DIR/<package>.log   full stdout/stderr, with timestamps
#         $LFS_LOG_DIR/summary.tsv     package, status, seconds, date
set -euo pipefail

# Inside chroot, / is the LFS root, so logs go to /var/log/lfs-build.
# Set before sourcing common.sh, which would otherwise default to $LFS/...
: "${LFS_LOG_DIR:=/var/log/lfs-build}"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source-path=SCRIPTDIR source=lib/common.sh
source "$script_dir/lib/common.sh"

[[ $# -eq 2 ]] || die "Usage: $0 <tarball> <commands-file>"
tarball="$1"
steps="$2"

[[ -f "$tarball" ]] || die "Tarball not found: $tarball"
[[ -f "$steps"   ]] || die "Commands file not found: $steps"
steps="$(realpath "$steps")"   # the commands run from inside the package directory

# Directory name = first path component inside the archive.
pkgdir="$(tar -tf "$tarball" | head -n1 | cut -d/ -f1)"
[[ -n "$pkgdir" ]] || die "Could not read the top directory of $tarball"

mkdir -p "$LFS_LOG_DIR"
log="$LFS_LOG_DIR/$pkgdir.log"
summary="$LFS_LOG_DIR/summary.tsv"
[[ -f "$summary" ]] || printf 'package\tstatus\tseconds\tfinished\n' >"$summary"

# Start from a clean tree, as the book requires.
rm -rf "$pkgdir"
tar -xf "$tarball"

log_info "Building $pkgdir (log: $log)"
start=$(date +%s)
status=ok

# Each output line is timestamped, so slow steps are visible afterwards.
if ! (cd "$pkgdir" && bash -euo pipefail "$steps") 2>&1 \
     | while IFS= read -r line; do printf '%s %s\n' "$(date +%T)" "$line"; done \
     | tee "$log"; then
  status=failed
fi

secs=$(( $(date +%s) - start ))
printf '%s\t%s\t%s\t%s\n' "$pkgdir" "$status" "$secs" "$(date -Is)" >>"$summary"

if [[ "$status" == ok ]]; then
  rm -rf "$pkgdir"
  log_info "$pkgdir finished in ${secs}s"
else
  die "$pkgdir FAILED after ${secs}s. Source tree kept for debugging. Log: $log"
fi
