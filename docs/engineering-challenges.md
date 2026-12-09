# Engineering Challenges and Troubleshooting Log

This file records the real problems met while building LFS 13.0-systemd inside a Debian VirtualBox VM. Every entry is backed by a screenshot in `screenshots/` or by notes in the chapter documents.

Each entry follows the same structure:

- **Symptom**: what was observed.
- **Diagnosis**: how the cause was isolated.
- **Root cause**: what was actually wrong.
- **Resolution**: what was changed, or why no change was needed.
- **Lesson**: what carries over to future builds.

Entries marked `TODO` are waiting for details from the build author. They are left blank on purpose rather than guessed.

## Summary

| # | Package / stage | Class | Outcome |
|---|---|---|---|
| 1 | Glibc 2.43 tests | Resource contention in the VM | Fixed by re-running isolated tests with a larger timeout |
| 2 | Glibc 2.43 install | Build-script defect from an earlier `sed` edit | Fixed in the Makefile before continuing |
| 3 | Chapter 7 chroot entry | Expected bootstrap state | Resolved by creating `/etc/passwd` and `/etc/group` |
| 4 | Kbd 2.9.0 tests | Missing library SONAME symlink | Fixed by creating `libbz2.so.1` |
| 5 | Util-linux 2.41.3 tests | Test flakiness under parallel load | Isolated re-run passed |
| 6 | Systemd 259.1 tests | Known chroot failure and a fuzz-test timeout | Timeout re-run passed; one documented known failure |
| 7 | Coreutils 9.10 tests | Environment (terminal / pty) | Accepted; skipped on the later run |
| 8 | Perl 5.42.0 tests | Environment (IPv6 network reachability) | Accepted after diagnosis |
| 9 | Tar 1.35 tests | Known upstream / LFS limitation | Accepted, documented by the LFS book |
| 10 | E2fsprogs 1.47.3 tests | Known failure | Accepted, documented by the LFS book |
| 11 | Vim 9.2.0078 tests | Known flaky test | Accepted, documented by the LFS book |

---

## 1. Glibc test timeouts inside VirtualBox

**Symptom.** Several Glibc tests failed with timeouts.

**Diagnosis.** The failures matched periods of high load in the VM: the GNOME desktop and Firefox were running, and I/O wait was high. The failing tests were re-run one at a time.

**Root cause.** Resource contention in the VM, not a defect in the built library.

**Resolution.** Unneeded applications were closed and each failed test was re-run alone with a larger timeout:

```bash
TIMEOUTFACTOR=30 make -j1 test t=<test-name>
```

These passed when run alone:

```text
stdlib/test-bz22786
stdlib/test-cxa_atexit-race2
libio/tst-asprintf-null
```

The remaining failure, `io/tst-lchmod`, is expected inside the chroot environment.

**Lesson.** A timeout is not a functional failure until it reproduces on an idle machine. Separate "slow" from "broken" before accepting or fixing anything.

---

## 2. Glibc install: `cho: command not found`

**Symptom.**

```text
/bin/sh: line 1: cho: command not found
```

**Root cause.** An earlier `sed` command changed a Makefile so that `$echo` remained where `echo` was expected. The shell expanded `$e` as an empty variable, which left `cho`.

**Resolution.** The Makefile was corrected before the install continued.

**TODO.** Record the exact `sed` command and the exact correction.

**Lesson.** Check every in-place `sed` edit with `grep` or `diff` before building. A silent text substitution can fail much later, in a different step.

---

## 3. `I have no name!` after entering chroot

**Symptom.**

```text
(lfs chroot) I have no name!:/#
```

**Root cause.** `/etc/passwd` did not exist yet, so UID 0 could not be resolved to a name.

**Resolution.** `/etc/passwd` and `/etc/group` were created, and then the shell was restarted with `exec /usr/bin/bash --login`.

**Lesson.** This is the expected state at this point in Chapter 7, not a fault. Knowing the expected state at each step avoids wasted debugging.

---

## 4. Kbd 2.9.0: `libkbdfile` test fails because `libbz2.so.1` is missing

Evidence:
[failing test](../screenshots/chapter-08/package-tests/chapter8-kbd-2.9.0-tests-one-fail-investigate.png),
[diagnosis and fix](../screenshots/chapter-08/post-install-verification/chapter8-kbd-2.9.0-libbz2-compat-symlink-created.png),
[passing re-run](../screenshots/chapter-08/package-tests/chapter8-kbd-2.9.0-tests-pass-after-libbz2-fix.png)

**Symptom.** 51 tests ran, and test 55 (`libkbdfile.at:76`) failed unexpectedly.

**Diagnosis.**

1. `ls -l /usr/lib/libbz2*` showed `libbz2.so`, `libbz2.so.1.0`, and `libbz2.so.1.0.8`, but no `libbz2.so.1`.
2. `grep -R libbz2` in the kbd source found `src/libkbdfile/kbdfile-bzip2.c`, which loads the library at run time with `dlopen` under the exact name `"libbz2.so.1"`.

**Root cause.** Kbd loads bzip2 support at run time by SONAME. The bzip2 install provided the `.so.1.0` name but not `.so.1`, so `dlopen()` failed and the compressed-keymap test failed.

**Resolution.**

```bash
ln -sfv libbz2.so.1.0.8 /usr/lib/libbz2.so.1
```

The kbd test suite then passed.

**Lesson.** `ldd` cannot show libraries that are loaded with `dlopen()`. When a link-time check looks clean but a run-time feature fails, search the source for the `dlopen` name.

**TODO.** Confirm whether the bzip2 install step from the book was followed exactly, or whether a step was skipped that should have created this link.

---

## 5. Util-linux 2.41.3: `script/options` fails under the full suite

Evidence:
[failure](../screenshots/chapter-08/package-tests/chapter8-util-linux-2.41.3-tests-one-failure-script-options.png),
[isolated re-run](../screenshots/chapter-08/package-tests/chapter8-util-linux-2.41.3-script-options-rerun-pass.png)

**Symptom.** 1 of 337 tests failed: `script/options`.

**Diagnosis.** The failing test was re-run alone as the unprivileged `tester` user:

```bash
su tester -c "bash tests/run.sh --srcdir=$PWD --builddir=$PWD script/options"
```

All 5 sub-tests passed (append, force, quiet, return, size).

**Root cause.** Timing sensitivity when the test runs alongside the whole suite. It is not a functional defect in `script`.

**Lesson.** Re-run a failing test alone before treating it as a real failure, and keep both outputs as evidence.

---

## 6. Systemd 259.1: one known failure and one fuzz-test timeout

Evidence:
[summary](../screenshots/chapter-08/package-tests/chapter8-systemd-259.1-test-summary.png),
[re-run](../screenshots/chapter-08/package-tests/chapter8-systemd-259.1-fuzz-compress-rerun-pass.png)

**Symptom.** 1706 tests passed, 1 failed, 1 timed out, and 33 were skipped. The failures were:

- `core - systemd:test-namespace`: failed with SIGABRT.
- `fuzz - systemd:fuzz-compress_issue-36472`: timed out after 62 s.

**Diagnosis.**

- `test-namespace`: the LFS book says this test "is known to fail in the LFS chroot environment".
- `fuzz-compress`: the first re-run attempt used the wrong test name. `meson test --list` found the full name, and the test was then re-run alone with a longer timeout:

```bash
meson test 'systemd:fuzz-compress_issue-36472' --print-errorlogs --timeout-multiplier 4
```

It passed in 234 s.

**Root cause.** The fuzz test needs about 4x the default timeout on this VM. The namespace test needs kernel features that are not available inside chroot.

**Lesson.** Use the runner's own listing (`meson test --list`) instead of guessing test names. Note the real runtime, because it says something about how fast the VM is.

---

## 7. Coreutils 9.10: `test-getlogin` assertion

Evidence: [failure](../screenshots/chapter-08/package-tests/chapter8-coreutils-9.10-test-getlogin-pty-failure.png)

**Symptom.** In the gnulib tests, 525 passed, 54 were skipped, and 1 failed:

```text
test-getlogin.h:45: assertion 'err == ENOTTY || err == EINVAL || err == ENXIO' failed
```

**Diagnosis.** The failure was located with `grep` on `gnulib-tests/test-suite.log`. `getlogin()` depends on the controlling terminal and on login records. Inside a chroot started from a graphical terminal, neither matches what the test expects. The LFS book warns that "two tests may be broken if building LFS in a graphical terminal".

**Resolution.** Accepted as environment-specific. In [the later run](../screenshots/chapter-08/package-tests/chapter8-coreutils-9.10-tests-pass.png), FAIL went from 1 to 0 and SKIP went from 54 to 55 out of the same 580 tests. In other words, `test-getlogin` was skipped in that run, not fixed. This is recorded honestly rather than as a pass.

**TODO.** Record how the second run was started (for example, from a different terminal or session).

---

## 8. Perl 5.42.0: `Net-Ping` ICMPv6 test

Evidence:
[failure](../screenshots/chapter-08/package-tests/chapter8-perl-5.42.0-net-ping-icmpv6-test-failure.png),
[environment diagnosis](../screenshots/chapter-08/package-tests/chapter8-perl-5.42.0-net-ping-icmpv6-environment-failure.png)

**Symptom.** `dist/Net-Ping/t/501_ping_icmpv6.t` failed 1 of 3 sub-tests.

**Diagnosis.**

1. Running the test directly first failed with `Can't load module Fcntl, dynamic loading not available`. This was caused by running the uninstalled `./perl` without its library path, not by the test itself.
2. With `LD_LIBRARY_PATH=$PWD` set, the test ran: an ICMPv6 ping to `2001:4860:4860::8888` passed, and the ping to the non-routable `2001:4860:4860::1234` failed.

**Root cause.** The test depends on the VM's IPv6 network behavior, not on Perl.

**Lesson.** An uninstalled interpreter needs its build tree on the library path. Separate the harness problem from the test problem before drawing conclusions.

---

## 9. Tar 1.35: `capabilities: binary store/restore`

Evidence: [failure](../screenshots/chapter-08/package-tests/chapter8-tar-1.35-tests-one-fail-investigate.png), [log](../screenshots/chapter-08/package-tests/chapter8-tar-1.35-tests-expected-capabilities-fail.png)

224 tests ran, and test 233 (`capabs_raw01.at`) failed. The LFS book says: "One test, capabilities: binary store/restore, is known to fail if it is run because LFS lacks selinux". Accepted.

## 10. E2fsprogs 1.47.3: `m_assume_storage_prezeroed`

Evidence: [failure](../screenshots/chapter-08/package-tests/chapter8-e2fsprogs-1.47.3-tests-known-failure.png)

390 tests passed and 1 failed. The LFS book says: "One test named `m_assume_storage_prezeroed` is known to fail." Accepted.

## 11. Vim 9.2.0078: `Test_client_server_stopinsert`

Evidence: [failure](../screenshots/chapter-08/package-tests/chapter8-vim-9.2.0078-known-client-server-test-failure.png)

The test was retried 5 times and ended with "Flaky test failed too often, giving up". The LFS book says: "Two tests, Test_client_server_stopinsert() and Test_popup_setbuf(), are known to fail on some systems." Accepted.

---

## Method used for every test failure

1. Never skip a test suite to save time.
2. Find the exact failing test from the log, not from the scrolling summary.
3. Check the LFS book's notes on known failures for that package.
4. Re-run the test alone, with `-j1` and a larger timeout if needed.
5. Classify the result as a real defect, an environment issue, flakiness, or a known failure.
6. Keep a screenshot of both the failure and the diagnosis.
