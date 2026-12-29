# UnionX コマンド API リファレンス(v8 posix-plus)

> **v8 posix-plus 版**: 本文の既存部分は v1 で確認した内容を引き継いでいます。v8 の追加分と既知の問題は末尾と `COMPARE_v1_v8.md` を参照してください。

`unionx-upp-v8.js` に同梱されているコマンド（`/bin`・`/usr/bin`・`/sbin`・`/usr/sbin`）の一覧と仕様です。
シンタックス・オプション・説明は、OS内部の man ページ（`/usr/share/man/man1`・`man8`、`man <コマンド>` で閲覧可能）の内容をそのまま整理したもので、説明文は原文（英語）のままです。

- すべてのコマンドは VFS 上の実行ファイル（`#!/bin/js` または `#!/bin/sh`）で、`PATH` 経由で実行されます。
- シェルは POSIX sh 互換（`/bin/sh`。`/bin/bash`・`/bin/dash`・`/usr/bin/sh` は同じ実体を指します）で、パイプ・リダイレクト・変数展開・関数・ジョブ制御が使えます。
- `(8)` が付くコマンドは管理系で、多くは root 権限が必要です。
- プログラムから呼ぶ場合は `Unionx.exec('ls -l /etc')`（または `sysAPI.execCommand`）を使います（別ファイル `UnionX-API.md` §2・§4 参照）。コマンド自作の仕様は同ファイル §12 を参照してください。U-OS との互換性は同ファイル §16 にまとめています。

> **表記について**: 製品名は「UnionX」、コード上の識別子（グローバル `Unionx`、DOMイベント `unionx:*` など）は大文字小文字を区別して `Unionx` / `unionx` と書きます。
> man ページ由来の英語説明文中では OS 名が `Unionx` と表記されます（`uname -s` や `/etc/os-release` の `NAME` も `Unionx`）。
> コマンドの仕様・オプションは U-OS 版と同一です（§ U-OS との差分を参照）。

## 目次

- [ファイル操作](#ファイル操作)（ls, pwd, cat, cp, mv, rm, mkdir, rmdir, touch, ln, readlink, realpath, basename, dirname, stat, file, chmod, chown, chgrp, umask, find, which, whereis, xxd, base64, sha256sum）
- [テキスト処理](#テキスト処理)（echo, printf, head, tail, wc, sort, uniq, tr, cut, tee, xargs, grep, sed, awk, diff, less, more, seq, expr, test, nano）
- [圧縮・アーカイブ](#圧縮アーカイブ)（tar, gzip, gunzip, zcat, zip, unzip, zipinfo）
- [シェル・環境](#シェル環境)（sh, alias, unalias, env, printenv, export, unset, source, type, clear, history, help, man, apropos, whatis, cd, exit, sleep, true, false）
- [ユーザー・認証](#ユーザー認証)（su, login, logout, whoami, who, w, id, groups, last, passwd, gpasswd）
- [システム情報・プロセス](#システム情報プロセス)（uname, uptime, date, hostname, hostnamectl, timedatectl, free, lscpu, lsmem, ps, top, kill, killall, watch, dmesg, journalctl, logger, systemctl, crontab, df, du, neofetch）
- [ネットワーク・転送](#ネットワーク転送)（ping, curl, wget, nslookup, dig, host, upload, download）
- [その他](#その他)（javascript3）
- [ユーザー/グループ管理（root）](#ユーザーグループ管理root)（useradd, userdel, usermod, groupadd, groupdel, groupmod, chpasswd, sudo）
- [ディスク・パーティション（root）](#ディスクパーティションroot)（fdisk, parted, mkfs, mkfs.ext4, mkfs.vfat, mkfs.idbfs, fsck, lsblk, blkid, mount, umount, sync）
- [サービス・電源・カーネル（root）](#サービス電源カーネルroot)（init, service, reboot, poweroff, shutdown, sysctl, lsmod, modprobe）
- [ネットワーク設定](#ネットワーク設定)（ip, ifconfig, ss, netstat）
- [パッケージ管理](#パッケージ管理)（pkg）
- [シェル組み込みコマンド](#シェル組み込みコマンド)
- [man ページのないコマンド](#man-ページのないコマンド)
- [U-OS との差分](#u-os-との差分)
- [終了コードの規約](#終了コードの規約)

---

## ファイル操作

### `ls`(1)

List directory contents

```
ls [-la hRdiStr1] [FILE...]
```

List information about the FILEs (the current directory by default). Entries are sorted alphabetically unless `-S` or `-t` is specified.

| オプション | 説明 |
|---|---|
| `-l` | Use a long listing format showing mode, link count, owner, group, size, mtime, and name. |
| `-a` | Do not ignore entries starting with a dot (.). |
| `-h` | With `-l`, print sizes in human readable format (e.g., 1K, 234M). |
| `-R` | List subdirectories recursively. |
| `-d` | List directories themselves, not their contents. |
| `-i` | Print the inode number of each file. |
| `-S` | Sort by file size, largest first. |
| `-t` | Sort by modification time, newest first. |
| `-r` | Reverse order while sorting. |
| `-1` | List one file per line. |

**終了ステータス**: 0 if OK, non-zero if a file cannot be accessed or an error occurs.

```sh
ls -la /etc
ls -lhS /usr/bin
```

### `pwd`(1)

Print name of current working directory (also shell builtin)

```
pwd [-LP]
```

Print the absolute pathname of the current working directory.

| オプション | 説明 |
|---|---|
| `-L` | Print the logical path from PWD if valid. |
| `-P` | Print the physical path with symlinks resolved. |

**BUILTIN COMMANDS**: pwd is commonly executed as a shell builtin reflecting the shell's cwd. See sh (1) for directory navigation and builtin semantics.

**終了ステータス**: 0 on success, non-zero on error.

```sh
pwd
```

### `cat`(1)

Concatenate files and print on standard output

```
cat [-nbEA] [FILE...]
```

Concatenate FILE(s) to standard output. With no FILE, or when FILE is -, read from standard input.

| オプション | 説明 |
|---|---|
| `-n` | Number all output lines. |
| `-b` | Number nonempty output lines (overrides `-n`). |
| `-E` | Display $ at end of each line. |
| `-A` | Show non-printing characters, tabs, and line endings. |

**終了ステータス**: 0 on success, non-zero if any file cannot be opened or read.

```sh
cat /etc/hostname
cat -n script.sh
```

### `cp`(1)

Copy files and directories

```
cp [-rfipv] SOURCE... DEST
```

Copy SOURCE to DEST, or multiple SOURCE(s) into directory DEST.

| オプション | 説明 |
|---|---|
| `-r, -R` | Copy directories recursively. |
| `-f` | Overwrite destination files if needed. |
| `-i` | Prompt before overwriting an existing file. |
| `-p` | Preserve mode, ownership, and timestamps when permitted. |
| `-v` | Explain what is being done. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
cp a.txt b.txt
cp -r src/ backup/
```

### `mv`(1)

Move (rename) files

```
mv [-fiv] SOURCE... DEST
```

Rename SOURCE to DEST, or move SOURCE(s) into directory DEST.

| オプション | 説明 |
|---|---|
| `-f` | Do not prompt before overwriting. |
| `-i` | Prompt before overwriting an existing destination file. |
| `-v` | Explain what is being done. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
mv old.txt new.txt
mv report.txt /tmp/
```

### `rm`(1)

Remove files or directories

```
rm [-rfiv] FILE...
```

Unlink files (and directories recursively when `-r` is given) from the virtual filesystem.

| オプション | 説明 |
|---|---|
| `-r, -R` | Remove directories and their contents recursively. |
| `-f` | Ignore nonexistent files and suppress error prompts. |
| `-i` | Prompt before every removal. |
| `-v` | Explain what is being done. |

**終了ステータス**: 0 on success, non-zero if removal fails (unless ignored with `-f`).

```sh
rm old.txt
rm -rf build/
```

### `mkdir`(1)

Make directories

```
mkdir [-pv] [-m MODE] DIRECTORY...
```

Create the DIRECTORY(ies) in the VFS if they do not already exist.

| オプション | 説明 |
|---|---|
| `-p` | Create parent directories as needed; no error if already existing. |
| `-m MODE` | Set file mode bits (octal) for created directories. |
| `-v` | Print a message for each created directory. |

**終了ステータス**: 0 on success, non-zero on permission or path errors.

```sh
mkdir -p work/src
mkdir -m 0700 private
```

### `rmdir`(1)

Remove empty directories

```
rmdir [-pv] DIRECTORY...
```

Remove the specified DIRECTORY(ies) if they are empty.

| オプション | 説明 |
|---|---|
| `-p` | Remove DIRECTORY and its ancestor directories if they also become empty. |
| `-v` | Output a diagnostic for every directory processed. |

**終了ステータス**: 0 on success, non-zero if a directory is non-empty, missing, or denied.

```sh
rmdir empty_dir
rmdir -p a/b/c
```

### `touch`(1)

Change file timestamps or create empty files

```
touch [-c] FILE...
```

Update access and modification times of each FILE to the current time. A FILE argument that does not exist is created empty unless `-c` is given.

| オプション | 説明 |
|---|---|
| `-c` | Do not create any files that do not already exist. |

**終了ステータス**: 0 on success, non-zero on permission or path errors.

```sh
touch notes.txt
touch -c existing.txt
```

### `ln`(1)

Make links between files

```
ln [-sfv] TARGET LINK_NAME
```

Create a hard link (by default) or a symbolic link (with `-s`) pointing to TARGET.

| オプション | 説明 |
|---|---|
| `-s` | Create symbolic links instead of hard links. |
| `-f` | Remove existing destination files before linking. |
| `-v` | Print name of each linked file. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
ln -s /usr/bin/awk /bin/awk
```

### `readlink`(1)

Print resolved symbolic links or canonical file names

```
readlink [-f] FILE...
```

Print the target stored in a symbolic link, or canonicalize a path when `-f` is specified.

| オプション | 説明 |
|---|---|
| `-f` | Canonicalize by following every symlink recursively. |

**終了ステータス**: 0 on success, non-zero if FILE is not a symlink (without `-f`) or cannot be resolved.

```sh
readlink /bin/awk
readlink -f /bin/sh
```

### `realpath`(1)

Print the resolved absolute path

```
realpath FILE...
```

Resolve symbolic links, "." and ".." components to print the canonical absolute pathname via OS.vfs.realpath.

| オプション | 説明 |
|---|---|
|  | Accepts one or more FILE operands. |

**終了ステータス**: 0 on success, non-zero if resolution fails.

```sh
realpath ../etc/passwd
```

### `basename`(1)

Strip directory and suffix from filenames

```
basename NAME [SUFFIX]
```

Print NAME with any leading directory components removed. If specified, also remove a trailing SUFFIX.

| オプション | 説明 |
|---|---|
|  | Accepts NAME and optional SUFFIX operands. |

**終了ステータス**: 0 on success, non-zero on missing operands.

```sh
basename /usr/bin/awk
basename report.txt .txt
```

### `dirname`(1)

Strip last component from file name

```
dirname NAME...
```

Output each NAME with its last non-slash component and trailing slashes removed; print "." if NAME contains no slashes.

| オプション | 説明 |
|---|---|
|  | Accepts one or more NAME operands. |

**終了ステータス**: 0 on success, non-zero on missing operands.

```sh
dirname /usr/bin/awk
```

### `stat`(1)

Display file or filesystem inode status

```
stat [-Lt] [-c FORMAT] FILE...
```

Inspect inode metadata (type, mode, uid, gid, nlink, size, atime, mtime, ctime, inode number) for each FILE via OS.vfs.lstat or OS.vfs.stat.

| オプション | 説明 |
|---|---|
| `-L` | Follow symbolic links instead of reporting the link inode itself. |
| `-t` | Print the information in terse form. |
| `-c FORMAT` | Use a custom format string instead of the default multi-line layout. |

**終了ステータス**: 0 on success, non-zero if a file cannot be accessed.

```sh
stat /etc/passwd
stat -L /bin/awk
```

### `file`(1)

Determine file type

```
file [-b] FILE...
```

Inspect each FILE's VFS inode type (directory, symlink, device, regular file) and header/shebang contents to classify its format.

| オプション | 説明 |
|---|---|
| `-b` | Brief mode; do not prepend filenames to output lines. |

**終了ステータス**: 0 on success, non-zero if a file cannot be inspected.

```sh
file /bin/sh /etc /etc/passwd
```

### `chmod`(1)

Change file mode bits

```
chmod [-Rvc] MODE FILE...
chmod [-Rvc] --reference=RFILE FILE...
```

Change the permission mode bits of each given FILE according to MODE, which may be an octal value (e.g., 0755, 644) or a symbolic representation (e.g., u+x, go-w, a=r).

| オプション | 説明 |
|---|---|
| `-R` | Change files and directories recursively. |
| `-v` | Output a diagnostic for every file processed. |
| `-c` | Like `-v`, but report only when a change is actually made. |
| `--reference=RFILE` | Use RFILE's mode bits instead of a MODE value. |

**終了ステータス**: 0 if all modes were updated, non-zero on permission or path errors.

```sh
chmod 755 script.sh
chmod -R u+rwX,go-w dir/
chmod --reference=ref.txt target.txt
```

### `chown`(1)

Change file owner and group

```
chown [-Rvc] [OWNER][:[GROUP]] FILE...
```

Change the user and/or group ownership of each given FILE. Users and groups may be specified by name or numeric UID/GID. Changing ownership requires appropriate privileges (root).

| オプション | 説明 |
|---|---|
| `-R` | Operate on files and directories recursively. |
| `-v` | Output a diagnostic for every file processed. |
| `-c` | Report only when a change is made. |

**終了ステータス**: 0 on success, non-zero if user/group lookup fails or permission is denied.

```sh
chown alice file.txt
chown -R alice:staff /home/alice/work
```

### `chgrp`(1)

Change group ownership

```
chgrp [-Rvc] GROUP FILE...
```

Change the group ownership of each given FILE to GROUP (name or numeric GID).

| オプション | 説明 |
|---|---|
| `-R` | Operate on files and directories recursively. |
| `-v` | Output a diagnostic for every file processed. |
| `-c` | Report only when a change is made. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
chgrp users shared.txt
chgrp -R wheel /opt/tools
```

### `umask`(1)

Display or set the file mode creation mask (shell builtin)

```
umask [-S] [MODE]
```

Set the current shell process file-creation mask to MODE (octal or symbolic). If MODE is omitted, print the current mask value.

| オプション | 説明 |
|---|---|
| `-S` | Print the mask in symbolic form instead of octal digits. |

**BUILTIN COMMANDS**: umask is executed as a shell builtin command inside the active shell. See sh (1) for shell invocation and builtin precedence rules.

**終了ステータス**: 0 if successful, non-zero if MODE is invalid.

```sh
umask
umask -S
umask 027
```

### `find`(1)

Search for files in a directory hierarchy

```
find [PATH...] [EXPRESSION]
```

Traverse the directory tree rooted at each PATH (default: .) and evaluate EXPRESSION against each VFS entry.

| オプション | 説明 |
|---|---|
| `-name PATTERN` | Match base file name against shell glob PATTERN. |
| `-iname PATTERN` | Like `-name`, but case-insensitive. |
| `-type C` | Match file type (f: regular file, d: directory, l: symlink). |
| `-maxdepth LVL` | Descend at most LVL levels of directories. |
| `-mindepth LVL` | Do not apply tests at levels less than LVL. |
| `-exec COMMAND {} \;` | Execute COMMAND for each matched path, substituting {} with the pathname. |

**終了ステータス**: 0 on success, non-zero on traversal error or invalid expression.

```sh
find /etc -type f -name "*.conf"
find . -maxdepth 2 -type d
```

### `which`(1)

Locate a command in PATH

```
which [-a] COMMAND...
```

Search directories listed in the PATH environment variable via OS.sh.which and print the pathname of each executable found.

| オプション | 説明 |
|---|---|
| `-a` | Print all matching executable paths in PATH instead of only the first. |

**終了ステータス**: 0 if all specified commands were found, non-zero otherwise.

```sh
which awk sh
which -a sh
```

### `whereis`(1)

Locate the binary and manual page files for a command

```
whereis NAME...
```

Search standard binary directories (/bin, /usr/bin, /sbin, /usr/sbin) and manual directories (/usr/share/man) for files matching NAME.

| オプション | 説明 |
|---|---|
|  | Accepts one or more command NAME operands. |

**終了ステータス**: 0 on success, non-zero on missing operands.

```sh
whereis ls
whereis awk
```

### `xxd`(1)

Make a hex dump or reverse it

```
xxd [-pr] [-l LEN] [FILE]
```

Display a hexadecimal and ASCII dump of FILE or standard input. With `-r`, convert a hex dump back into binary bytes.

| オプション | 説明 |
|---|---|
| `-p` | Output in plain continuous hexdump style without offsets or ASCII column. |
| `-r` | Reverse operation: convert hexdump back to raw binary. |
| `-l LEN` | Stop after outputting LEN octets. |

**終了ステータス**: 0 on success, non-zero if the input cannot be opened or parsed.

```sh
xxd -l 64 /etc/hostname
echo '4142' | xxd -r -p
```

### `base64`(1)

Encode or decode Base64 data

```
base64 [-d] [FILE]
```

Base64 encode or decode FILE (or standard input when FILE is omitted or -) and write the result to standard output.

| オプション | 説明 |
|---|---|
| `-d` | Decode Base64 input instead of encoding. |

**終了ステータス**: 0 on success, non-zero on invalid Base64 data or file error.

```sh
printf 'hello' | base64
echo 'aGVsbG8=' | base64 -d
```

### `sha256sum`(1)

Compute and check SHA-256 message digests

```
sha256sum [-c] [FILE...]
```

Compute SHA-256 digests using Web Crypto for each FILE (or standard input when no FILE is given or FILE is -).

| オプション | 説明 |
|---|---|
| `-c` | Read SHA-256 checksums from the FILE(s) and verify them. |

**終了ステータス**: 0 if all digests succeeded or matched, non-zero if a file failed or verification mismatched.

```sh
sha256sum /etc/passwd
sha256sum -c checksums.txt
```


---

## テキスト処理

### `echo`(1)

Display a line of text (also available as shell builtin)

```
echo [-neE] [STRING...]
```

Write arguments separated by single spaces to standard output followed by a newline unless suppressed with `-n`.

| オプション | 説明 |
|---|---|
| `-n` | Do not output the trailing newline. |
| `-e` | Enable interpretation of backslash escapes (e.g., \n, \t, \\). |
| `-E` | Disable interpretation of backslash escapes. |

**BUILTIN COMMANDS**: echo may be invoked as a shell builtin or as an external command. See sh (1) for shell quoting, expansion, and builtin precedence.

**終了ステータス**: 0 on success.

```sh
echo hello world
echo -e "a\tb\nc"
```

### `printf`(1)

Format and print data

```
printf FORMAT [ARGUMENT...]
```

Print ARGUMENT(s) according to FORMAT, interpreting escape sequences and C-style format directives such as %s, %d, %f, %x, and %%.

| オプション | 説明 |
|---|---|
|  | Accepts a FORMAT string followed by optional ARGUMENT operands. |

**BUILTIN COMMANDS**: printf is provided both as a shell builtin and as an external utility. See sh (1) for quoting and shell expansion rules.

**終了ステータス**: 0 on success, non-zero if FORMAT is missing or invalid.

```sh
printf '%s: %03d\n' item 7
```

### `head`(1)

Output the first part of files

```
head [-n NUM | -c NUM] [FILE...]
```

Print the first 10 lines of each FILE (or standard input if omitted) to standard output.

| オプション | 説明 |
|---|---|
| `-n NUM` | Print the first NUM lines instead of the default 10. |
| `-c NUM` | Print the first NUM bytes of each file. |

**終了ステータス**: 0 on success, non-zero if a file cannot be opened or option is invalid.

```sh
head -n 5 /etc/passwd
head -c 32 /etc/hostname
```

### `tail`(1)

Output the last part of files

```
tail [-f] [-n NUM | -c NUM] [FILE...]
```

Print the last 10 lines of each FILE (or standard input if omitted) to standard output.

| オプション | 説明 |
|---|---|
| `-n NUM` | Output the last NUM lines instead of the default 10 (use +NUM to start at line NUM). |
| `-c NUM` | Output the last NUM bytes of each file. |
| `-f` | Output appended data as the file grows. |

**終了ステータス**: 0 on success, non-zero if a file cannot be opened or option is invalid.

```sh
tail -n 20 /var/log/syslog
tail -f /var/log/auth.log
```

### `wc`(1)

Print newline, word, and byte counts for each file

```
wc [-lwcm] [FILE...]
```

Print newline, word, and byte counts for each FILE (or standard input when omitted or -), plus a total line when more than one FILE is given.

| オプション | 説明 |
|---|---|
| `-l` | Print the newline counts. |
| `-w` | Print the word counts. |
| `-c` | Print the byte counts. |
| `-m` | Print the character counts. |

**終了ステータス**: 0 on success, non-zero if a file cannot be opened or read.

```sh
wc -l /etc/passwd
ls | wc -l
```

### `sort`(1)

Sort lines of text files

```
sort [-rnuf] [-t SEP] [-k KEYDEF] [FILE...]
```

Write sorted concatenation of all FILE(s), or standard input if none are given, to standard output.

| オプション | 説明 |
|---|---|
| `-r` | Reverse the result of comparisons. |
| `-n` | Compare according to numeric value. |
| `-u` | Output only unique lines. |
| `-f` | Fold lower case to upper case characters for comparison. |
| `-t SEP` | Use SEP as the field separator. |
| `-k KEYDEF` | Sort via a specified 1-based field key. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
sort -u names.txt
sort -t: -k3,3n /etc/passwd
```

### `uniq`(1)

Report or omit repeated lines

```
uniq [-cdui] [INPUT [OUTPUT]]
```

Filter adjacent matching lines from INPUT (or standard input), writing to OUTPUT (or standard output). Input is typically sorted first with sort(1).

| オプション | 説明 |
|---|---|
| `-c` | Prefix lines by the number of occurrences. |
| `-d` | Only print duplicate lines, one for each group. |
| `-u` | Only print unique lines. |
| `-i` | Ignore differences in case when comparing. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
sort items.txt | uniq -c
```

### `tr`(1)

Translate or delete characters

```
tr [-cds] SET1 [SET2]
```

Translate, squeeze, and/or delete characters from standard input, writing to standard output.

| オプション | 説明 |
|---|---|
| `-d` | Delete characters in SET1; do not translate. |
| `-s` | Replace each sequence of a repeated character listed in the last specified SET with a single occurrence. |
| `-c` | Use the complement of SET1. |

**終了ステータス**: 0 on success, non-zero on invalid arguments.

```sh
echo "hello" | tr 'a-z' 'A-Z'
echo "a   b" | tr -s ' '
```

### `cut`(1)

Remove sections from each line of files

```
cut [-d DELIM] (-f LIST | -c LIST | -b LIST) [FILE...]
```

Print selected parts of lines from each FILE (or standard input) to standard output.

| オプション | 説明 |
|---|---|
| `-d DELIM` | Use DELIM instead of TAB for the field delimiter (with `-f`). |
| `-f LIST` | Select only these 1-based fields. |
| `-c LIST` | Select only these character positions. |
| `-b LIST` | Select only these byte positions. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
cut -d: -f1,7 /etc/passwd
```

### `tee`(1)

Read from standard input and write to standard output and files

```
tee [-ai] [FILE...]
```

Copy standard input to each FILE and also to standard output.

| オプション | 説明 |
|---|---|
| `-a` | Append to the given FILEs; do not overwrite. |
| `-i` | Ignore interrupt signals. |

**終了ステータス**: 0 on success, non-zero if any output file cannot be written.

```sh
ls -la | tee listing.txt
echo "entry" | tee -a log.txt
```

### `xargs`(1)

Build and execute command lines from standard input

```
xargs [-0r] [-n MAX] [-I REPL] [COMMAND [INITIAL-ARGS...]]
```

Read items delimited by whitespace (or NUL with `-0`) from standard input and execute COMMAND (default: echo) with those items as arguments.

| オプション | 説明 |
|---|---|
| `-n MAX` | Use at most MAX arguments per command line. |
| `-0` | Input items are terminated by a null character instead of whitespace. |
| `-I REPL` | Replace occurrences of REPL in initial arguments with input items. |
| `-r` | Do not run COMMAND if standard input contains no items. |

**終了ステータス**: 0 on success, non-zero if any invoked command fails or cannot be executed.

```sh
find . -name "*.txt" | xargs wc -l
```

### `grep`(1)

Print lines that match patterns

```
grep [-ivncrlHoqEF] [-e PATTERN] [PATTERN] [FILE...]
```

Search each FILE (or standard input if no FILE is specified) for lines matching PATTERN and print matching lines.

| オプション | 説明 |
|---|---|
| `-i` | Ignore case distinctions in patterns and input data. |
| `-v` | Invert the sense of matching to select non-matching lines. |
| `-n` | Prefix each line of output with its 1-based line number. |
| `-c` | Print only a count of selected lines per input file. |
| `-r` | Read all files under each directory recursively. |
| `-l` | Print only names of files containing matches. |
| `-H` | Print the file name for each match. |
| `-o` | Print only the matched (non-empty) parts of matching lines. |
| `-q` | Quiet mode; exit immediately with 0 if any match is found. |
| `-E` | Interpret PATTERN as an extended regular expression. |
| `-F` | Interpret PATTERN as a fixed literal string. |
| `-e PATTERN` | Specify PATTERN explicitly (useful for patterns starting with -). |

**終了ステータス**: 0 if a line is selected, 1 if no lines were selected, 2 on error.

```sh
grep -rn "root" /etc/passwd
ls | grep -i txt
```

### `sed`(1)

Stream editor for filtering and transforming text

```
sed [-niE] [-e SCRIPT] [SCRIPT] [FILE...]
```

Perform line-oriented text transformations (such as s/pat/repl/g, d, p) on input from FILE(s) or standard input.

| オプション | 説明 |
|---|---|
| `-n` | Suppress automatic printing of pattern space. |
| `-i` | Edit files in place. |
| `-E` | Use extended regular expressions in the script. |
| `-e SCRIPT` | Add SCRIPT to the commands to be executed. |

**終了ステータス**: 0 on success, non-zero on syntax or file error.

```sh
echo "foo bar" | sed 's/foo/baz/g'
sed -n '1,5p' /etc/passwd
```

### `awk`(1)

Pattern scanning and processing language

```
awk [-F FSEP] [-v VAR=VAL]... [-f PROGFILE]... [--] [PROGRAM] [FILE | VAR=VAL]...
```

Scan each input FILE (or standard input when no FILE is given or FILE is -) record by record, matching patterns and executing actions. Supports BEGIN/END blocks, range patterns, user-defined functions, associative arrays, control statements (if, while, do, for, for-in, break, continue, next, nextfile, exit, return, delete), getline, redirections (>, >>, |), and built-in functions (length, toupper, tolower, substr, index, split, sub, gsub, match, sprintf, math functions, system, close). END-only programs read input to EOF so NR/FNR reflect all records; BEGIN-only programs do not read input.

| オプション | 説明 |
|---|---|
| `-F FSEP` | Set the input field separator FS (default " " splits on runs of blanks; a single character such as ":" or "\t" splits literally; "" splits into characters; longer strings act as regular expressions). |
| `-v VAR=VAL` | Assign VAL to variable VAR before executing the program. |
| `-f PROGFILE` | Read program source from PROGFILE (may be repeated; use - for stdin). |
| `--` | Signal the end of options. |

**終了ステータス**: 0 on success (or exit code passed to exit), 2 on option, syntax, runtime, file, or internal loop limit errors, 130 if interrupted.

```sh
echo "a b c" | awk '{print $2}'
printf 'a:b\n' | awk -F: '{print $2}'
awk 'BEGIN{printf "%05.1f\n", 3.14159}'
echo "foo bar" | awk '{gsub(/o/,"0"); print}'
```

### `diff`(1)

Compare files line by line

```
diff [-uqibw] FILE1 FILE2
```

Compare FILE1 and FILE2 line by line and display the differences.

| オプション | 説明 |
|---|---|
| `-u` | Output unified diff format. |
| `-q` | Report only whether files differ. |
| `-i` | Ignore case differences in file contents. |
| `-b, -w` | Ignore changes in whitespace amount or all whitespace. |

**終了ステータス**: 0 if inputs are the same, 1 if different, 2 if trouble.

```sh
diff -u old.txt new.txt
```

### `less`(1)

Interactive terminal pager for viewing text

```
less [FILE...]
```

Display text from FILE(s) or standard input one screen at a time on a TTY. Navigate using Space/b, arrow keys, or j/k, and press q to quit. When output is not a TTY, writes content directly to standard output.

| オプション | 説明 |
|---|---|
|  | Accepts optional FILE operands; no extra flags are required. |

**終了ステータス**: 0 on normal exit, non-zero if a file cannot be read.

```sh
less /etc/passwd
dmesg | less
```

### `more`(1)

File perusal filter for screen-by-screen viewing

```
more [FILE...]
```

View FILE(s) or standard input one screenful at a time. Press Space for the next page, Enter for the next line, or q to quit.

| オプション | 説明 |
|---|---|
|  | Accepts optional FILE operands; no extra flags are required. |

**終了ステータス**: 0 on success, non-zero if a file cannot be read.

```sh
more /etc/os-release
```

### `seq`(1)

Print a sequence of numbers

```
seq [-w] [-s SEP] [FIRST [INCREMENT]] LAST
```

Print numbers from FIRST (default: 1) to LAST, in steps of INCREMENT (default: 1).

| オプション | 説明 |
|---|---|
| `-s SEP` | Use SEP to separate numbers (default: newline). |
| `-w` | Equalize width by padding with leading zeros. |

**終了ステータス**: 0 on success, non-zero on invalid numeric arguments.

```sh
seq 1 5
seq -s ", " 2 2 10
```

### `expr`(1)

Evaluate expressions

```
expr EXPRESSION
```

Evaluate integer arithmetic (+, -, *, /, %), comparison (=, !=, lt, le, gt, ge), and basic string expressions, printing the result to standard output.

| オプション | 説明 |
|---|---|
|  | Accepts expression tokens as separate arguments. |

**終了ステータス**: 0 if the result is neither null nor 0, 1 if null or 0, 2 on syntax/runtime error.

```sh
expr 2 + 3
expr length hello
```

### `test`(1)

Test, [ - evaluate conditional expressions

```
test EXPRESSION
[ EXPRESSION ]
```

Evaluate file, string, and numeric comparisons and exit with 0 (true) or 1 (false).

| オプション | 説明 |
|---|---|
| `-e / -f / -d / -L` | True if path exists, is a regular file, is a directory, or is a symlink. |
| `-r / -w / -x / -s` | True if file is readable, writable, executable, or has size greater than zero. |
| `-z / -n STR` | True if string length is zero or non-zero. |
| `S1 = S2 \| S1 != S2` | True if strings are equal or unequal. |
| `-eq / -ne / -lt / -le / -gt / -ge` | Integer equality and ordering comparisons. |
| `! / -a / -o` | Logical negation, AND, and OR operators. |

**BUILTIN COMMANDS**: test and [ are available both as shell builtins and as external commands. See sh (1) for use in if/while/until statements.

**終了ステータス**: 0 if expression is true, 1 if false, 2 on syntax error.

```sh
test -f /etc/passwd && echo exists
[ 3 -lt 5 ] && echo yes
```

### `nano`(1)

Interactive terminal text editor

```
nano [FILE]
```

Open FILE in a full-screen terminal editor using the TTY alternate screen. If FILE is omitted, an empty unnamed buffer is opened. Common control keys are displayed in the bottom status bar.

| オプション | 説明 |
|---|---|
|  | No extra command-line flags are required beyond an optional FILE path. |

**終了ステータス**: 0 on normal exit, non-zero if the file cannot be read or written or TTY is unavailable.

```sh
nano notes.txt
nano /etc/hostname
```


---

## 圧縮・アーカイブ

### `tar`(1)

Create, list, and extract tape archive files

```
tar [-cxtvz] [-f ARCHIVE] [-C DIR] [FILE...]
```

Archive files and directories into a single tar file, inspect contents, or extract entries back into the virtual filesystem. Combine with `-z` for gzip-compressed archives (.tar.gz / .tgz).

| オプション | 説明 |
|---|---|
| `-c` | Create a new archive. |
| `-x` | Extract files from an archive. |
| `-t` | List the contents of an archive. |
| `-v` | Verbosely list files processed. |
| `-z` | Filter the archive through gzip compression/decompression. |
| `-f ARCHIVE` | Specify the archive file path (use - for stdin/stdout where supported). |
| `-C DIR` | Change to directory DIR before performing the operation. |

**終了ステータス**: 0 on success, non-zero on invalid options, I/O error, or malformed archive.

```sh
tar -czvf backup.tar.gz mydir/
tar -tzf backup.tar.gz
tar -xzvf backup.tar.gz -C /tmp
```

### `gzip`(1)

Compress or expand files using gzip format

```
gzip [-dckf] [FILE...]
```

Compress each FILE into FILE.gz (or decompress with `-d`). With no FILE operands, or when FILE is -, read standard input and write to standard output.

| オプション | 説明 |
|---|---|
| `-d` | Decompress input instead of compressing. |
| `-c` | Write output to standard output and keep original files unchanged. |
| `-k` | Keep (do not delete) input files during compression or decompression. |
| `-f` | Force overwrite of output files. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
gzip report.txt
gzip -dk report.txt.gz
```

### `gunzip`(1)

Decompress gzip-compressed files

```
gunzip [-ckf] [FILE...]
```

Decompress each FILE.gz back to its uncompressed form. Reads standard input and writes standard output if no FILE is specified.

| オプション | 説明 |
|---|---|
| `-c` | Write decompressed output to standard output and keep input files unchanged. |
| `-k` | Keep input archive files after decompression. |
| `-f` | Force overwrite of existing output files. |

**終了ステータス**: 0 on success, non-zero if decompression fails or a file cannot be accessed.

```sh
gunzip report.txt.gz
gunzip -c data.gz
```

### `zcat`(1)

Decompress gzip files to standard output

```
zcat [FILE...]
```

Decompress each specified gzip FILE (or standard input if no FILE is given) and write the resulting bytes to standard output without modifying input files.

| オプション | 説明 |
|---|---|
|  | Accepts optional FILE operands; behaves like gzip -dc. |

**終了ステータス**: 0 on success, non-zero on read or decompression failure.

```sh
zcat access.log.gz | head
```

### `zip`(1)

Package and compress files into a ZIP archive

```
zip [-r] ARCHIVE.zip FILE...
```

Create or update a ZIP archive containing the specified files and directories from the virtual filesystem.

| オプション | 説明 |
|---|---|
| `-r` | Travel the directory structure recursively to include subdirectories and their contents. |

**終了ステータス**: 0 on success, non-zero if an input path cannot be read or archive creation fails.

```sh
zip archive.zip file1.txt file2.txt
zip -r backup.zip mydir/
```

### `unzip`(1)

List and extract compressed files in a ZIP archive

```
unzip [-lo] [-d EXDIR] ARCHIVE.zip
```

Extract entries from ARCHIVE.zip into the current working directory (or EXDIR when specified), or list archive contents without extracting.

| オプション | 説明 |
|---|---|
| `-l` | List archive files instead of extracting them. |
| `-o` | Overwrite existing files without prompting. |
| `-d EXDIR` | Extract files into EXDIR rather than the current directory. |

**終了ステータス**: 0 on success, non-zero if the archive is missing, invalid, or cannot be extracted.

```sh
unzip -l archive.zip
unzip -o archive.zip -d /tmp/out
```

### `zipinfo`(1)

List detailed information about a ZIP archive

```
zipinfo [-1] ARCHIVE.zip
```

Inspect a ZIP archive and display entry metadata such as name, size, compressed size, and modification details.

| オプション | 説明 |
|---|---|
| `-1` | List only file names, one per line. |

**終了ステータス**: 0 on success, non-zero if the archive cannot be opened or is corrupted.

```sh
zipinfo archive.zip
zipinfo -1 archive.zip
```


---

## シェル・環境

### `sh`(1)

Command language interpreter (POSIX shell frontend)

```
sh [-elnsxi] [-o option] -c command_string [name [arg...]]
sh [-elnsxi] [-o option] [script [arg...]]
sh --version | --help
```

Read and execute commands from a string, script file, standard input, or TTY via OS.sh.interpret and OS.sh.exec. Scripts passed to sh only require read permission. Aliases /bin/bash, /bin/dash, and /usr/bin/sh link to /bin/sh.

| オプション | 説明 |
|---|---|
| `-c` | Execute commands from the first operand string; optional operands set $0 and $1.. |
| `-e` | Exit immediately if a command returns a non-zero status. |
| `-x` | Print each command to stderr prefixed with "+ " before execution. |
| `-n` | Syntax-check commands without executing them. |
| `-s` | Read commands from standard input; remaining operands become positional parameters. |
| `-l` | Act as a login shell and source /etc/profile and $HOME/.profile if readable. |
| `-i` | Force interactive mode with PS1/PS2 prompt loop. |
| `-o option` | Enable errexit, xtrace, noexec, stdin, login, or interactive; print states if omitted. |
| `--` | End of options. |
| `--version` | Display shell and OS version details. |
| `--help` | Display usage text. |

**終了ステータス**: 0 on success; 2 on option or syntax error; 126 on permission/directory error; 127 if script is not found; 130 if aborted.

```sh
sh -c 'echo hello'
sh -ex script.sh arg1
```

### `alias`(1)

Define or display shell aliases (shell builtin)

```
alias [NAME[=VALUE]...]
```

With no arguments, print all defined aliases. With NAME, print its value. With NAME=VALUE, define or replace an alias.

| オプション | 説明 |
|---|---|
|  | No flags are required; supply NAME or NAME=VALUE operands. |

**BUILTIN COMMANDS**: alias is a shell builtin operating on the current shell's alias table. See sh (1) for alias expansion rules.

**終了ステータス**: 0 on success, non-zero if a requested NAME is not defined.

```sh
alias
alias ll='ls -la'
```

### `unalias`(1)

Remove alias definitions (shell builtin)

```
unalias -a | NAME...
```

Remove each NAME from the list of defined shell aliases.

| オプション | 説明 |
|---|---|
| `-a` | Remove all alias definitions. |

**BUILTIN COMMANDS**: unalias is a shell builtin modifying the active shell's alias table. See sh (1) for shell builtin documentation.

**終了ステータス**: 0 on success, non-zero if any specified NAME is not defined.

```sh
unalias ll
unalias -a
```

### `env`(1)

Run a program in a modified environment

```
env [-i] [-u NAME]... [NAME=VALUE]... [COMMAND [ARG...]]
```

Set environment variables and execute COMMAND. If no COMMAND is given, print the resulting environment variables.

| オプション | 説明 |
|---|---|
| `-i` | Start with an empty environment. |
| `-u NAME` | Remove variable NAME from the environment. |

**終了ステータス**: Exit status of COMMAND, or 0 when printing the environment.

```sh
env
env FOO=bar sh -c 'echo $FOO'
```

### `printenv`(1)

Print all or part of the environment

```
printenv [VARIABLE...]
```

Print the values of the specified environment VARIABLE(s). If none are specified, print name and value pairs for all environment variables.

| オプション | 説明 |
|---|---|
|  | Accepts optional VARIABLE name operands. |

**終了ステータス**: 0 if all specified variables were found, non-zero if any were unset.

```sh
printenv
printenv HOME PATH
```

### `export`(1)

Mark shell variables for export to child processes (shell builtin)

```
export [-p] [NAME[=VALUE]...]
```

Assign optional values and mark each NAME as exported so subsequent commands inherit it in ctx.env. With no arguments or `-p`, list exported variables.

| オプション | 説明 |
|---|---|
| `-p` | Display all exported variables in reusable format. |

**BUILTIN COMMANDS**: export is a shell builtin operating on the active shell environment. See sh (1) for variable expansion and environment inheritance rules.

**終了ステータス**: 0 on success, non-zero on invalid variable identifier.

```sh
export PATH=/usr/local/bin:$PATH
export -p
```

### `unset`(1)

Unset values of shell variables (shell builtin)

```
unset [NAME...]
```

Remove each variable NAME from the current shell environment.

| オプション | 説明 |
|---|---|
|  | Accepts one or more variable NAME operands. |

**BUILTIN COMMANDS**: unset is a shell builtin modifying the active shell state. See sh (1) for variable scoping and lifetime.

**終了ステータス**: 0 on success, non-zero on invalid identifier.

```sh
unset TMPVAR
```

### `source`(1)

Execute commands from a file in the current shell (shell builtin)

```
source FILENAME [ARGUMENTS]
```

Read commands from FILENAME and execute them in the current shell session.

| オプション | 説明 |
|---|---|
|  | Accepts FILENAME and optional positional arguments. |

**BUILTIN COMMANDS**: source (also invoked as ".") is a shell builtin that reads and runs a script inside the calling shell context so variable and cwd changes persist. See sh (1) for script execution details.

**終了ステータス**: Returns the status of the last command executed from FILENAME, or non-zero if unreadable.

```sh
source ~/.profile
```

### `type`(1)

Describe how a command name would be interpreted (shell builtin)

```
type [-a] NAME...
```

Indicate whether each NAME is a shell builtin, alias, function, or executable file found in PATH.

| オプション | 説明 |
|---|---|
| `-a` | Display all locations and definitions matching NAME. |

**BUILTIN COMMANDS**: type is implemented as a shell builtin because it inspects active aliases, functions, keywords, and builtins. See sh (1) for command lookup precedence.

**終了ステータス**: 0 if all NAMEs are found, non-zero otherwise.

```sh
type cd ls alias
```

### `clear`(1)

Clear the terminal screen

```
clear
```

Clear the visible terminal display buffer via the active TTY interface.

| オプション | 説明 |
|---|---|
|  | Takes no options. |

**終了ステータス**: 0 on success.

```sh
clear
```

### `history`(1)

Display or clear shell command history (shell builtin)

```
history [-c | N]
```

Display the numbered command history list, optionally limited to the last N entries, or clear it with `-c`.

| オプション | 説明 |
|---|---|
| `-c` | Clear the in-memory command history. |

**BUILTIN COMMANDS**: history is a shell builtin displaying lines recorded by the interactive shell. See sh (1) for interactive session features.

**終了ステータス**: 0 on success.

```sh
history
history 20
```

### `help`(1)

Display summary information about shell builtins and commands

```
help [COMMAND]
```

List available shell builtins and common commands, or print brief usage details for COMMAND when specified.

| オプション | 説明 |
|---|---|
|  | Accepts an optional COMMAND name operand. |

**BUILTIN COMMANDS**: help is provided as a shell builtin for quick inline reference. See sh (1) for full shell usage and syntax.

**終了ステータス**: 0 on success, non-zero if COMMAND is unknown.

```sh
help
help cd
```

### `man`(1)

Format and display system reference manuals（`apropos` / `whatis` も同じ実体）

```
man [OPTION]... [SECTION] PAGE...
apropos KEYWORD...
whatis PAGE...
```

Formats and displays roff manual pages from MANPATH (default /usr/share/man:/usr/local/share/man). Provides built-in interactive paging when writing to a TTY. `/usr/bin/apropos` と `/usr/bin/whatis` は `man` へのシンボリックリンクで、呼び出し名によって `-k` / `-f` 相当の動作になります。

| オプション | 説明 |
|---|---|
| `-k, --apropos` | Search short descriptions and manual page names for KEYWORD. |
| `-f, --whatis` | Display one-line descriptions matching exact PAGE names. |
| `-a, --all` | Display all matching manual pages across sections. |
| `-w, --where, --path` | Print the path of matching manual page files instead of contents. |
| `-S, -s LIST` | Specify colon- or comma-separated list of sections to search. |
| `-M PATH` | Override MANPATH. |
| `-P PAGER` | Specify pager command (use cat to disable paging). |
| `-c, -r` | Disable pager (`-c`) or output raw roff source without formatting (`-r`). |
| `SECTION` | Optional manual section number (e.g., 1 for user commands, 8 for system administration). |

**終了ステータス**: 0 if the manual page was found and displayed, non-zero if no entry exists.

```sh
man ls
man 8 mount
man -k copy
apropos user
whatis cp
```

> 注: `man apropos` / `man whatis` は専用ページを持たず、`man(1)` のページが表示されます（`/usr/share/man/man1/apropos.1`・`whatis.1` は `man.1` へのリンク）。

### `cd`(1)

Change the shell working directory (shell builtin)

```
cd [DIR | -]
```

Change the current working directory to DIR. With no argument, change to the directory named by HOME. With `-`, change to OLDPWD and print the resulting directory.

| オプション | 説明 |
|---|---|
| `-` | Switch back to the previous working directory (OLDPWD). |

**BUILTIN COMMANDS**: cd must run as a shell builtin to update the calling shell's cwd. See sh (1) for path resolution and environment variables (HOME, PWD, OLDPWD).

**終了ステータス**: 0 if directory changed successfully, non-zero if path is missing, not a directory, or denied.

```sh
cd /etc
cd -
cd
```

### `exit`(1)

Cause the shell to exit (shell builtin)

```
exit [N]
```

Exit the current shell with integer status N. If N is omitted, the exit status is that of the last executed command.

| オプション | 説明 |
|---|---|
|  | Accepts an optional integer status code N. |

**BUILTIN COMMANDS**: exit is a shell builtin terminating the active shell process. See sh (1) for exit status conventions.

**終了ステータス**: N (masked to 0..255 where applicable) or the last command's status.

```sh
exit
exit 0
```

### `sleep`(1)

Delay for a specified amount of time

```
sleep NUMBER
```

Pause execution for NUMBER seconds (fractional values supported). Honors AbortSignal interruption.

| オプション | 説明 |
|---|---|
|  | Accepts a numeric duration operand in seconds. |

**終了ステータス**: 0 after completing the delay, non-zero on invalid operand or interruption.

```sh
sleep 2
sleep 0.5
```

### `true`(1)

Do nothing, successfully

```
true [ARG...]
```

Ignore all arguments and exit with status code 0.

| オプション | 説明 |
|---|---|
|  | All arguments are ignored. |

**BUILTIN COMMANDS**: true exists both as a shell builtin and as an external utility. See sh (1) for conditional execution and exit status handling.

**終了ステータス**: Always 0.

```sh
while true; do sleep 1; done
```

### `false`(1)

Do nothing, unsuccessfully

```
false [ARG...]
```

Ignore all arguments and exit with status code 1.

| オプション | 説明 |
|---|---|
|  | All arguments are ignored. |

**BUILTIN COMMANDS**: false exists both as a shell builtin and as an external utility. See sh (1) for conditional execution and exit status handling.

**終了ステータス**: Always 1.

```sh
false || echo "failed"
```


---

## ユーザー・認証

### `su`(1)

Run a shell or command with substitute user identity

```
su [-l | -] [-c COMMAND] [USER]
```

Switch to USER (default: root) after authenticating via OS.users.authenticate, unless invoked by root. Starts the user's shell or executes COMMAND.

| オプション | 説明 |
|---|---|
| `-l, -` | Provide a login-like environment (HOME, USER, SHELL, PATH). |
| `-c COMMAND` | Pass COMMAND to the target user's shell instead of starting an interactive session. |

**終了ステータス**: Exit status of the executed shell/command, or non-zero on authentication failure.

```sh
su - alice
su -c 'id' alice
```

### `login`(1)

Begin session on the system

```
login [USER]
```

Authenticate a user against /etc/passwd and /etc/shadow via OS.users.authenticate, record login activity in auth logs/wtmp, set session environment variables, and launch the user's login shell.

| オプション | 説明 |
|---|---|
|  | Accepts an optional USER name; otherwise prompts for username and password. |

**終了ステータス**: Exit status of the session shell, or non-zero if authentication fails.

```sh
login alice
```

### `logout`(1)

Exit a login shell (shell builtin)

```
logout [N]
```

Terminate the current login shell session, optionally returning exit code N.

| オプション | 説明 |
|---|---|
|  | Accepts an optional numeric exit status N. |

**BUILTIN COMMANDS**: logout is handled as a shell builtin command within a login session. See sh (1) for shell session behavior and builtin rules.

**終了ステータス**: N if given, otherwise the exit status of the last executed command.

```sh
logout
logout 0
```

### `whoami`(1)

Print effective user name

```
whoami
```

Print the user name associated with the current effective user ID (euid) resolved from /etc/passwd.

| オプション | 説明 |
|---|---|
|  | Takes no options. |

**終了ステータス**: 0 on success, non-zero if the UID cannot be resolved.

```sh
whoami
```

### `who`(1)

Show who is logged on

```
who [-H] [-q]
```

Display active user login sessions recorded by the system.

| オプション | 説明 |
|---|---|
| `-H` | Print column headings. |
| `-q` | Print only login names and the total count of logged-in users. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
who -H
```

### `w`(1)

Show who is logged on and active processes

```
w [-h] [USER]
```

Display system uptime, number of logged-in users, and each active session's terminal and current process from kernel process records.

| オプション | 説明 |
|---|---|
| `-h` | Do not print the header line. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
w
w -h
```

### `id`(1)

Print real and effective user and group IDs

```
id [-u | -g | -G] [-n] [USER]
```

Print user and group information for the specified USER, or the current process credential if omitted.

| オプション | 説明 |
|---|---|
| `-u` | Print only the effective user ID. |
| `-g` | Print only the effective group ID. |
| `-G` | Print all group IDs. |
| `-n` | Print names instead of numeric IDs (for `-u`, `-g`, `-G`). |

**終了ステータス**: 0 on success, non-zero if USER does not exist.

```sh
id
id -un
```

### `groups`(1)

Print the groups a user belongs to

```
groups [USER...]
```

Print group names for each specified USER, or for the current credential if no USER is given, using /etc/passwd and /etc/group.

| オプション | 説明 |
|---|---|
|  | Accepts optional USER operands; no flags are required. |

**終了ステータス**: 0 on success, non-zero if a specified user is not found.

```sh
groups
groups alice
```

### `last`(1)

Show listing of last logged in users

```
last [-n N] [USER]
```

Display recent login and logout records recorded in the system wtmp log.

| オプション | 説明 |
|---|---|
| `-n N` | Limit output to at most N lines. |

**終了ステータス**: 0 on success, non-zero if the wtmp record cannot be read.

```sh
last
last -n 10 alice
```

### `passwd`(1)

Change user password

```
passwd [-l | -u | -d | -S] [USER]
```

Update a user password hash in /etc/shadow using Web Crypto SHA-256 with iterated salt. Non-root users may change only their own password.

| オプション | 説明 |
|---|---|
| `-l` | Lock the password of the named account (root only). |
| `-u` | Unlock the password of the named account (root only). |
| `-d` | Delete (clear) the account password (root only). |
| `-S` | Display password status for the account. |

**終了ステータス**: 0 on success, non-zero on authentication failure or permission error.

```sh
passwd
passwd alice
```

### `gpasswd`(1)

Administer /etc/group and /etc/gshadow membership

```
gpasswd [-a USER | -d USER] GROUP
```

Add or remove users from a group in /etc/group and update /etc/gshadow. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-a USER` | Add USER to the named GROUP. |
| `-d USER` | Remove USER from the named GROUP. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
gpasswd -a alice wheel
gpasswd -d alice wheel
```


---

## システム情報・プロセス

### `uname`(1)

Print system information

```
uname [-asnrvmo]
```

Print selected kernel and operating system details. With no options, behaves like `-s`.

| オプション | 説明 |
|---|---|
| `-a` | Print all information fields in standard order. |
| `-s` | Print the kernel name. |
| `-n` | Print the network node hostname. |
| `-r` | Print the kernel release. |
| `-v` | Print the kernel version. |
| `-m` | Print the machine hardware name. |
| `-o` | Print the operating system name. |

**終了ステータス**: 0 on success, non-zero on invalid option.

```sh
uname -a
uname -r
```

### `uptime`(1)

Tell how long the system has been running

```
uptime [-ps]
```

Print current time, elapsed boot duration from /proc/uptime, active user count, and load average summary.

| オプション | 説明 |
|---|---|
| `-p` | Show uptime in a concise human-readable format. |
| `-s` | Show the timestamp when the system booted. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
uptime
uptime -p
```

### `date`(1)

Print the system date and time

```
date [-uRI] [+FORMAT]
```

Display the current date and time using the host clock, optionally formatted with a strftime-style format string starting with +.

| オプション | 説明 |
|---|---|
| `-u` | Print Coordinated Universal Time (UTC). |
| `-R` | Output date and time in RFC 2822/5322 format. |
| `-I` | Output date in ISO 8601 format. |

**終了ステータス**: 0 on success, non-zero on invalid option.

```sh
date
date -u "+%Y-%m-%d %H:%M:%S"
```

### `hostname`(1)

Show or set the system's host name

```
hostname [-sf]
hostname NAME
```

Print the hostname read from /etc/hostname, or set a new hostname when invoked by root with a NAME operand.

| オプション | 説明 |
|---|---|
| `-s` | Display the short host name (cut at the first dot). |
| `-f` | Display the full host name. |

**終了ステータス**: 0 on success, non-zero on error or insufficient privileges.

```sh
hostname
hostname -s
```

### `hostnamectl`(1)

Control the system hostname

```
hostnamectl [status | set-hostname NAME]
```

Query or update the system hostname stored in /etc/hostname along with operating system details from /etc/os-release.

| オプション | 説明 |
|---|---|
| `status` | Show current hostname and OS metadata (default when invoked with no command). |
| `set-hostname NAME` | Set the static hostname to NAME (root privileges required). |

**終了ステータス**: 0 on success, non-zero on invalid hostname or permission error.

```sh
hostnamectl
sudo hostnamectl set-hostname devbox
```

### `timedatectl`(1)

Query system time and timezone settings

```
timedatectl [status | list-timezones]
```

Display local time, UTC time, and timezone information derived from the browser host environment.

| オプション | 説明 |
|---|---|
| `status` | Show current local time, UTC time, and active timezone (default). |
| `list-timezones` | Display available timezone identifiers. |

**終了ステータス**: 0 on success, non-zero on unknown subcommand.

```sh
timedatectl
timedatectl status
```

### `free`(1)

Display amount of free and used memory in the system

```
free [-b | -k | -m | -g | -h]
```

Report total, used, free, and available memory figures read from /proc/meminfo.

| オプション | 説明 |
|---|---|
| `-b, -k, -m, -g` | Show values in bytes, kibibytes (default), mebibytes, or gibibytes. |
| `-h` | Show values in human-readable units. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
free -h
free -m
```

### `lscpu`(1)

Display information about the CPU architecture

```
lscpu
```

Read CPU details from /proc/cpuinfo and host runtime metadata and print a concise summary including logical core count and architecture.

| オプション | 説明 |
|---|---|
|  | Runs with default formatted output derived from /proc/cpuinfo. |

**終了ステータス**: 0 on success, non-zero if /proc/cpuinfo cannot be read.

```sh
lscpu
```

### `lsmem`(1)

List available memory ranges and totals

```
lsmem
```

Display total and available memory information sourced from /proc/meminfo and browser runtime metrics.

| オプション | 説明 |
|---|---|
|  | Runs with default summary output. |

**終了ステータス**: 0 on success, non-zero if /proc/meminfo cannot be read.

```sh
lsmem
```

### `ps`(1)

Report a snapshot of the current processes

```
ps [-eAf] [aux]
```

List active processes retrieved from OS.kernel.proc.list() with PID, parent PID, user, state, terminal, and command line.

| オプション | 説明 |
|---|---|
| `-e, -A` | Select all processes. |
| `-f` | Do full-format listing including UID, PPID, and full command line. |
| `a, u, x` | BSD-style flags to show processes for all users with user-oriented columns. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
ps -ef
ps aux
```

### `top`(1)

Display Unionx processes and system summary

```
top [-b] [-n N] [-d SEC]
```

Periodically render uptime, memory statistics, and active kernel process entries from OS.kernel.proc.list(). Press q to quit interactive mode.

| オプション | 説明 |
|---|---|
| `-b` | Batch mode suitable for sending output to pipes or files. |
| `-n N` | Stop after N refresh iterations. |
| `-d SEC` | Delay between screen updates in seconds. |

**終了ステータス**: 0 on success, non-zero on invalid options.

```sh
top
top -b -n 1
```

### `kill`(1)

Send a signal to a process

```
kill [-s SIG | -SIG] PID...
kill -l
```

Deliver a signal (default: TERM) to each specified PID via OS.kernel.proc.kill(). Non-root users may only signal their own processes.

| オプション | 説明 |
|---|---|
| `-s SIG, -SIG` | Specify the signal name or number to send (e.g., TERM, KILL, INT, 9, 15). |
| `-l` | List supported signal names. |

**終了ステータス**: 0 if all signals were delivered, non-zero if a PID is missing or denied.

```sh
kill 12
kill -9 12
kill -l
```

### `killall`(1)

Kill processes by name

```
killall [-v] [-s SIG | -SIG] NAME...
```

Find running processes matching NAME in OS.kernel.proc.list() and send the specified signal (default: TERM).

| オプション | 説明 |
|---|---|
| `-s SIG, -SIG` | Send SIG instead of TERM. |
| `-v` | Report each signaled process. |

**終了ステータス**: 0 if at least one matching process was signaled, non-zero otherwise.

```sh
killall sleep
killall -9 -v watch
```

### `watch`(1)

Execute a command periodically, showing output fullscreen

```
watch [-t] [-n SEC] COMMAND...
```

Repeatedly execute COMMAND via the shell at fixed intervals and refresh the terminal output. Press Ctrl+C or q to exit.

| オプション | 説明 |
|---|---|
| `-n SEC` | Specify the update interval in seconds (default: 2). |
| `-t` | Turn off the header showing the interval, command, and current time. |

**終了ステータス**: 0 on normal exit, non-zero on invalid options or execution error.

```sh
watch -n 1 date
watch -t ps
```

### `dmesg`(1)

Print or control the kernel ring buffer

```
dmesg [-cT] [-l LEVEL]
```

Read messages recorded in the Unionx kernel ring buffer (OS.klog) with timestamps and boot-relative offsets.

| オプション | 説明 |
|---|---|
| `-c` | Clear the ring buffer after printing (root only). |
| `-T` | Print human-readable timestamps. |
| `-l LEVEL` | Filter messages to the specified log level. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
dmesg
dmesg -T
```

### `journalctl`(1)

Query the system log journal

```
journalctl [-r] [-n N] [-u UNIT] [-p PRIORITY]
```

Inspect system and kernel log entries collected from OS.klog and /var/log/syslog.

| オプション | 説明 |
|---|---|
| `-n N` | Show the most recent N log entries. |
| `-r` | Show newest entries first (reverse chronological order). |
| `-u UNIT` | Filter messages matching the specified service unit or tag. |
| `-p PRIORITY` | Filter messages by log priority/level. |

**終了ステータス**: 0 on success, non-zero on error or missing log access.

```sh
journalctl -n 20 -r
journalctl -u auth
```

### `logger`(1)

Enter messages into the system log

```
logger [-t TAG] [-p PRIORITY] [MESSAGE...]
```

Append a log entry to the system log via OS.klog and syslog files. If MESSAGE is omitted, read lines from standard input.

| オプション | 説明 |
|---|---|
| `-t TAG` | Mark every line in the log with the specified TAG. |
| `-p PRIORITY` | Set the message priority or severity level. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
logger -t backup "Archive completed"
```

### `systemctl`(1)

Control the Unionx service manager and inspect units

```
systemctl [COMMAND [UNIT...]]
```

Query and control system services and targets. Modifying unit state or boot configuration requires root privileges.

| オプション | 説明 |
|---|---|
| `status [UNIT]` | Show runtime status of the system or a specific unit. |
| `start \| stop \| restart UNIT` | Start, stop, or restart the specified service unit. |
| `enable \| disable UNIT` | Enable or disable a unit for automatic startup. |
| `is-active UNIT` | Check whether UNIT is currently active. |
| `list-units` | List known units and their current states. |

**終了ステータス**: 0 on success, non-zero if a unit is missing, inactive (for status checks), or denied.

```sh
systemctl list-units
sudo systemctl restart syslog
```

### `crontab`(1)

Maintain per-user scheduled task tables

```
crontab [-u USER] [-l | -e | -r]
crontab [-u USER] FILE
```

Install, list, edit, or remove scheduled command tables stored for each user in the virtual filesystem. Accessing another user's crontab with `-u` requires root privileges.

| オプション | 説明 |
|---|---|
| `-l` | Display the current crontab on standard output. |
| `-e` | Edit the current crontab using the terminal editor. |
| `-r` | Remove the current crontab. |
| `-u USER` | Operate on USER's crontab (root only). |

**終了ステータス**: 0 on success, non-zero if crontab is missing, invalid, or denied.

```sh
crontab -l
crontab myjobs.cron
```

### `df`(1)

Report filesystem disk space usage

```
df [-hTi] [FILE...]
```

Display total, used, and available space for each mounted filesystem computed from OS.blk.df() and VFS store usage statistics.

| オプション | 説明 |
|---|---|
| `-h` | Print sizes in human readable format (e.g., 1K, 234M). |
| `-T` | Include the filesystem type column. |
| `-i` | List inode usage information instead of byte usage. |

**終了ステータス**: 0 on success, non-zero if a specified path cannot be accessed.

```sh
df -hT
df -i
```

### `du`(1)

Estimate file space usage

```
du [-hsa] [FILE...]
```

Summarize disk usage of the set of FILEs, recursively for directories, by walking inodes in the virtual filesystem.

| オプション | 説明 |
|---|---|
| `-h` | Print sizes in human readable format. |
| `-s` | Display only a total for each argument. |
| `-a` | Write counts for all files, not just directories. |

**終了ステータス**: 0 on success, non-zero if a path cannot be traversed or read.

```sh
du -sh /var /usr
du -ha .
```

### `neofetch`(1)

Display system information

```
neofetch
```

Read runtime metadata from the virtual filesystem (such as /etc/os-release, /etc/hostname, and /proc entries) and display a concise system summary alongside ASCII art.

| オプション | 説明 |
|---|---|
|  | Runs with default output derived from the current Unionx instance. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
neofetch
```


---

## ネットワーク・転送

### `ping`(1)

Probe reachability and latency to a host

```
ping [-c COUNT] DESTINATION
```

Measure round-trip reachability to DESTINATION using browser-supported network probes (raw ICMP sockets are unavailable inside browsers).

| オプション | 説明 |
|---|---|
| `-c COUNT` | Stop after sending COUNT probe requests. |

**終了ステータス**: 0 if at least one probe succeeded, non-zero on failure or invalid arguments.

```sh
ping -c 4 example.com
```

### `curl`(1)

Transfer data from or to a URL

```
curl [-sSLiIO] [-X METHOD] [-H HEADER] [-d DATA] [-o FILE] URL
```

Perform HTTP(S) requests using the browser Fetch API (subject to browser CORS policy) and print the response body or save it into the VFS.

| オプション | 説明 |
|---|---|
| `-X METHOD` | Specify the HTTP request method (e.g., GET, POST, HEAD). |
| `-H HEADER` | Add a custom request header line. |
| `-d DATA` | Send DATA as the request body. |
| `-o FILE` | Write output to FILE instead of standard output. |
| `-O` | Write output to a local file named after the remote URL path. |
| `-i` | Include response headers in the output. |
| `-I` | Fetch HTTP headers only (HEAD request). |
| `-s, -S` | Silent mode; with `-S`, still print errors. |
| `-L` | Follow HTTP redirects. |

**終了ステータス**: 0 on success, non-zero on network, CORS, or file write error.

```sh
curl -s https://example.com
curl -o page.html https://example.com
```

### `wget`(1)

Retrieve files from the web into the VFS

```
wget [-q] [-O FILE] URL...
```

Download resources over HTTP(S) using the browser Fetch API (subject to CORS restrictions) and store them in the virtual filesystem.

| オプション | 説明 |
|---|---|
| `-O FILE` | Save downloaded content to FILE (use - to write to standard output). |
| `-q` | Quiet mode; suppress progress messages. |

**終了ステータス**: 0 on success, non-zero on download or filesystem error.

```sh
wget https://example.com/data.json
wget -q -O - https://example.com/info.txt
```

### `nslookup`(1)

Query DNS name records

```
nslookup NAME [SERVER]
```

Resolve domain names and print DNS records via browser-accessible DNS resolution endpoints (subject to network/CORS availability).

| オプション | 説明 |
|---|---|
|  | Accepts a host NAME and optional DNS SERVER operand. |

**終了ステータス**: 0 if lookup succeeded, non-zero on resolution or network error.

```sh
nslookup example.com
```

### `dig`(1)

DNS lookup utility

```
dig [+short] NAME [TYPE]
```

Query DNS records (such as A, AAAA, CNAME, MX, TXT) for NAME using browser-compatible DNS lookup requests.

| オプション | 説明 |
|---|---|
| `+short` | Display terse answer values only. |

**終了ステータス**: 0 on success, non-zero on lookup or network failure.

```sh
dig example.com A
dig +short example.com
```

### `host`(1)

DNS lookup utility

```
host [-t TYPE] NAME
```

Convert hostnames to addresses or inspect specified DNS record types through browser-compatible DNS queries.

| オプション | 説明 |
|---|---|
| `-t TYPE` | Select the DNS query record type (e.g., A, AAAA, MX, TXT). |

**終了ステータス**: 0 if records were found, non-zero on failure.

```sh
host example.com
host -t MX example.com
```

### `upload`(1)

Import files from the host browser into the VFS

```
upload [DEST]
```

Open the browser file chooser and copy selected host file(s) into the Unionx virtual filesystem at DEST (or the current working directory if omitted). Write permission on the destination directory is required.

| オプション | 説明 |
|---|---|
|  | Accepts an optional destination path operand; no additional flags are required. |

**終了ステータス**: 0 if uploaded successfully, non-zero if canceled or write permission is denied.

```sh
upload
upload /tmp/data.txt
```

### `download`(1)

Export VFS files to the host browser

```
download FILE...
```

Read one or more files from the Unionx virtual filesystem and trigger a browser download for each file. Read permission on each FILE is required.

| オプション | 説明 |
|---|---|
|  | Accepts one or more FILE operands; no additional flags are required. |

**終了ステータス**: 0 on success, non-zero if a file does not exist or cannot be read.

```sh
download report.txt
download archive.tar.gz
```


---

## その他

### `javascript3`(1)

Execute JavaScript files or interactive snippets inside Unionx

```
javascript3 [FILE [ARG...]]
```

Run a JavaScript source file from the VFS within the Unionx runtime context, or start an interactive prompt when invoked without a FILE argument on a TTY.

| オプション | 説明 |
|---|---|
|  | Pass a FILE operand to run a script, or invoke with no arguments for interactive use. |

**終了ステータス**: 0 on success (or the script return code), non-zero on syntax or runtime error.

```sh
javascript3 script.js
```


---

## ユーザー/グループ管理（root）

### `useradd`(8)

Create a new user account

```
useradd [-m] [-d HOME] [-s SHELL] [-g GROUP] [-G GROUPS] [-u UID] [-c COMMENT] LOGIN
```

Add a new user entry to /etc/passwd, /etc/shadow, and /etc/group, and reload the Unionx user database via OS.users.reload(). Requires root privileges.

| オプション | 説明 |
|---|---|
| `-m` | Create the user's home directory if it does not exist. |
| `-d HOME` | Specify the home directory path. |
| `-s SHELL` | Specify the login shell path. |
| `-g GROUP` | Set the primary login group (name or GID). |
| `-G GROUPS` | Comma-separated list of supplementary groups. |
| `-u UID` | Specify the numeric user ID. |
| `-c COMMENT` | Set the GECOS comment field. |

**終了ステータス**: 0 on success, non-zero if the user already exists, arguments are invalid, or caller is not root.

```sh
useradd -m -s /bin/sh alice
```

### `userdel`(8)

Delete a user account and related files

```
userdel [-r] LOGIN
```

Remove the specified user from /etc/passwd, /etc/shadow, and group memberships, then reload user records. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-r` | Remove the user's home directory along with the account entry. |

**終了ステータス**: 0 on success, non-zero if the user does not exist or permission is denied.

```sh
userdel -r alice
```

### `usermod`(8)

Modify a user account

```
usermod [-d HOME] [-s SHELL] [-g GROUP] [-G GROUPS] [-a] [-c COMMENT] [-L | -U] LOGIN
```

Update fields of an existing user record in /etc/passwd, /etc/shadow, and /etc/group. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-d HOME` | Change the user's home directory. |
| `-s SHELL` | Change the login shell. |
| `-g GROUP` | Change the primary group. |
| `-G GROUPS` | Set supplementary groups (comma-separated). |
| `-a` | With `-G`, append to existing supplementary groups instead of replacing. |
| `-c COMMENT` | Update the GECOS comment field. |
| `-L / -U` | Lock or unlock the user password. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
usermod -a -G wheel alice
```

### `groupadd`(8)

Create a new group

```
groupadd [-g GID] GROUP
```

Create a new group entry in /etc/group and /etc/gshadow and reload the user database. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-g GID` | Assign the specified numeric group ID. |

**終了ステータス**: 0 on success, non-zero if the group already exists or permission is denied.

```sh
groupadd devs
groupadd -g 1200 devs
```

### `groupdel`(8)

Delete a group

```
groupdel GROUP
```

Remove the specified group entry from /etc/group and /etc/gshadow and reload the user database. Requires root privileges.

| オプション | 説明 |
|---|---|
|  | Accepts a GROUP operand; no extra options are required. |

**終了ステータス**: 0 on success, non-zero if the group is missing, in use as a primary group, or permission is denied.

```sh
groupdel devs
```

### `groupmod`(8)

Modify a group definition

```
groupmod [-g GID] [-n NEW_GROUP] GROUP
```

Change the name or numeric GID of an existing group in /etc/group and /etc/gshadow. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-g GID` | Change the numeric group ID to GID. |
| `-n NEW_GROUP` | Rename the group to NEW_GROUP. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
groupmod -n developers devs
```

### `chpasswd`(8)

Update passwords in batch mode

```
chpasswd
```

Read lines of the form "username:password" from standard input and update each account's salted hash in /etc/shadow. Requires root privileges.

| オプション | 説明 |
|---|---|
|  | Reads username:password pairs from stdin; no flags are required. |

**終了ステータス**: 0 on success, non-zero on malformed input, unknown user, or permission error.

```sh
echo 'alice:secret' | chpasswd
```

### `sudo`(8)

Execute a command as another user

```
sudo [-u USER] [-s | -i] COMMAND [ARG...]
```

Allow permitted users (according to system policy such as /etc/sudoers or administrative group membership) to run COMMAND as root or USER. Authentication events are logged via OS.klog.

| オプション | 説明 |
|---|---|
| `-u USER` | Run the command as USER instead of root. |
| `-s` | Run a shell specified by the SHELL environment variable or target user entry. |
| `-i` | Run a login shell as the target user. |

**終了ステータス**: Exit status of the invoked command, or 1 if denied or authentication fails.

```sh
sudo cat /etc/shadow
sudo -u alice whoami
```


---

## ディスク・パーティション（root）

### `fdisk`(8)

Display or manipulate disk partition tables

```
fdisk -l [DEVICE...]
fdisk DEVICE
```

Inspect and edit partition tables on virtual block devices via OS.blk. When invoked with DEVICE, enters an interactive menu to print, add, delete, or write partition entries. Modifying tables requires root privileges.

| オプション | 説明 |
|---|---|
| `-l` | List partition tables for the specified devices (or all disks if omitted) and exit. |

**終了ステータス**: 0 on success, non-zero if device is missing, invalid, or permission is denied.

```sh
fdisk -l
sudo fdisk /dev/vda
```

### `parted`(8)

Partition manipulation program

```
parted [-l] [DEVICE [COMMAND...]]
```

List, create, or delete partitions on virtual disks managed by OS.blk. Supports listing layouts or executing partition commands such as print, mklabel, mkpart, and rm. Changes require root privileges.

| オプション | 説明 |
|---|---|
| `-l` | List partition layout on all detected block devices. |

**終了ステータス**: 0 on success, non-zero on invalid arguments or permission error.

```sh
parted -l
sudo parted /dev/vda print
```

### `mkfs`(8)

Build a Unionx filesystem

```
mkfs [-t TYPE] [-L LABEL] DEVICE
```

Front-end for creating filesystems on virtual block devices via OS.blk.mkfs. Supported types include ext4, vfat, and idbfs. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-t TYPE` | Specify the filesystem type to create (ext4, vfat, or idbfs). |
| `-L LABEL` | Set the volume label for the new filesystem. |

**終了ステータス**: 0 on success, non-zero if device is mounted, unknown, or caller lacks privilege.

```sh
sudo mkfs -t ext4 -L rootfs /dev/vda1
```

### `mkfs.ext4`(8)

Create an ext4 filesystem on a block device

```
mkfs.ext4 [-L LABEL] [-F] DEVICE
```

Format DEVICE as an ext4 filesystem via OS.blk.mkfs. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-L LABEL` | Assign a volume label to the filesystem. |
| `-F` | Force creation even when prompted or overwriting existing metadata. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
sudo mkfs.ext4 -L data /dev/vda2
```

### `mkfs.vfat`(8)

Create a vfat (FAT) filesystem on a block device

```
mkfs.vfat [-n LABEL] DEVICE
```

Format DEVICE as a vfat filesystem via OS.blk.mkfs. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-n LABEL` | Set the volume name (label) for the filesystem. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
sudo mkfs.vfat -n EFI /dev/vda1
```

### `mkfs.idbfs`(8)

Create an IndexedDB-backed Unionx filesystem

```
mkfs.idbfs [-L LABEL] DEVICE
```

Initialize an idbfs filesystem backed by browser IndexedDB storage via OS.blk.mkfs. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-L LABEL` | Set the filesystem volume label. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
sudo mkfs.idbfs -L home /dev/vdb1
```

### `fsck`(8)

Check and repair a Unionx filesystem

```
fsck [-pyn] DEVICE
```

Verify filesystem metadata and consistency on DEVICE via OS.blk.fsck. Repairing a filesystem requires root privileges.

| オプション | 説明 |
|---|---|
| `-p` | Automatically repair safe inconsistencies. |
| `-y` | Assume yes and attempt repairs where possible. |
| `-n` | Check only; make no modifications to the filesystem. |

**終了ステータス**: 0 if no errors were found or repairs succeeded, non-zero on unresolved errors.

```sh
sudo fsck -n /dev/vda1
sudo fsck -y /dev/vda1
```

### `lsblk`(8)

List block devices

```
lsblk [-f] [DEVICE...]
```

Display information about all available virtual block devices and partitions from OS.blk.disks() and current mount points.

| オプション | 説明 |
|---|---|
| `-f` | Include filesystem type, label, UUID, and mount point details. |

**終了ステータス**: 0 on success, non-zero if a specified device does not exist.

```sh
lsblk
lsblk -f
```

### `blkid`(8)

Locate and print block device attributes

```
blkid [DEVICE...]
```

Print filesystem metadata attributes (such as UUID, TYPE, and LABEL) for each specified block device, or for all known block devices if omitted.

| オプション | 説明 |
|---|---|
|  | Accepts optional DEVICE path operands. |

**終了ステータス**: 0 on success, non-zero if a device is not found.

```sh
blkid
blkid /dev/vda1
```

### `mount`(8)

Mount a filesystem

```
mount
mount -a
mount [-t TYPE] [-o OPTIONS] DEVICE DIR
```

Attach the filesystem on DEVICE to directory DIR via OS.blk.mount. With no arguments, print currently active mounts from the VFS. Mounting filesystems requires root privileges.

| オプション | 説明 |
|---|---|
| `-a` | Mount all filesystems listed in /etc/fstab. |
| `-t TYPE` | Indicate the filesystem type. |
| `-o OPTIONS` | Pass comma-separated mount options (e.g., ro, rw). |

**終了ステータス**: 0 on success, non-zero on error or insufficient privileges.

```sh
mount
sudo mount -o ro /dev/vda2 /mnt
```

### `umount`(8)

Unmount filesystems

```
umount TARGET | DEVICE
```

Detach a mounted filesystem from the VFS hierarchy via OS.blk.umount, flushing pending writes before removal. Requires root privileges.

| オプション | 説明 |
|---|---|
|  | Accepts a mount point TARGET or block DEVICE operand. |

**終了ステータス**: 0 on success, non-zero if target is busy, not mounted, or permission is denied.

```sh
sudo umount /mnt
```

### `sync`(8)

Synchronize cached VFS writes to persistent storage

```
sync
```

Flush dirty in-memory inodes and write-behind buffers to backing storage by calling OS.vfs.flush().

| オプション | 説明 |
|---|---|
|  | Takes no options. |

**終了ステータス**: 0 if flush completed successfully, non-zero on storage error.

```sh
sync
```


---

## サービス・電源・カーネル（root）

### `init`(8)

Process control initialization (PID 1)

```
init [RUNLEVEL]
```

Inspect or manage the system initialization daemon (PID 1) and transition between runlevels or targets. Runlevel changes require root privileges.

| オプション | 説明 |
|---|---|
| `RUNLEVEL` | Target runlevel (e.g., 0 to power off, 6 to reboot, or multi-user level). |

**終了ステータス**: 0 on success, non-zero if privileges are insufficient or the runlevel is invalid.

```sh
sudo init 6
sudo init 0
```

### `service`(8)

Run or inspect a system service

```
service SCRIPT COMMAND
service --status-all
```

Control system services by invoking the requested action (start, stop, restart, or status) on a named service.

| オプション | 説明 |
|---|---|
| `--status-all` | Display status for all registered services. |

**終了ステータス**: 0 on success, non-zero if the service or command is unknown or fails.

```sh
service --status-all
sudo service cron status
```

### `reboot`(8)

Reboot the Unionx system

```
reboot [-f]
```

Flush pending filesystem writes via OS.vfs.flush(), record the event in the kernel log, and restart the Unionx session. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-f` | Force immediate reboot without graceful service shutdown. |

**終了ステータス**: 0 when reboot is initiated, non-zero if permission is denied.

```sh
sudo reboot
```

### `poweroff`(8)

Power off the Unionx system

```
poweroff [-f]
```

Flush pending VFS writes via OS.vfs.flush(), log shutdown activity, and halt the Unionx instance. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-f` | Force immediate power-off without graceful service shutdown. |

**終了ステータス**: 0 when power-off is initiated, non-zero if permission is denied.

```sh
sudo poweroff
```

### `shutdown`(8)

Halt, power off, or reboot the system

```
shutdown [-h | -r | -c] [TIME] [WALL...]
```

Schedule or immediately perform system shutdown or reboot, flushing VFS changes before halting. Requires root privileges.

| オプション | 説明 |
|---|---|
| `-h` | Halt or power off the system. |
| `-r` | Reboot the system after shutdown. |
| `-c` | Cancel a pending shutdown. |

**終了ステータス**: 0 on success, non-zero on invalid arguments or insufficient privileges.

```sh
sudo shutdown -h now
sudo shutdown -r now
```

### `sysctl`(8)

Configure or display kernel parameters at runtime

```
sysctl [-n] VARIABLE...
sysctl -a
sysctl -w VARIABLE=VALUE...
```

Read or modify runtime kernel parameters exposed under /proc/sys. Modifying parameters requires root privileges.

| オプション | 説明 |
|---|---|
| `-a` | Display all currently available kernel parameters. |
| `-n` | Print only parameter values without key names. |
| `-w` | Write a new value to the specified parameter. |

**終了ステータス**: 0 on success, non-zero if a parameter does not exist or write is denied.

```sh
sysctl -a
sudo sysctl -w kernel.hostname=unionx
```

### `lsmod`(8)

Show the status of loaded kernel modules

```
lsmod
```

Format and print the contents of /proc/modules showing loaded module names, sizes, and usage counts.

| オプション | 説明 |
|---|---|
|  | Takes no options. |

**終了ステータス**: 0 on success, non-zero if /proc/modules cannot be read.

```sh
lsmod
```

### `modprobe`(8)

Add and remove kernel modules

```
modprobe [-rv] MODULENAME
```

Load or unload virtual kernel modules in the Unionx module registry. Modifying loaded modules requires root privileges.

| オプション | 説明 |
|---|---|
| `-r` | Remove (unload) the specified module instead of inserting it. |
| `-v` | Print verbose messages describing actions taken. |

**終了ステータス**: 0 on success, non-zero if module is unknown, busy, or permission is denied.

```sh
sudo modprobe -v vfat
sudo modprobe -r vfat
```


---

## ネットワーク設定

### `ip`(8)

Show network interfaces, addresses, and routing information

```
ip [-br] OBJECT [COMMAND]
```

Display virtual network interface, address, and route information available within the Unionx browser runtime environment.

| オプション | 説明 |
|---|---|
| `addr \| a` | Display protocol addresses assigned to network interfaces. |
| `link \| l` | Display network interface link state information. |
| `route \| r` | Display routing table entries. |
| `-br` | Print concise brief output where supported. |

**終了ステータス**: 0 on success, non-zero on unknown object or invalid arguments.

```sh
ip addr
ip route
```

### `ifconfig`(8)

Display network interface configuration

```
ifconfig [-a] [INTERFACE]
```

Show status and addressing details for virtual network interfaces exposed by Unionx.

| オプション | 説明 |
|---|---|
| `-a` | Display all interfaces, including inactive ones. |

**終了ステータス**: 0 on success, non-zero if a specified interface does not exist.

```sh
ifconfig
ifconfig lo
```

### `ss`(8)

Inspect socket statistics

```
ss [-tulnp]
```

Display socket and connection table information available in the Unionx runtime environment.

| オプション | 説明 |
|---|---|
| `-t` | Show TCP sockets. |
| `-u` | Show UDP sockets. |
| `-l` | Show only listening sockets. |
| `-n` | Show numeric ports and addresses. |
| `-p` | Show process information when available. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
ss -tulnp
```

### `netstat`(8)

Print network connections, routing tables, and interface statistics

```
netstat [-tulnrp]
```

Report socket, routing, and interface status derived from the Unionx runtime network state.

| オプション | 説明 |
|---|---|
| `-t, -u` | Filter TCP or UDP sockets. |
| `-l` | Show only listening sockets. |
| `-n` | Display numeric addresses and port numbers. |
| `-r` | Display the routing table. |
| `-p` | Display associated process details when available. |

**終了ステータス**: 0 on success, non-zero on error.

```sh
netstat -tuln
netstat -r
```


---

## パッケージ管理

### `pkg`(8)

Manage Unionx .wpk packages

```
pkg install FILE.wpk
pkg remove PACKAGE
pkg list
pkg info PACKAGE
```

Install, remove, and inspect .wpk software packages in the Unionx virtual filesystem. Package archives contain a manifest.json descriptor and files to deploy. Installing or removing packages requires root privileges.

| オプション | 説明 |
|---|---|
| `install FILE.wpk` | Extract and register the specified .wpk package archive. |
| `remove PACKAGE` | Uninstall files and metadata belonging to PACKAGE. |
| `list` | Display currently installed packages. |
| `info PACKAGE` | Show manifest metadata for an installed package. |

**終了ステータス**: 0 on success, non-zero if privileges are insufficient, archive is invalid, or package is missing.

```sh
pkg install ./app.wpk
pkg remove app
```


---

## シェル組み込みコマンド

`/bin/sh` に内蔵されているコマンドです（`help [パターン]` で一覧・詳細を表示できます）。`cd`・`exit`・`alias` など一部は `/usr/bin` にも同名のスタブがあり、`which` / `type` で解決できます。

| コマンド | 書式 | 説明 |
|---|---|---|
| `alias` | `alias [-p] [name[=value] ...]` | Define or display aliases. Without arguments, prints the list of aliases in reusable form. With NAME=VALUE, defines an alias replacing NAME with VALUE. |
| `unalias` | `unalias [-a] name [name ...]` | Remove each NAME from the list of defined aliases. If -a is supplied, all alias definitions are removed. |
| `source` | `source filename [arguments]` | Execute commands from a file in the current shell. Reads and executes commands from FILENAME in the current shell environment. Searches PATH if FILENAME contains no slash, then falls back to cwd. |
| `.` | `. filename [arguments]` | Execute commands from a file in the current shell. POSIX synonym for 'source'. Must be dispatched as a shell builtin. |
| `export` | `export [-fn] [name[=value] ...] or export -p` | Set export attribute for shell variables. Marks each NAME for automatic export to child processes. -n removes the export property; -p displays exported variables. |
| `unset` | `unset [-fv] [name ...]` | Unset values and attributes of shell variables and functions. Without options, unsets each variable NAME. With -f, unsets shell functions. |
| `history` | `history [-c] [-d offset] [n] or history -anrw [filename] or history -ps arg [arg...]` | Display or manipulate the history list. Prints numbered command history. -c clears, -d deletes offset, -s appends entry, -r/-w/-a read/write/append history file. |
| `exit` | `exit [n]` | Exit the shell. Exits the shell with status N (modulo 256). Defaults to the exit status of the last command. |
| `help` | `help [-dms] [pattern ...]` | Display information about builtin commands. Displays brief summaries of builtin commands. Options: -d short description, -s synopsis only, -m man-like format. |
| `type` | `type [-afptP] name [name ...]` | Display information about command type. Indicates how each NAME would be interpreted if used as a command (alias, keyword, builtin, or file path). |
| `cd` | `cd [dir]` | Change the shell working directory. Changes current directory to DIR (or $HOME if omitted). 'cd -' switches to $OLDPWD. |
| `pwd` | `pwd [-LP]` | Print the name of the current working directory. Prints the absolute pathname of the current working directory. |
| `echo` | `echo [-neE] [arg ...]` | Write arguments to the standard output. Writes each ARG separated by spaces and terminated by newline (-n suppresses newline, -e enables escapes). |
| `printf` | `printf format [arguments]` | Formats and prints arguments under control of format. Prints ARGUMENTS formatted according to FORMAT, similar to C printf(3). |
| `read` | `read [-rs] [-p prompt] [name ...]` | Read a line from standard input and split into fields. Assigns words read from stdin to each NAME. |
| `eval` | `eval [arg ...]` | Execute arguments as a shell command. Concatenates ARGs into a single command line and executes it in the current shell. |
| `exec` | `exec [command [arguments ...]]` | Replace the shell with the given command. Executes COMMAND without creating a new process, or alters redirections if omitted. |
| `set` | `set [-abefhkmnptuvx] [arg ...]` | Set or unset values of shell options and positional parameters. Modifies shell flags or prints all shell variables when called with no arguments. |
| `shift` | `shift [n]` | Shift positional parameters. Renames positional parameters $N+1, $N+2 ... to $1, $2 ... (default N=1). |
| `return` | `return [n]` | Return from a shell function or sourced script. Returns status N to the caller of a function or source/. |
| `break` | `break [n]` | Exit for, while, or until loops. Exits N enclosing loops (default 1). |
| `continue` | `continue [n]` | Resume for, while, or until loops. Resumes the next iteration of the Nth enclosing loop. |
| `trap` | `trap [action] [signal ...]` | Trap signals and other events. Registers ACTION to run when SIGNAL is received. |
| `umask` | `umask [-pS] [mode]` | Display or set file mode mask. Sets the user file-creation mask to MODE. |
| `command` | `command [-pVv] command [arg ...]` | Execute a simple command bypassing shell functions. Runs COMMAND without invoking functions or aliases. |
| `builtin` | `builtin [shell-builtin [arg ...]]` | Execute shell builtins directly. Executes the specified shell builtin, disabling function lookup. |
| `jobs` | `jobs [-lprs] [jobspec ...]` | Display status of jobs. Lists active background and stopped jobs. |
| `fg` | `fg [job_spec]` | Move job to the foreground. Resumes JOB_SPEC in the foreground. |
| `bg` | `bg [job_spec ...]` | Move jobs to the background. Resumes each JOB_SPEC in the background. |
| `wait` | `wait [id ...]` | Wait for job completion and return exit status. Waits for each specified process or job. |
| `kill` | `kill [-s sigspec \| -n signum \| -sigspec] pid ...` | Send a signal to a job or process. Sends the named signal (default SIGTERM) to PIDs. |
| `true` | `true` | Return a successful result. Always exits with status 0. |
| `false` | `false` | Return an unsuccessful result. Always exits with status 1. |
| `test` | `test expr` | Evaluate conditional expression. Evaluates file, string, and numeric expressions; returns 0 if true, 1 if false. |
| `[` | `[ expr ]` | Evaluate conditional expression. Synonym for 'test' requiring a closing ']' argument. |
| `local` | `local name[=value] ...` | Define local variables inside a shell function. Restricts variable scope to the current function. |
| `readonly` | `readonly [-p] [name[=value] ...]` | Mark shell variables as unchangeable. Prevents reassignment or unsetting of listed variables. |
| `hash` | `hash [-r] [name ...]` | Remember or display program locations. Caches resolved PATH lookups for commands. |
| `logout` | `logout [n]` | Exit a login shell. Exits a login shell with status N. |

そのほかのビルトイン: `.`（`source` の同義語）・`:`・`[`（`test` の同義語）・`wait` など。

---

## man ページのないコマンド

| コマンド | 説明 |
|---|---|
| `halt` | `halt [-f] [-p] [-r] [-n] [-w] [-d]`。システム停止（root のみ）。`-p`/`--poweroff`＝電源断、`-r`/`--reboot`＝再起動、`-f`/`--force`＝強制、`-n`/`--no-sync`＝sync省略、`-w`/`--wtmp-only`＝wtmpに記録のみ |
| `cron` | `cron [-f\|-n] [--tick] [--stop]`。cron デーモン（root のみ）。`-f`/`-n`＝フォアグラウンド、`--tick`＝1回だけ実行、`--stop`＝停止。pid は `/run/crond.pid`、ログは `/var/log/syslog` |
| `bash` / `dash` | `/bin/sh` と同じシェル（`sh(1)` 参照） |
| `apropos` / `whatis` | `man` へのシンボリックリンク（上記 `man(1)` 参照） |
| `hello.sh` | `/usr/local/bin/hello.sh [名前]`。`#!/bin/sh` で書かれたサンプルスクリプト。挨拶と cwd・pid・計算結果を表示 |
| `selftest3` | `/usr/local/bin/selftest3`。OS の自己診断（part6D）を実行するラッパー |
| `:` `[` `bg` `break` `command` `continue` `eval` `exec` `fg` `jobs` `local` `read` `return` `set` `shift` `trap` `wait` | シェル組み込みコマンドの `/usr/bin` 側スタブ（仕様は上記「シェル組み込みコマンド」） |

---

## 終了コードの規約

| コード | 意味 |
|---|---|
| 0 | 成功 |
| 1 | 一般的なエラー（多くのコマンドで失敗時の値） |
| 2 | オプション／構文エラー（`sh` など） |
| 126 | 実行権限がない、ディレクトリを実行しようとした、`noexec` でマウントされている |
| 127 | コマンドが見つからない |
| 130 | Ctrl-C（`AbortSignal`）で中断 |

SUID / SGID ビットの付いた実行ファイルは、`nosuid` でマウントされていない限り所有者の権限で実行されます。

---

## U-OS との差分

コマンド本体・オプション・終了コードは U-OS 版と同一のコードです。実機（`unionx-upp-v8.js` を Node 22 ＋ IndexedDB 互換層で起動）で `PATH` 上の実行ファイルを列挙し、旧ドキュメントと突き合わせた結果は次のとおりです。

| 項目 | U-OS | UnionX |
|---|---|---|
| OS 名（`uname -s` / `-o`、`kernel.ostype`） | `U-OS` | `Unionx` |
| 既定ホスト名（`/etc/hostname`・`kernel.hostname`） | `u-os` | `unionx` |
| `/etc/os-release` | `NAME="U-OS"` / `ID=u-os` | `NAME="Unionx"` / `ID=unionx` |
| man ページの `.TH` フッタ | `U-OS` | `Unionx` |
| `apropos` / `whatis` | 旧ドキュメントに記載なし | `man` へのリンクとして存在（本書に追記） |
| `PATH` 上のコマンド数 | – | 172 エントリ（`:` `[` やシェル組み込みのスタブ、`bash` `dash` `hello.sh` `selftest3` を含む） |
| 実行モード | フルスクリーン TTY（ブートメニュー／ログイン） | 既定は **headless**（画面なし）。`data-mode="tty"` で従来どおりの CUI |

- headless（`Unionx.exec`）では標準出力が TTY ではないため、画面を使う対話コマンドは次のように振る舞います（実機確認済み）: `nano` は `nano: standard output is not a terminal` を出して終了コード 1、`less` / `man` はページングせず内容をそのまま標準出力へ書き出し、`watch` は 1 回だけ実行して終了コード 0 で戻ります。`top` は `-b`（バッチ）付きで使ってください（例: `top -b -n 1`）。対話操作が必要な場合は `data-mode="tty"` で起動します。
- 既定ユーザーは `root`（uid 0）と `user`（uid 1000、ホーム `/home/user`）です。`Unionx.exec` はセッション未確立の間 **root として実行**されます（API §1.3）。
- 旧ドキュメントの `sudo sysctl -w kernel.hostname=u-os` は、UnionX では `kernel.hostname=unionx` に読み替えてください。


---

## v8 posix-plus の追加コマンド

書式は実機の `--help` 出力の1行目です。

| コマンド | 説明 | 書式 |
|---|---|---|
| `ar` | アーカイブ作成 | `ar [-]KEY [FILE]... \| ar rcs ARCHIVE FILE... \| ar t ARCHIVE \| ar x ARCHIVE \| ar p ARCHIVE` |
| `arch` | CPU種別 | `arch [OPTION]...` |
| `at` | 時刻指定実行 | `at [-f FILE] [-q QUEUE] TIMESPEC \| at -l \| at --run-due` |
| `atq` | 予約一覧 | `atq [-q QUEUE]` |
| `atrm` | 予約削除 | `atrm JOB...` |
| `base32` | Base32変換 | `base32 [-d] [-w COLS] [-i] [FILE]` |
| `batch` | バッチ実行 | `batch [-f FILE]` |
| `bc` | 任意精度計算 | `bc [-l] [FILE]...` |
| `cal` | カレンダー | `cal [-3] [-y] [-m] [[MONTH] YEAR]` |
| `cksum` | CRC | `cksum [-a ALGO] [--tag] [FILE]...` |
| `cmp` | バイト比較 | `cmp [-l] [-s] [-n LIMIT] FILE1 [FILE2 [SKIP1 [SKIP2]]]` |
| `column` | 桁揃え | `column [-t] [-s SEP] [-c WIDTH] [FILE]...` |
| `comm` | 共通行の比較 | `comm [OPTION]... FILE1 FILE2` |
| `compress` | LZW圧縮 | `compress [-c] [-f] [-v] [FILE]...` |
| `csplit` | パターンで分割 | `csplit [-f PREFIX] [-n DIGITS] [-k] [-s] [-z] FILE PATTERN...` |
| `dd` | ブロックコピー | `dd [if=FILE] [of=FILE] [bs=BYTES] [ibs=BYTES] [obs=BYTES] [count=N] [skip=N] [seek=N] [conv=CONVS] [status=LEVEL]` |
| `ed` | 行エディタ | `ed [-p PROMPT] [-s] [FILE]` |
| `egrep` | grep -E | `grep [OPTION]... PATTERNS [FILE]...` |
| `ex` | 行エディタ | `ex [-s] [FILE]` |
| `expand` | タブを空白に | `expand [OPTION]... [FILE]...` |
| `factor` | 素因数分解 | `factor [OPTION]... [NUMBER]...` |
| `fgrep` | grep -F | `grep [OPTION]... PATTERNS [FILE]...` |
| `flock` | ファイルロック | `flock [-n] [-w SECONDS] FILE COMMAND [ARG]... \| flock [-n] FILE -c COMMAND` |
| `fmt` | 段落整形 | `fmt [-w WIDTH] [-u] [-s] [FILE]...` |
| `fold` | 行の折り返し | `fold [OPTION]... [FILE]...` |
| `fuser` | 使用プロセス特定 | `fuser [-k] [-v] FILE...` |
| `getconf` | 構成値の取得 | `getconf [-v specification] variable_name [pathname]` |
| `getent` | データベース参照 | `getent DATABASE [KEY]...` |
| `hexdump` | 16進ダンプ | `hexdump [-C] [-v] [-n LENGTH] [-s SKIP] [FILE]...` |
| `hostid` | ホストID | `hostid [OPTION]...` |
| `iconv` | 文字コード変換 | `iconv [OPTION]... [FILE]...` |
| `install` | 属性付きコピー | `install [-m MODE] [-D] [-t DIR] SOURCE... DEST \| install -d DIR...` |
| `ipcrm` | IPC削除 | `ipcrm [-q ID] [-m ID] [-s ID] [ID]...` |
| `ipcs` | IPC一覧 | `ipcs [-q] [-m] [-s] [-a]` |
| `join` | 行の結合 | `join [OPTION]... FILE1 FILE2` |
| `link` | ハードリンク作成 | `link FILE1 FILE2` |
| `locale` | ロケール情報 | `locale [OPTION]... [NAME]...` |
| `logname` | ログイン名 | `logname [OPTION]...` |
| `look` | 前方一致検索 | `look [-f] [-d] STRING [FILE]` |
| `m4` | マクロ処理 | `m4 [-D NAME[=VALUE]] [-U NAME] [FILE]...` |
| `md5sum` | MD5 | `md5sum [-c] [--tag] [FILE]...` |
| `mesg` | 書き込み許可 | `mesg [y\|n]` |
| `mkfifo` | FIFO作成 | `mkfifo [OPTION]... NAME...` |
| `mknod` | 特殊ファイル作成 | `mknod [OPTION]... NAME TYPE [MAJOR MINOR]` |
| `mktemp` | 一時ファイル | `mktemp [OPTION]... [TEMPLATE]` |
| `nice` | 優先度指定実行 | `nice [-n ADJUSTMENT] [COMMAND [ARG]...]` |
| `nl` | 行番号 | `nl [OPTION]... [FILE]...` |
| `nm` | シンボル一覧 | `nm [-g] [-u] [FILE]...` |
| `nohup` | HUP無視で実行 | `nohup COMMAND [ARG]...` |
| `nproc` | CPU数 | `nproc [--all]` |
| `numfmt` | 数値単位変換 | `numfmt [--to=UNIT] [--from=UNIT] [--format=FMT] [--suffix=SUFFIX] [NUMBER]...` |
| `od` | ダンプ | `od [OPTION]... [FILE]...` |
| `paste` | 行の連結 | `paste [OPTION]... [FILE]...` |
| `patch` | 差分適用 | `patch [-p NUM] [-R] [--dry-run] [-o OUT] [FILE] [PATCHFILE]` |
| `pathchk` | パス名検査 | `pathchk [-p] [-P] NAME...` |
| `pax` | アーカイブ | `pax [-r] [-w] [-v] [-f ARCHIVE] [FILE]...` |
| `pgrep` | プロセス検索 | `pgrep [OPTION]... PATTERN` |
| `pidof` | PID取得 | `pidof [OPTION]... PROGRAM...` |
| `pkill` | プロセスへシグナル | `pkill [OPTION]... PATTERN` |
| `posix-plus-test` | 内蔵テスト | `posix-plus-test [-v] [--keep]` |
| `pr` | 印刷用整形 | `pr [-l LINES] [-w WIDTH] [-h HEADER] [-n] [-d] [-t] [FILE]...` |
| `rat` | ネズミのアニメ | `rat [OPTION]...` |
| `renice` | 優先度変更 | `renice [-n] PRIORITY [-p] PID...` |
| `rev` | 行の逆順 | `rev [options] [file...]` |
| `setsid` | 新セッション | `setsid [-w] COMMAND [ARG]...` |
| `sha1sum` | SHA-1 | `sha1sum [-c] [--tag] [FILE]...` |
| `sha512sum` | SHA-512 | `sha512sum [-c] [--tag] [FILE]...` |
| `shuf` | シャッフル | `shuf [-n COUNT] [-r] [-i LO-HI] [-e ARG]... [FILE]` |
| `split` | 分割 | `split [OPTION]... [FILE [PREFIX]]` |
| `strings` | 文字列抽出 | `strings [-n MIN] [-t FORMAT] [-a] [FILE]...` |
| `stty` | 端末設定 | `stty [-a] [-g] [SETTING]...` |
| `sum` | チェックサム | `sum [-r] [-s] [FILE]...` |
| `tac` | 逆順出力 | `tac [-s SEP] [FILE]...` |
| `time` | 実行時間 | `time COMMAND(-p は未対応)` |
| `timeout` | 時間制限 | `timeout [-k AFTER] [-s SIGNAL] DURATION COMMAND [ARG]...` |
| `truncate` | サイズ変更 | `truncate -s SIZE FILE... \| truncate -r RFILE FILE...` |
| `tsort` | トポロジカルソート | `tsort [FILE]` |
| `tty` | 端末名 | `tty [-s]` |
| `uncompress` | .Z展開 | `uncompress [-c] [-f] [-v] [FILE]...` |
| `unexpand` | 空白をタブに | `unexpand [OPTION]... [FILE]...` |
| `unlink` | ファイル削除 | `unlink FILE` |
| `users` | ログインユーザー | `users [OPTION]... [FILE]` |
| `uudecode` | 復号 | `uudecode [-o OUT] [FILE]...` |
| `uuencode` | 符号化 | `uuencode [-m] [FILE] NAME` |
| `vfs` | パーティション管理 | `vfs COMMAND [ARGS]...` |
| `vmstat` | メモリ統計 | `vmstat [OPTION]... [DELAY [COUNT]]` |
| `wall` | 全員へ通知 | `wall [-n] [FILE]` |
| `write` | ユーザーへ通知 | `write USER [TTY]` |
| `yes` | 繰り返し出力 | `yes [STRING]...` |
