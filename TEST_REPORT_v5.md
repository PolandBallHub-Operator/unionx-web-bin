# UnionX V5: Unix/POSIX Compatibility Test Report

> **Status:** Community testing / unofficial. **Not POSIX certification.**  
> **Environment:** UnionX `6.1.0-web`, `purejs`, `/bin/sh`  
> **Test date (reported by runtime):** 2026-12-22 23:28:13 GMT  
> **Source:** User-provided terminal logs, screenshots, and `teskresult 1.txt`.

## Executive summary

UnionX V5 is a browser-hosted, JavaScript-based Unix-like runtime. It implements a POSIX-style shell, virtual process and filesystem facilities, user/group identities, and a GUI desktop. These observations do **not** establish Linux kernel, ELF binary, or complete POSIX API compatibility.

| Test suite | PASS | FAIL | SKIP | Total | Raw pass rate |
|---|---:|---:|---:|---:|---:|
| UnixGeek.sh V1 | 66 | 2 | 0 | 68 | 97.06% |
| UnixGeek.sh V2 | **304** | **4** | **0** | **308** | **98.70%** |

V1's two failures were attributed to an incorrect `awk` expected value and an extra background-job notification. V2's four failures are analyzed below. **Do not interpret these percentages as POSIX conformance scores:** V2 includes 200 repetitive arithmetic cases.

## V2 coverage and results

| Category | Test IDs | PASS | FAIL | Notes |
|---|---|---:|---:|---|
| Shell basics | 001–020 | 20 | 0 | Branching, loops, functions, subshells |
| Arithmetic expansion | 021–220 | 200 | 0 | 50 sets of add/subtract/multiply/divide |
| Arithmetic operators | 221–237 | 17 | 0 | Precedence, bitwise, logical, ternary |
| Variables | 238–253 | 15 | 1 | Incorrect expected value in test 247 |
| Redirection | 254–263 | 9 | 1 | Test 263 captures stdout, discards stderr |
| Filesystem | 264–278 | 15 | 0 | Links, chmod, umask, file operations |
| Unix utilities | 279–292 | 14 | 0 | cat, grep, sed, awk, sort, wc, etc. |
| Processes | 293–297 | 3 | 2 | Job notifications included in captured stdout |
| Advanced shell | 298–308 | 11 | 0 | read, shift, glob, tests |
| **Total** | **001–308** | **304** | **4** | |

## Four recorded FAIL cases

### #247: Long prefix removal

```sh
X=abcabc; printf %s "${X##abc}"
```

- Expected by script: `def`
- Actual: `abc`
- **Assessment:** Test expectation is wrong; `abc` is correct for this expression. Change expected value to `abc`.

### #263: stderr to stdout

```sh
printf YES >&2
```

- Expected by script: `YES` in captured stdout
- Actual captured stdout: empty
- **Assessment:** Test harness discards stderr (`2>/dev/null`); the code redirects to stderr, **not** stdout. To test merging, use `printf YES >&2` with `2>&1` on the tested command, or test `printf YES 2>&1` separately with appropriate capture.

### #294 and #297: Background wait / wait exit status

Observed outputs:

```text
[1] 388
0
```

```text
[1] 395
0
```

- Expected by script: `0` only
- **Assessment:** A background job notification was included in captured stdout; `wait` returned `0`. The test is overly strict about auxiliary output. **Whether this notification stream matches all POSIX requirements is not established.** Re-run with separate capture of stdout/stderr and timing checks.

**Adjusted interpretation:** All 308 cases have results consistent with their intended basic functionality after accounting for test-design issues, but the official observed score remains **304/308** until a corrected suite is run.

## Additional manual tests (outside UnixGeek V2)

| Area | Evidence | Status |
|---|---|---|
| POSIX-style shell | `if`, `for`, `while`, `case`, functions, substitutions, subshell isolation | Observed working |
| Process tracking | PID/PPID, `/proc/self/status`, `ps -ef` | Observed working |
| Background jobs and wait | `date; sleep 5 & wait; date` yielded a five-second difference | Observed working |
| Signals | `kill` led to a `Z` state for a `sleep` process | Partial; signal traps for TERM/INT did not print expected output |
| Permissions | `chmod 000` followed by unprivileged `cat` produced `Permission denied` | Observed working |
| Privilege switching | `sudo -u user id` reported UID/GID 1000; GUI terminal also reported user identity | Observed working |
| Package permissions | Unprivileged `pkg update` reported permission denied for `/var/lib/pkg/repositories.json` | Observed |
| Links | `ln -s` and `ln` tests succeeded | Observed working |
| FD redirection | `sh -c 'echo hello >&3' 3>fdtest` and reading file worked | Observed working |
| `/proc/self/fd` | Path not found | Not provided |
| FIFO utility | `mkfifo` command not found | Not provided by tested PATH |
| Shell implementation | `bash --version` identified `Unionx POSIX shell` | Not GNU Bash |
| Command implementation | `/bin/cp` begins `#!binjs`, uses `ctx.fs` methods; reported 171 lines / 6,392 bytes | JavaScript command observed |
| GUI | EDM login and desktop, terminal under UID 1000 | Visual/terminal evidence; X11 protocol support unverified |
| Packages | `pkg` help shows update/search/install/remove/upgrade/list/info | CLI surface observed; dependency resolution unverified |

## What remains unverified

- Full POSIX C library and system interfaces (`fork`, `execve`, `waitpid`, threads, sockets).
- Signal delivery/trap semantics beyond the observed cases.
- Named pipes/FIFOs, Unix-domain sockets, IPC, file locking.
- Access control corner cases: supplementary groups, ACLs, sticky bit, setuid/setgid, races.
- Real Linux ELF binary compatibility and Linux syscall ABI.
- Filesystem durability, crash recovery, actual ext4 interoperability, mount semantics.
- Whether the GUI implements X11 wire protocol or only an X11-inspired interface.
- Package dependency resolution, integrity checks, transaction rollback, and repository trust.

## Recommended next testing phase

1. **Fix the test harness** for cases 247, 263, 294, 297; report stdout, stderr and exit status independently.
2. **Test semantics rather than repetition:** signal handlers, error exits, quoting, field splitting, glob corner cases, redirection order, `set -e`/`set -u`.
3. **Test process lifecycle:** wait on explicit PIDs, orphan reparenting, process groups and signal propagation.
4. **Test filesystem boundaries:** symlink loops, hardlink metadata, rename atomicity, umask inheritance, permission denial across users.
5. **Test persistence and packaging:** restart/reload persistence, corrupted virtual disks, package install/upgrade/remove and failure recovery (use disposable environment).
6. **Cross-check on reference shells** such as dash, bash in POSIX mode, and BSD sh; record environment versions.

## Reproducing the test

Run the corresponding `UnixGeek.sh` version with a POSIX-like shell:

```sh
sh UnixGeek.sh
cat /teskresult.txt
```

**Caution:** The script overwrites `/teskresult.txt`, requires permission to write at filesystem root, and creates a temporary directory. On incomplete or toy Unix/Linux simulations it may fail to parse, stop midway, or **produce no result file at all**. No report does **not** imply 0% compatibility.

## Interpretation

UnionX V5 demonstrates substantial compatibility with the **sampled shell/userland behavior** and integrates several Unix-like OS abstractions. The evidence does **not** justify calling it a certified POSIX system, a Linux kernel emulator, or a fully binary-compatible Linux distribution.

---

*This report is based on provided test output and observations, not an independent source-code audit or formal standards test.*
