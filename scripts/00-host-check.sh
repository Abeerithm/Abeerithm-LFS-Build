#!/usr/bin/env bash
# Chapter 2: check that the host has the tools LFS 13.0 needs.
# This is the book's version-check.sh with pass/fail counting and a log file.
#
# Usage: ./scripts/00-host-check.sh [log-file]
set -uo pipefail

LC_ALL=C
PATH=/usr/bin:/bin
log_file="${1:-host-check-$(date +%Y%m%d-%H%M%S).log}"
fail=0

exec > >(tee "$log_file") 2>&1

bail() { echo "FATAL: $1"; exit 1; }
grep --version >/dev/null 2>&1 || bail "grep does not work"
sed '' /dev/null || bail "sed does not work"
sort /dev/null || bail "sort does not work"

ver_check() {
  if ! type -p "$2" &>/dev/null; then
    echo "ERROR: Cannot find $2 ($1)"; fail=$((fail + 1)); return 1
  fi
  local v
  v=$("$2" --version 2>&1 | grep -E -o '[0-9]+\.[0-9\.]+[a-z]*' | head -n1)
  if printf '%s\n' "$3" "$v" | sort --version-sort --check &>/dev/null; then
    printf "OK:    %-10s %-8s >= %s\n" "$1" "$v" "$3"
  else
    printf "ERROR: %-10s is TOO OLD (%s or later required)\n" "$1" "$3"
    fail=$((fail + 1)); return 1
  fi
}

ver_kernel() {
  local kver
  kver=$(uname -r | grep -E -o '^[0-9\.]+')
  if printf '%s\n' "$1" "$kver" | sort --version-sort --check &>/dev/null; then
    printf "OK:    Linux kernel %s >= %s\n" "$kver" "$1"
  else
    printf "ERROR: Linux kernel (%s) is TOO OLD (%s or later required)\n" "$kver" "$1"
    fail=$((fail + 1))
  fi
}

alias_check() {
  if "$1" --version 2>&1 | grep -qi "$2"; then
    printf "OK:    %-4s is %s\n" "$1" "$2"
  else
    printf "ERROR: %-4s is NOT %s\n" "$1" "$2"; fail=$((fail + 1))
  fi
}

echo "== Host check: $(date) on $(uname -srm)"

ver_check Coreutils sort 8.1 || bail "Coreutils too old, stop"
ver_check Bash      bash    3.2
ver_check Binutils  ld      2.13.1
ver_check Bison     bison   2.7
ver_check Diffutils diff    2.8.1
ver_check Findutils find    4.2.31
ver_check Gawk      gawk    4.0.1
ver_check GCC       gcc     5.4
ver_check "GCC(C++)" g++    5.4
ver_check Grep      grep    2.5.1a
ver_check Gzip      gzip    1.3.12
ver_check M4        m4      1.4.10
ver_check Make      make    4.0
ver_check Patch     patch   2.5.4
ver_check Perl      perl    5.8.8
ver_check Python    python3 3.4
ver_check Sed       sed     4.1.5
ver_check Tar       tar     1.22
ver_check Texinfo   texi2any 5.0
ver_check Xz        xz      5.0.0
ver_kernel 5.4

if mount | grep -q 'devpts on /dev/pts' && [[ -e /dev/ptmx ]]; then
  echo "OK:    kernel supports UNIX 98 PTY"
else
  echo "ERROR: kernel does NOT support UNIX 98 PTY"; fail=$((fail + 1))
fi

alias_check awk  GNU
alias_check yacc Bison
alias_check sh   Bash

tmp=$(mktemp -d)
if printf 'int main(){}' | g++ -x c++ -o "$tmp/a.out" -; then
  echo "OK:    g++ works"
else
  echo "ERROR: g++ does NOT work"; fail=$((fail + 1))
fi
rm -rf "$tmp"

if [[ -n "$(nproc)" ]]; then
  echo "OK:    nproc reports $(nproc) logical cores"
else
  echo "ERROR: nproc is not available"; fail=$((fail + 1))
fi

echo "== Result: $fail problem(s). Log: $log_file"
[[ "$fail" -eq 0 ]]
