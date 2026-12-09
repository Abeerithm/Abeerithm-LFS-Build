# Scripts

The LFS system in this repository was built **by hand**, following the LFS 13.0-systemd book command by command. These scripts are not an automated LFS build. They handle the repetitive, error-prone parts around the manual work: checking the host, verifying sources, entering and leaving the chroot, and logging each package build in the same way.

All scripts use `set -euo pipefail` and pass [ShellCheck](https://www.shellcheck.net/) in CI.

| Script | Stage | Runs as | Purpose |
|---|---|---|---|
| [`00-host-check.sh`](00-host-check.sh) | Ch. 2 | host user | The book's `version-check.sh`, plus a failure count, a non-zero exit code, and a log file |
| [`01-verify-sources.sh`](01-verify-sources.sh) | Ch. 3 | host user | `md5sum -c` against the book's `md5sums`; prints only failures and keeps the full log |
| [`chapter-07-chroot/enter-chroot.sh`](chapter-07-chroot/enter-chroot.sh) | Ch. 7+ | host root | Mounts the virtual kernel filesystems (idempotent) and enters the chroot with a clean environment |
| [`chapter-07-chroot/exit-chroot-safe.sh`](chapter-07-chroot/exit-chroot-safe.sh) | Ch. 7+ | host root | Checks for processes still using `$LFS`, then unmounts in reverse order and verifies the result |
| [`build-pkg.sh`](build-pkg.sh) | Ch. 8 | chroot root | Extracts a package, runs a hand-written commands file, timestamps every output line, records status and duration, and removes the tree only on success |
| [`lib/common.sh`](lib/common.sh) | all | n/a | Shared logging and precondition helpers |

## Logging layout

```text
$LFS/var/log/lfs-build/              (seen as /var/log/lfs-build inside chroot)
├── verify-sources-<timestamp>.log
├── <package>.log                    full build output, each line timestamped
└── summary.tsv                      package, status, seconds, finished
```

`summary.tsv` provides per-package build times, which are used later in the benchmarks.

## Security notes

- The scripts that need root check for it explicitly and exit early otherwise.
- Temporary files use `mktemp`, never a fixed path in `/tmp`: a predictable name written by root can be pre-created or symlinked by another user.
- Mount checks use exact mount points (`findmnt <target>`) rather than `findmnt | grep`, which would also match unrelated paths such as `/mnt/lfs2`.
- The chroot starts through `env -i`, so no host environment variables leak into the build.

## Checking the scripts locally

```bash
shellcheck -x scripts/*.sh scripts/lib/*.sh scripts/chapter-07-chroot/*.sh
```
