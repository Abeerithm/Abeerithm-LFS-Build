# Chapter 8: Installing Basic System Software

## Summary

| Item | Value |
|---|---|
| LFS version | 13.0-systemd |
| Status | **Completed** on 31 July 2026 |
| Environment | LFS chroot, inside a Debian 13 VirtualBox VM |
| Architecture | x86_64 |
| Key versions | GCC 15.2.0, Glibc 2.43, systemd 259.1, GRUB 2.14, OpenSSL 3.6.1 |

This chapter builds the permanent userspace of the LFS system: core libraries, compilers and development tools, command-line utilities, system services, and administration tools. Each package is compiled natively inside the chroot with the temporary tools from Chapter 7.

## Method

For every package:

1. Extract a clean source tree.
2. Configure, build, and run the test suite when the book provides one.
3. Compare any failure with the book's list of known failures. If it is not listed, isolate it and re-run it (see [engineering-challenges.md](engineering-challenges.md)).
4. Install, then verify the result: version check, the expected files, and the dynamic linker.
5. Remove the source tree.

## Test failures and how they were resolved

| Package | Result | Resolution |
|---|---|---|
| Glibc 2.43 | Timeouts under VM load; `io/tst-lchmod` | Re-run alone with `TIMEOUTFACTOR=30`; `tst-lchmod` is expected in chroot |
| Kbd 2.9.0 | `libkbdfile` test failed | **Fixed**: created the missing `libbz2.so.1` link |
| Util-linux 2.41.3 | `script/options` failed in the full suite | Passed when re-run alone |
| Systemd 259.1 | `test-namespace` failed; fuzz test timed out | Namespace failure is known in chroot; the fuzz test passed with a 4x timeout |
| Coreutils 9.10 | `test-getlogin` failed | Terminal / pty environment; skipped on the later run |
| Perl 5.42.0 | `Net-Ping` ICMPv6 test failed | Depends on the VM's network |
| Tar 1.35 | Capabilities store/restore failed | Known: LFS has no SELinux |
| E2fsprogs 1.47.3 | `m_assume_storage_prezeroed` failed | Known failure listed in the book |
| Vim 9.2.0078 | `Test_client_server_stopinsert` failed | Known flaky test listed in the book |

Full diagnosis for each one: [engineering-challenges.md](engineering-challenges.md).

## Evidence index

### Core toolchain

| Package | Version | Evidence | Screenshot |
|---|---|---|---|
| gcc | 15.2.0 | postinstall sanity | [view](../screenshots/chapter-08/core-toolchain/chapter8-gcc-15.2.0-postinstall-sanity.png) |
| gcc | 15.2.0 | version check | [view](../screenshots/chapter-08/core-toolchain/chapter8-gcc-15.2.0-version-check.png) |
| glibc | 2.43 | version check | [view](../screenshots/chapter-08/core-toolchain/chapter8-glibc-2.43-version-check.png) |
| glibc |  | postinstall verification | [view](../screenshots/chapter-08/core-toolchain/chapter8-glibc-postinstall-verification.png) |

### Compression libraries

| Package | Version | Evidence | Screenshot |
|---|---|---|---|
| bzip2 | 1.0.8 | postinstall verification | [view](../screenshots/chapter-08/compression-libraries/chapter8-bzip2-1.0.8-postinstall-verification.png) |
| xz |  | postinstall verification | [view](../screenshots/chapter-08/compression-libraries/chapter8-xz-postinstall-verification.png) |
| zlib | 1.3.2 | postinstall verification | [view](../screenshots/chapter-08/compression-libraries/chapter8-zlib-1.3.2-postinstall-verification.png) |
| zstd |  | postinstall verification | [view](../screenshots/chapter-08/compression-libraries/chapter8-zstd-postinstall-verification.png) |

### Shell and text tools

| Package | Version | Evidence | Screenshot |
|---|---|---|---|
| bash |  | postinstall verification | [view](../screenshots/chapter-08/shell-and-text-tools/chapter8-bash-postinstall-verification.png) |
| file |  | postinstall verification | [view](../screenshots/chapter-08/shell-and-text-tools/chapter8-file-postinstall-verification.png) |
| m4 |  | postinstall verification | [view](../screenshots/chapter-08/shell-and-text-tools/chapter8-m4-postinstall-verification.png) |
| readline |  | postinstall verification | [view](../screenshots/chapter-08/shell-and-text-tools/chapter8-readline-postinstall-verification.png) |

### Package test suites

| Package | Version | Evidence | Screenshot |
|---|---|---|---|
| autoconf | 2.72 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-autoconf-2.72-tests-pass.png) |
| automake | 1.18.1 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-automake-1.18.1-tests-pass.png) |
| bison | 3.8.2 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-bison-3.8.2-tests-pass.png) |
| coreutils | 9.10 | test getlogin pty failure | [view](../screenshots/chapter-08/package-tests/chapter8-coreutils-9.10-test-getlogin-pty-failure.png) |
| coreutils | 9.10 | tests one failure | [view](../screenshots/chapter-08/package-tests/chapter8-coreutils-9.10-tests-one-failure.png) |
| coreutils | 9.10 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-coreutils-9.10-tests-pass.png) |
| dbus | 1.16.2 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-dbus-1.16.2-tests-pass.png) |
| diffutils | 3.12 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-diffutils-3.12-tests-pass.png) |
| e2fsprogs | 1.47.3 | tests known failure | [view](../screenshots/chapter-08/package-tests/chapter8-e2fsprogs-1.47.3-tests-known-failure.png) |
| expat | 2.7.4 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-expat-2.7.4-tests-pass.png) |
| findutils | 4.10.0 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-findutils-4.10.0-tests-pass.png) |
| gawk | 5.3.2 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-gawk-5.3.2-tests-pass.png) |
| gdbm | 1.26 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-gdbm-1.26-tests-pass.png) |
| grep | 3.12 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-grep-3.12-tests-pass.png) |
| groff | 1.23.0 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-groff-1.23.0-tests-pass.png) |
| gzip | 1.14 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-gzip-1.14-tests-pass.png) |
| inetutils | 2.7 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-inetutils-2.7-tests-pass.png) |
| intltool | 0.51.0 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-intltool-0.51.0-tests-pass.png) |
| kbd | 2.9.0 | tests one fail investigate | [view](../screenshots/chapter-08/package-tests/chapter8-kbd-2.9.0-tests-one-fail-investigate.png) |
| kbd | 2.9.0 | tests pass after libbz2 fix | [view](../screenshots/chapter-08/package-tests/chapter8-kbd-2.9.0-tests-pass-after-libbz2-fix.png) |
| libffi | 3.5.2 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-libffi-3.5.2-tests-pass.png) |
| libtool | 2.5.4 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-libtool-2.5.4-tests-pass.png) |
| make | 4.4.1 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-make-4.4.1-tests-pass.png) |
| man-db | 2.13.1 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-man-db-2.13.1-tests-pass.png) |
| patch | 2.8 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-patch-2.8-tests-pass.png) |
| perl | 5.42.0 | net ping icmpv6 environment failure | [view](../screenshots/chapter-08/package-tests/chapter8-perl-5.42.0-net-ping-icmpv6-environment-failure.png) |
| perl | 5.42.0 | net ping icmpv6 test failure | [view](../screenshots/chapter-08/package-tests/chapter8-perl-5.42.0-net-ping-icmpv6-test-failure.png) |
| procps-ng | 4.0.6 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-procps-ng-4.0.6-tests-pass.png) |
| psmisc | 23.7 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-psmisc-23.7-tests-pass.png) |
| sed | 4.9 | configure complete | [view](../screenshots/chapter-08/package-tests/chapter8-sed-4.9-configure-complete.png) |
| sed | 4.9 | configure start | [view](../screenshots/chapter-08/package-tests/chapter8-sed-4.9-configure-start.png) |
| sed | 4.9 | html success | [view](../screenshots/chapter-08/package-tests/chapter8-sed-4.9-html-success.png) |
| sed | 4.9 | make success | [view](../screenshots/chapter-08/package-tests/chapter8-sed-4.9-make-success.png) |
| sed | 4.9 | tests pass | [view](../screenshots/chapter-08/package-tests/chapter8-sed-4.9-tests-pass.png) |
| systemd | 259.1 | fuzz compress rerun pass | [view](../screenshots/chapter-08/package-tests/chapter8-systemd-259.1-fuzz-compress-rerun-pass.png) |
| systemd | 259.1 | test summary | [view](../screenshots/chapter-08/package-tests/chapter8-systemd-259.1-test-summary.png) |
| tar | 1.35 | tests expected capabilities fail | [view](../screenshots/chapter-08/package-tests/chapter8-tar-1.35-tests-expected-capabilities-fail.png) |
| tar | 1.35 | tests one fail investigate | [view](../screenshots/chapter-08/package-tests/chapter8-tar-1.35-tests-one-fail-investigate.png) |
| texinfo | 7.2 | tests success | [view](../screenshots/chapter-08/package-tests/chapter8-texinfo-7.2-tests-success.png) |
| util-linux | 2.41.3 | script options rerun pass | [view](../screenshots/chapter-08/package-tests/chapter8-util-linux-2.41.3-script-options-rerun-pass.png) |
| util-linux | 2.41.3 | tests one failure script options | [view](../screenshots/chapter-08/package-tests/chapter8-util-linux-2.41.3-tests-one-failure-script-options.png) |
| vim | 9.2.0078 | known client server test failure | [view](../screenshots/chapter-08/package-tests/chapter8-vim-9.2.0078-known-client-server-test-failure.png) |

### Post-install verification

| Package | Version | Evidence | Screenshot |
|---|---|---|---|
| coreutils | 9.10 | check root complete | [view](../screenshots/chapter-08/post-install-verification/chapter8-coreutils-9.10-check-root-complete.png) |
| dbus | 1.16.2 | machine id symlink | [view](../screenshots/chapter-08/post-install-verification/chapter8-dbus-1.16.2-machine-id-symlink.png) |
| dbus | 1.16.2 | postinstall verification | [view](../screenshots/chapter-08/post-install-verification/chapter8-dbus-1.16.2-postinstall-verification.png) |
| e2fsprogs | 1.47.3 | postinstall verification | [view](../screenshots/chapter-08/post-install-verification/chapter8-e2fsprogs-1.47.3-postinstall-verification.png) |
| grub | 2.14 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-grub-2.14-install-success.png) |
| gzip | 1.14 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-gzip-1.14-install-success.png) |
| iproute2 | 6.18.0 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-iproute2-6.18.0-install-success.png) |
| jinja2 | 3.1.6 | wheel build success | [view](../screenshots/chapter-08/post-install-verification/chapter8-jinja2-3.1.6-wheel-build-success.png) |
| kbd | 2.9.0 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-kbd-2.9.0-install-success.png) |
| kbd | 2.9.0 | libbz2 compat symlink created | [view](../screenshots/chapter-08/post-install-verification/chapter8-kbd-2.9.0-libbz2-compat-symlink-created.png) |
| libpipeline | 1.5.8 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-libpipeline-1.5.8-install-success.png) |
| make | 4.4.1 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-make-4.4.1-install-success.png) |
| man-db | 2.13.1 | postinstall verification | [view](../screenshots/chapter-08/post-install-verification/chapter8-man-db-2.13.1-postinstall-verification.png) |
| markupsafe | 3.0.3 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-markupsafe-3.0.3-install-success.png) |
| markupsafe | 3.0.3 | wheel build success | [view](../screenshots/chapter-08/post-install-verification/chapter8-markupsafe-3.0.3-wheel-build-success.png) |
| openssl | 3.6.1 | config success | [view](../screenshots/chapter-08/post-install-verification/chapter8-openssl-3.6.1-config-success.png) |
| patch | 2.8 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-patch-2.8-install-success.png) |
| procps-ng | 4.0.6 | postinstall verification | [view](../screenshots/chapter-08/post-install-verification/chapter8-procps-ng-4.0.6-postinstall-verification.png) |
| psmisc | 23.7 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-psmisc-23.7-install-success.png) |
| systemd | 259.1 | build success | [view](../screenshots/chapter-08/post-install-verification/chapter8-systemd-259.1-build-success.png) |
| systemd | 259.1 | postinstall verification | [view](../screenshots/chapter-08/post-install-verification/chapter8-systemd-259.1-postinstall-verification.png) |
| tar | 1.35 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-tar-1.35-install-success.png) |
| texinfo | 7.2 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-texinfo-7.2-install-success.png) |
| vim | 9.2.0078 | complete | [view](../screenshots/chapter-08/post-install-verification/chapter8-vim-9.2.0078-complete.png) |
| vim | 9.2.0078 | install success | [view](../screenshots/chapter-08/post-install-verification/chapter8-vim-9.2.0078-install-success.png) |
| xml-parser | 2.47 | makefile success | [view](../screenshots/chapter-08/post-install-verification/chapter8-xml-parser-2.47-makefile-success.png) |

### Chapter completion

| Package | Version | Evidence | Screenshot |
|---|---|---|---|
| final |  | verification | [view](../screenshots/chapter-08/chapter-completion/chapter8-final-verification.png) |

## Final result

The permanent LFS userspace is installed and verified. The next steps are Chapter 9 (System Configuration) and Chapter 10 (kernel and bootloader).
