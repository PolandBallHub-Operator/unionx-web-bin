# UnionX API リファレンス

`unionx.js`（Unionx web bin v1.0.0）に実装されている公開APIをまとめたドキュメントです。
UnionX は、ブラウザ上で動く UNIX 風 OS「UnixOS」のコードを土台にした **`<script>` 1本で読み込めるバックエンド向けランタイム**です。Linux 風コマンド・パッケージ管理（`pkg`）・永続ファイルシステムを、画面なし（headless）でも使えます。

> **表記について**: 製品名は「UnionX」、コード上の識別子は大文字小文字を区別して `Unionx`（グローバル）、`unionx:*`（イベント／postMessage）、`UnionxError`、`unionx_api_storage` と書きます。`window.UnionX` のような綴りは**存在しません**。
> UnixOS 向けに書かれたコードをどこまでそのまま動かせるかは [§16 UnixOS との互換性](#16-unixos-との互換性) にまとめています（結論: sysAPI は無変更で動作。グローバル名・イベント名・postMessage の type・IndexedDB 名が異なる）。

ページ内には次の4系統の外部向けAPIがあります。

| 系統 | 入口 | 用途 |
|---|---|---|
| **Unionx ファサード** *(UnionX 新規)* | `window.Unionx`（`exec` / `run` / `spawn` / `fs` / `pkg` / `upload` / `download` / `info`） | 起動を待ってから呼べる最上位API。結果に `ok` が付き、ファイル・パッケージ・アップロードの便利関数を備える |
| **sysAPI** | `window.sysAPI`（= `window.Unionx.api`） | コマンド実行・ファイル・ストレージ・ユーザー・プロセスなどの高水準API（全て Promise）。**UnixOS と同一仕様** |
| **GUI API** | `window.Unionx.gui` | ウィンドウ・ダイアログ・トースト・レイヤー（DOM が必要） |
| **postMessage API** | `window.postMessage({type:'unionx:call', ...})` | 別オリジン／iframe から sysAPI を呼ぶ橋渡し（`/etc/wpk.conf` で制限） |

加えて、内部の低水準API（`OS.vfs` / `OS.kernel` / `OS.sh` など）も `window.Unionx` から参照できます（§13）。

> 以降 `OS` は `window.Unionx` を指します。

---

## 目次

1. [起動と読み込み](#1-起動と読み込み)
2. [Unionx ファサード API](#2-unionx-ファサード-api)
3. [共通仕様](#3-共通仕様)
4. [コマンド実行 API](#4-コマンド実行-api)
5. [端末（TTY）API](#5-端末ttyapi)
6. [ファイルシステム API](#6-ファイルシステム-api)
7. [ストレージ（KV）API](#7-ストレージkvapi)
8. [システム・ユーザー・プロセス・パーティション API](#8-システムユーザープロセスパーティション-api)
9. [イベント API](#9-イベント-api)
10. [GUI API（window / dialog / toast）](#10-gui-apiwindow--dialog--toast)
11. [postMessage API と `/etc/wpk.conf`](#11-postmessage-api-と-etcwpkconf)
12. [コマンドの自作（`#!/bin/js`）](#12-コマンドの自作binjs)
13. [低水準 `OS.*` API](#13-低水準-os-api)
14. [使用例](#14-使用例)
15. [注意事項・制限](#15-注意事項制限)
16. [UnixOS との互換性](#16-unixos-との互換性)

---

## 1. 起動と読み込み

### 1.1 読み込み

```html
<script src="unionx.js"></script>
<script>
  Unionx.ready.then(async () => {
    const r = await Unionx.exec('ls -l /etc | head -3');
    console.log(r.stdout);
  });
</script>
```

スクリプトを読み込むと即座に起動が始まり、グローバルに `window.Unionx`（と `window.sysAPI`）が生えます。Node では `globalThis.Unionx` です（`window` が未定義の素の Node 22 で動作を確認済み）。Web Worker ではコード上 `self` にぶら下がる設計ですが、Worker 実機での確認はしていません。

### 1.2 起動モード

| mode | 動作 |
|---|---|
| `headless`（**既定**） | DOM に触れずバックグラウンドで起動。ブートメニュー・ログインなし。CSS も注入しない |
| `tty` | 従来の UnixOS と同じ全画面 CUI コンソール（ブートメニュー → ログイン → 仮想端末 tty1〜6）。要 DOM。このとき初めて `<style>` を注入し `<html>` に `unionx-tty` クラスを付ける |
| `manual` | 自動起動しない。`Unionx.start()` を自分で呼ぶ |

モードの決まり方（先に見つかったものが優先）:

1. `<script src="unionx.js" data-mode="headless|tty|manual">`
2. `window.UnionxConfig = { mode, cmdline }`（**`unionx.js` を読み込む前**に定義すること）
3. 既定値 `headless`

そのほかの属性: `data-autostart="false"`（`manual` と同義）、`data-cmdline="..."`（ブートのコマンドライン文字列。`Unionx.boot.cmdline()` / `args()` で参照）。

```html
<script>window.UnionxConfig = { mode: 'manual' };</script>
<script src="unionx.js"></script>
<script>
  await Unionx.start();          // 以降 Unionx.exec などが使える
</script>
```

### 1.3 `Unionx.ready` / `Unionx.start(opts?)`

```ts
Unionx.ready: Promise<typeof Unionx>      // 起動完了で解決。起動失敗で reject
Unionx.start(opts?: {
  mode?: 'tty' | 'headless';              // 'tty' 以外は headless 扱い
  cmdline?: string;
  skipMenu?: boolean;                     // tty のブートメニューを省略
  countdown?: number;                     // tty のメニュー待ち秒数
}): Promise<typeof Unionx>
```

- `start()` は **何度呼んでも起動は1回**です（2回目以降は同じ `Unionx.ready` を返します）。
- `Unionx.exec` など §2 の関数は内部で `ready` を待つので、通常は `await Unionx.ready` を書かなくても動きます。ただし `sysAPI.*` や `Unionx.vfs` などの低水準APIを直接呼ぶ前には `await Unionx.ready` が必要です。
- 状態確認: `Unionx.boot.booted` / `Unionx.boot.headless` / `Unionx.boot.started` / `Unionx.boot.error()`。
- メタ情報: `Unionx.name`（`'Unionx'`）、`Unionx.version`（`'1.0.0'`）、`Unionx.config`（`{mode, cmdline}`）。

### 1.4 動作環境

| 環境 | 状況 |
|---|---|
| ブラウザ メインスレッド | 全機能（DOM イベント橋渡し・postMessage・GUI も可） |
| Web Worker（※未検証）/ Node | コマンド・VFS・`pkg`・sysAPI は可（Node で確認）。**`document` が無いので DOM イベント橋渡し・GUI は不可**（GUI は `ENOTSUP`）。`window.addEventListener` が無い環境では postMessage API も張られない |
| IndexedDB が無い環境 | 起動不可（`Unionx.ready` が `IndexedDB is not available` で reject）。Node では `fake-indexeddb` 等を先に読み込む |

---

## 2. Unionx ファサード API

`Unionx.*` の関数は **すべて Promise を返し、起動完了（`ready`）を待ってから**実行します。sysAPI（§4〜§8）の薄いラッパーに便利関数を足したものです。

### 2.1 コマンド実行

| メソッド | 戻り値 | 説明 |
|---|---|---|
| `Unionx.exec(cmd, opts?)` | `{stdout, stderr, code, ok}` | `sysAPI.execCommand` と同じ（`opts` も同じ）。`ok` は `code === 0` |
| `Unionx.run(cmd, opts?)` | `string`（stdout） | `code !== 0` なら例外。`err.code === 'ECMD'`、`err.result` に `exec` の結果、`err.message` は stderr（空なら `command failed`） |
| `Unionx.spawn(cmd, opts?)` | `sysAPI.spawn` と同じ | ストリーム受信（§4） |
| `Unionx.commands()` | `listCommands()` の配列 | `PATH` 上の実行ファイル一覧（name 昇順） |
| `Unionx.registerCommand(path, source, opts?)` | 絶対パス | `sysAPI.registerCommand` と同じ（§12） |

```js
const r = await Unionx.exec('ls /nonexist');
// { stdout:'', stderr:"ls: cannot access '/nonexist': No such file or directory\n", code:2, ok:false }

try { await Unionx.run('false'); }
catch (e) { console.log(e.code, e.result.code); }   // 'ECMD' 1
```

### 2.2 ファイル `Unionx.fs`

| メソッド | 戻り値 | 備考 |
|---|---|---|
| `readFile(path, opts?)` | `Uint8Array` | `opts` に `'utf8'` 等を渡せば文字列（sysAPI と同じ） |
| `readText(path, opts?)` | `string` | `readFile` を UTF-8 で読む |
| `writeFile(path, data, opts?)` | バイト数 | `data`: string / Uint8Array / ArrayBuffer、`opts: {mode, flag, append, cred}` |
| `writeText(path, text, opts?)` | バイト数 | 文字列を書く |
| `appendFile` / `exists` / `stat` / `readdir` / `mkdir` / `symlink` / `chmod` / `chown` | sysAPI と同じ | §6 |
| `watch(path, cb, opts?)` | `sysAPI.watchFile` | |
| `onChange(cb, opts?)` | 解除関数 | `sysAPI.onFsChange` |
| `partitions` | – | ⚠️ **現状は使えません**。`Unionx.fs.partitions()` は `TypeError: api(...)[name].apply is not a function` で失敗します（`sysAPI.partitions` が関数ではなくオブジェクトのため。実機確認）。`sysAPI.partitions.list()` などを直接使ってください（§8.4） |
| `rm(path, {recursive}?)` | `true` | 内部で `rm -rf`（recursive）/ `rm -f` を実行。失敗は `ECMD` |
| `cp(src, dst, {recursive}?)` | `true` | 内部で `cp [-r]` を実行 |
| `mv(src, dst)` | `true` | 内部で `mv` を実行 |
| `flush()` | `undefined` | VFS を IndexedDB に書き戻す |

> 失敗時のエラーは `UnionxError`（`code`: `ENOENT` など）です（`Unionx.fs.readText('/nonexistent')` → `code:'ENOENT'` を確認済み）。
> 実効 cred は sysAPI と同じ規則（§3.3）。既定では root で、`/home/user` などへの書き込みも通ります。

### 2.3 アップロード / ダウンロード

```ts
Unionx.upload(files, dest = '/tmp', opts?: {mode?: number /* 既定 0o644 */}): Promise<Array<{name, path, size}>>
Unionx.pickUpload(dest?, opts?: {multiple?: boolean, accept?: string, mode?}): Promise<Array<{name, path, size}>>
Unionx.download(path): Promise<Blob>               // type は application/octet-stream
Unionx.saveAs(path, filename?): Promise<true>      // ブラウザのダウンロードを開始（DOM 必須）
```

- `files`: `File` / `FileList` / `File[]` / `{name, data}[]`（`data` は string / Uint8Array / ArrayBuffer / Blob / JSON化できるオブジェクト）。`dest` は無ければ再帰作成されます。
- ファイル名は最後のパス要素だけが使われ、`.` `..` は `EINVAL`。ファイルが0件なら `EINVAL`（`no files`）。
- `pickUpload` はファイル選択ダイアログを開くので **ユーザー操作イベントの中で**呼びます。DOM が無いと `ENOTSUP`。選択なしは `[]`。

```js
await Unionx.upload([{ name: 'x.txt', data: 'abc' }], '/tmp/up');   // [{name:'x.txt', path:'/tmp/up/x.txt', size:3}]
const blob = await Unionx.download('/tmp/up/x.txt');                 // blob.size === 3
```

### 2.4 システム・停止

| メソッド | 説明 |
|---|---|
| `Unionx.info()` | `sysAPI.getSystemInfo()`（§8.1）。`hostname` は既定で `unionx`、`osRelease.NAME` は `Unionx` |
| `Unionx.shutdown()` | `OS.boot.poweroff()`。headless では `boot:halt` を発行して戻る（§9.2） |

### 2.5 パッケージ `Unionx.pkg`

`/bin/pkg`（§12.4）の JS ラッパーです。

| メソッド | 戻り値 | 説明 |
|---|---|---|
| `install(src, opts?)` | `string`（コマンド出力） | `src`: URL / VFS パス / Blob / Uint8Array / **JSON（.wpk マニフェストのオブジェクトまたは `{` で始まる文字列）**。インラインのデータは `/tmp` に一時ファイルとして書き、インストール後に削除。`opts: {force, noVerify, sha256}`。失敗は `err.code === 'EPKG'`（`err.result` あり） |
| `remove(name, {force}?)` | `string` | `pkg remove` |
| `list()` | `Array<pkgInfo>` | `/var/lib/pkg/installed.json` を読み、名前順に返す（DB が無ければ `[]`） |
| `info(name)` | `pkgInfo \| null` | |
| `update(url?)` | `string` | `pkg update [url]` |

`pkgInfo`: `{name, version, description, type, depends, entry, sha256, files[], installedAt}`

```js
await Unionx.pkg.install({
  name: 'demo', version: '1.0.0',
  files: [{ path: '/usr/local/bin/demo', mode: '0755', content: '#!/bin/js\nctx.stdout.write("demo\\n");' }]
});   // 'Installed demo 1.0.0 (1 files)'
(await Unionx.exec('demo')).stdout;   // 'demo\n'
await Unionx.pkg.list();              // [{name:'demo', version:'1.0.0', ..., files:['/usr/local/bin/demo']}]
```

> `pkg update` は `/etc/wpk.conf` に `repo_url` が無いと「local database OK」と表示するだけです（既定の `wpk.conf` には `REPO_DIR` / `DB_FILE` / `CACHE_DIR` / `AUTO_DEPS` / `VERIFY_HASH` のみ）。

### 2.6 sysAPI との対応

| Unionx | sysAPI |
|---|---|
| `Unionx.exec` | `sysAPI.execCommand`（＋ `ok`） |
| `Unionx.spawn` / `commands` / `registerCommand` | `sysAPI.spawn` / `listCommands` / `registerCommand` |
| `Unionx.fs.*` | `sysAPI.readFile` ほか（`rm` / `cp` / `mv` はコマンド経由） |
| `Unionx.info` | `sysAPI.getSystemInfo` |

ユーザー認証・プロセス・環境変数・ストレージ・イベント購読などファサードが無い機能は、`sysAPI.*`（`Unionx.api.*` と同一オブジェクト）をそのまま使います。ただし sysAPI を直接呼ぶ場合は起動完了を待ってください（§1.3）。

---

## 3. 共通仕様

### 3.1 戻り値
sysAPI のメソッドは **すべて Promise** を返します。失敗時は reject されます（同期 throw はありません）。

### 3.2 エラーオブジェクト
`OS.util.err(code, msg, path)` で生成される `UnionxError` です。

```js
{ name: 'UnionxError', code: 'ENOENT', errno: 2, message: 'No such file or directory: /x', syscallMsg: '...', path: '/x' }
```

| code | errno | 意味 |
|---|---|---|
| EPERM | 1 | Operation not permitted |
| ENOENT | 2 | No such file or directory |
| ESRCH | 3 | No such process |
| EINTR | 4 | Interrupted system call |
| EIO | 5 | Input/output error |
| ENXIO | 6 | No such device or address |
| EBADF | 9 | Bad file descriptor |
| ECHILD | 10 | No child processes |
| EAGAIN | 11 | Resource temporarily unavailable |
| ENOMEM | 12 | Cannot allocate memory |
| EACCES | 13 | Permission denied |
| EBUSY | 16 | Device or resource busy |
| EEXIST | 17 | File exists |
| EXDEV | 18 | Invalid cross-device link |
| ENODEV | 19 | No such device |
| ENOTDIR | 20 | Not a directory |
| EISDIR | 21 | Is a directory |
| EINVAL | 22 | Invalid argument |
| ENOSPC | 28 | No space left on device |
| EROFS | 30 | Read-only file system |
| ENOTEMPTY | 39 | Directory not empty |
| ELOOP | 40 | Too many levels of symbolic links |
| ENOTSUP | 95 | Operation not supported |

postMessage 経由では `{ code, message, path }` に変換されて返ります。

### 3.3 cred（資格情報）
権限チェックの主体です。ほとんどのメソッドは `opts.cred` で上書きできます。

```ts
type Cred = {
  uid: number; gid: number; groups: number[];
  euid: number; egid: number; umask: number;   // 既定 umask = 0o022
};
```

実効 cred の決定順序:

1. `opts.cred`（指定時）
2. `OS.users.current()`（実装されていれば）
3. セッション cred（`login` イベント、または `users.authenticate(..., {setSession:true})` で設定）
4. **フォールバック: root 相当（uid 0）**

> ⚠️ ログイン前（セッション未確立）の sysAPI は root として動作します。**UnionX は既定の headless 起動でもログイン画面を通らないため、`Unionx.exec` / `sysAPI.*` は最初から root 相当です**（実機確認: `getCurrentUser()` → `{uid:0, name:"root", home:"/root"}`、cwd は `/root`）。詳細は [§15](#15-注意事項制限)。

### 3.4 パス解決
相対パスは **sysAPI のセッション cwd**（`getCwd()` / `setCwd()`）を基準に解決されます。`cd` コマンドを `execCommand` で実行してもセッション cwd は変わりません。

### 3.5 永続化
書き込み系メソッド（`writeFile` / `mkdir` / `chmod` など）は成功後に `OS.vfs.flush()` を待ってから resolve します。

---

## 4. コマンド実行 API

### `sysAPI.execCommand(cmd, opts?)`
シェル（`OS.sh.exec`）でコマンド行を実行し、完了を待って出力を返します。

```ts
execCommand(cmd: string, opts?: {
  cred?: Cred;
  env?: Record<string, string|null>;   // null で変数を削除
  cwd?: string;                         // 既定: セッション cwd
  stdin?: string | Uint8Array | ArrayBuffer | Reader;
  isTTY?: boolean;                      // stdout/stderr の isTTY 値
  signal?: AbortSignal;
}): Promise<{ stdout: string; stderr: string; code: number }>
```

- パイプ・リダイレクト・変数展開など POSIX sh 互換構文が使えます。
- 完了時に bus イベント `command`（`{cmd, code, uid, cwd}`）を発行します。

### `sysAPI.spawn(cmd, opts?)`
ストリームで出力を受け取れる非同期実行。`opts` は `execCommand` と同じ（加えて `name` でプロセス名指定）。

```ts
spawn(cmd: string, opts?): Promise<{
  pid: number;                 // カーネルのプロセス表に登録された pid
  stdout: ChunkStream;
  stderr: ChunkStream;
  stdin: { write(data), end(), close() };
  wait(): Promise<number>;     // 終了コード
  kill(sig?: string): boolean; // 既定 'SIGTERM'
}>
```

`ChunkStream`:

| メンバ | 説明 |
|---|---|
| `onData(cb)` / `on(cb)` | `cb(text, bytes)` を購読。戻り値は解除関数 |
| `getText()` / `getBytes()` | これまでに受信した全データ |
| `text()` / `readAll()` | Promise 版 |
| `isEnded()` | ストリーム終了済みか |

### `sysAPI.registerCommand(path, source, opts?)`
実行可能ファイルをVFSに書き込んでコマンド登録します。

```ts
registerCommand(path: string, source: string | Uint8Array,
                opts?: { mode?: number | string /* 既定 0o755 */, cred?: Cred }): Promise<string /* 絶対パス */>
```

- `source` は `#!/bin/js` で始まるJS、または `#!/bin/sh` のシェルスクリプト（§12）。
- root で登録した文字列ソースは `OS.defs` にも追加され、ファイル定義として保持されます。

### `sysAPI.listCommands(opts?)`
`PATH` 上の実行可能ファイルを列挙します。

```ts
listCommands(opts?: { env?: object; cred?: Cred }):
  Promise<Array<{ name: string; path: string; mode: number; uid: number; gid: number; size: number }>>  // name 昇順
```

### `sysAPI.bindElementToCommand(el, cmd, opts?)`
DOM要素のイベントにコマンド実行を結びつけます。

```ts
bindElementToCommand(el: Element, cmd: string, opts?: {
  event?: string;            // 既定: <form> は 'submit'、それ以外は 'click'
  inputSelector?: string;    // 値を stdin に渡す入力要素
  outputSelector?: string;   // 結果(stdout + stderr)を textContent に出す要素
  cwd?, env?, cred?,
  onResult?(res), onError?(err)
}): Promise<() => void>      // 解除関数
```

---

## 5. 端末（TTY）API

> **headless（既定）では画面がありません。** 端末 API は呼び出せますが、書き込んだ内容を表示する先はありません。コマンドの出力は `Unionx.exec` / `Unionx.spawn`（§2）で受け取ってください。`sysAPI.sendInput` は `true` を返しますが、対話シェルが動いているのは `data-mode="tty"` で起動したときだけです。

### `sysAPI.getTerminal()`
アクティブ仮想端末（VT）オブジェクトを返します（`OS.tty` 未初期化なら `null`）。VT オブジェクトのメソッド:

| メソッド | 説明 |
|---|---|
| `write(s)` | 端末へ出力（ANSIエスケープ可） |
| `onData(cb)` | 端末入力を購読 |
| `setRaw(b)` / `isRaw()` | rawモード切替／取得 |
| `setEcho(b)` | エコー切替 |
| `altScreen(on)` | 代替画面の切替 |
| `size()` | `{cols, rows}` |
| `clear()` / `reset()` / `focus()` | クリア／リセット／フォーカス |

### `sysAPI.attachOutput(cb)`
端末出力を横取りします。`cb(text: string)`。戻り値 `Promise<detach: () => void>`。
（VT の `write` をフックし、bus の `tty:output` も購読します。）

### `sysAPI.sendInput(str)`
アクティブ端末へ入力を送ります。`Promise<true>`。
VTに `injectInput` があればそれを、なければ bus `tty:input` を、最後に `write` を使います。どれも使えなければ `ENOTSUP`。

---

## 6. ファイルシステム API

全メソッドは実効 cred で **パーミッションチェック** されます（`OS.vfs.as(cred)` 経由）。`opts.cred` で上書き可。

| メソッド | 戻り値 | 説明 |
|---|---|---|
| `readFile(path, opts?)` | `Uint8Array` \| `string` | `opts` が `'utf8'`/`'utf-8'`/`'text'`（文字列または `{encoding}`）なら文字列 |
| `writeFile(path, data, opts?)` | `number`（バイト数） | `opts: {mode, flag, append, cred}`。`data` は string / Uint8Array / ArrayBuffer |
| `appendFile(path, data, opts?)` | `number` | 追記 |
| `deleteFile(path, opts?)` | `true` | ディレクトリは `{recursive:true}` で再帰削除、なければ `rmdir` |
| `exists(path, opts?)` | `boolean` | |
| `stat(path, opts?)` | stat オブジェクト | `{nofollow:true}` で `lstat` |
| `readdir(path?, opts?)` | `Array<{name, ...}>` | 省略時は `.` |
| `mkdir(path, opts?)` | `string`（絶対パス） | `{recursive, mode}` |
| `symlink(target, path, opts?)` | `string`（絶対パス） | |
| `chmod(path, mode, opts?)` | `true` | `mode` は数値または8進文字列（`'755'`）。範囲 `0〜0o7777` |
| `chown(path, uid, gid, opts?)` | `true` | |
| `watchFile(path, cb, opts?)` | `fs.watch` の戻り値 | VFS が `watch` 非対応なら `ENOTSUP` |
| `onFsChange(cb, opts?)` | `() => void`（全解除） | `cb({event, path})`。bus `vfs:change` も購読 |

`stat` の主なフィールド: `type`（`'f'` ファイル / `'d'` ディレクトリ / `'l'` シンボリックリンク 等）、`mode`、`uid`、`gid`、`size`、`ino`、`atime`、`mtime`、`ctime`。

### マウント構成
`OS.vfs.mounts()` / `getSystemInfo().mounts` で確認できます。`/proc`、`/dev`、`/etc` などの標準ツリーは `OS.defs` により起動時に生成されます。

---

## 7. ストレージ（KV）API

`sysAPI.storage` は IndexedDB（DB名 `unionx_api_storage`、ストア `kv`）を使うキー・バリュー保存です。値は structured clone 可能なものなら何でも保存できます。

> UnixOS 版の DB 名は `unixos_api_storage` で、**UnionX は自動では読み込みません**。移行手順は [§16.5](#16-unixos-との互換性) を参照してください。

```ts
storage.get(key, opts?)            // Promise<any | undefined>
storage.set(key, value, opts?)     // Promise<true>
storage.remove(key, opts?)         // Promise<true>
storage.keys(opts?)                // Promise<string[]>
storage.clear(opts?)               // Promise<true>  ※そのスコープのみ
storage.forPackage(pkgName)        // 同じAPIを持つ「パッケージ固定」ハンドル
```

### スコープ
`opts` に `pkg` / `package` / `scope` のいずれかを指定してスコープを選びます。

| 指定 | 実際のスコープ | 権限 |
|---|---|---|
| 省略（非root） | `user:<自分のuid>` | 本人のみ |
| 省略（root） | `system` | root |
| `'system'` | `system` | **root のみ**（それ以外は `EACCES`） |
| `'user:<uid>'` | `user:<uid>` | 本人のみ（root は他人も可） |
| `'<名前>'`（`[a-zA-Z0-9._-]+`） | `pkg:<名前>` | 誰でも可（`forPackage` 固定時は他パッケージ不可） |
| 不正な名前 | – | `EINVAL` |

`forPackage('myapp')` が返すハンドルは常に `pkg:myapp` に固定され、他スコープへのアクセスは root 以外 `EACCES` になります。パッケージごとに分離して保存したい場合に使います。

---

## 8. システム・ユーザー・プロセス・パーティション API

### 8.1 システム情報・環境

| メソッド | 戻り値 |
|---|---|
| `getSystemInfo()` | `{hostname, kernelVersion, osRelease, uptimeSec, processCount, mounts, filesystems, userAgent, booted}`（`/etc/hostname`・`/proc/version`・`/etc/os-release`・`/proc/uptime` 等から実読込） |
| `getEnv(key?)` | キー省略で全環境変数のコピー、指定でその値 |
| `setEnv(key, value)` | `value` が `null`/`undefined` なら削除。`key` に `=` を含む／空は `EINVAL` |
| `getCurrentUser(opts?)` | `{uid, gid, euid, egid, groups, umask, name, home, shell, isRoot}` |
| `getCwd()` | セッション cwd |
| `setCwd(path, opts?)` | 絶対パスを返す。ディレクトリでない場合 `ENOTDIR`、x 権限がなければ `EACCES`。`PWD` も更新 |

セッション環境変数の初期値: `PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin`、`HOME=/root`、`USER=root`、`LOGNAME=root`、`SHELL=/bin/sh`、`TERM=xterm-256color`、`LANG=C.UTF-8`。

### 8.2 ユーザー管理 `sysAPI.users`

| メソッド | 説明 |
|---|---|
| `list(opts?)` | `[{name, uid, gid, gecos, home, shell}]`。**パスワードハッシュは返りません**。`{includeShadow:true}` は root のみ許可（非rootは `EACCES`） |
| `groups()` | `[{name, gid, members}]` |
| `authenticate(name, password, opts?)` | 認証成功で cred、失敗で `null`。`{setSession:true}` で sysAPI のセッションに反映（cwd/HOME/USER/LOGNAME/SHELL 更新、bus `login` 発行） |

### 8.3 プロセス管理

| メソッド | 説明 |
|---|---|
| `getProcesses(opts?)` | `[{pid, ppid, name, state, uid, startTime, cmdline?}]`。`cmdline` は root または所有者のみ |
| `killProcess(pid, sig?, opts?)` | 既定 `'SIGTERM'`。root 以外は自分のプロセスのみ（他人は `EACCES`、存在しなければ `ENOENT`） |

### 8.4 パーティション `sysAPI.partitions`
`OS.blk` 経由。**`list` 以外は root 限定**（それ以外は `EACCES`）。変更時は bus `partition:change`（`{action, ...}`）を発行します。

| メソッド | 説明 |
|---|---|
| `list()` | `[{disk, table}, ..., {mounts}]` |
| `create(disk, opts)` | パーティション作成（`OS.blk.createPartition`） |
| `remove(disk, partId, opts?)` | パーティション削除 |
| `format(dev, type='ext4', opts?)` | mkfs |
| `mount(dev, target, opts?)` | マウント |
| `umount(target, opts?)` | アンマウント |

---

## 9. イベント API

### 9.1 sysAPI のイベントバス操作

```ts
sysAPI.on(name, cb)        // Promise<() => void>  解除関数を返す
sysAPI.off(name, cb)       // Promise<true>
sysAPI.emit(name, payload) // Promise<true>
```

### 9.2 ブリッジされるイベント
次のイベントは `OS.bus` と DOM の `document` カスタムイベント **`unionx:<name>`** の双方向で連動します（`detail` に payload）。

> `document` が存在しない環境（Web Worker・Node）では DOM ブリッジは張られません。その場合も `sysAPI.on(name, cb)` / `Unionx.bus.on(name, cb)` は使えます（実機確認済み）。

| イベント | payload の例 | 発生タイミング |
|---|---|---|
| `boot` | – | 起動 |
| `login` | `{user, uid, cred}` | ログイン／`authenticate({setSession})` |
| `logout` | – | ログアウト（セッション cred をクリアし cwd を `/root` に戻す） |
| `command` | `{cmd, code, uid, cwd}` | `execCommand` 完了時 |
| `package` | – | パッケージ操作 |
| `partition:change` | `{action: 'create'\|'remove'\|'format'\|'mount'\|'umount', ...}` | パーティション操作 |
| `resize` | `{width, height}` | ウィンドウリサイズ |
| `vfs:change` | `{event, path}` | ファイル変更通知 |
| `gui:open` | `{id, kind, title?/type?}` | GUI要素の生成 |
| `gui:close` | `{id, kind, type?}` | GUI要素の破棄 |
| `error` | – | エラー通知 |

その他、内部で使われる bus イベント: `tty:output`、`tty:input`、`sysctl:change`。

**UnionX で追加された bus イベント**（DOM には橋渡しされません。`sysAPI.on` / `Unionx.bus.on` で購読）:

| イベント | payload | 発生タイミング |
|---|---|---|
| `boot:done` | `{headless: boolean}` | 起動処理の完了（`Unionx.ready` が解決する直前） |
| `boot:halt` | `{mode}`（下記） | headless で停止処理（`Unionx.shutdown()`、`poweroff` / `halt` / `shutdown -h now` コマンド）が行われたとき。tty モードのような「キーを押すと再起動」の待機はありません |

`boot:halt` の `mode` は呼び出し元で形が違います（実機確認）: `Unionx.shutdown()` では文字列 `'poweroff'`、`poweroff` / `halt` / `shutdown` コマンド経由では `{mode:'poweroff', force:false, noSync:false}` のようなオブジェクト（`shutdown` は `{mode, message}`）です。受け取る側では両方を扱ってください。

```js
document.addEventListener('unionx:login', e => console.log('logged in', e.detail.user));
```

### 9.3 `OS.bus`

| メソッド | 説明 |
|---|---|
| `on(name, cb)` | 購読。解除関数を返す |
| `once(name, cb)` | 1回だけ購読 |
| `off(name, cb)` | 解除 |
| `emit(name, payload)` | 発行（リスナー例外は握りつぶされ、他のリスナーに影響しません） |

---

## 10. GUI API（window / dialog / toast）

`OS.gui` は **遅延初期化**です。最初の呼び出しまで DOM・`<style>` を一切生成せず、要素がなくなると自動でレイヤーを撤去します。デザインはモノクロ・角丸なしの等幅フォントです。

> GUI API は sysAPI には含まれないため、postMessage からは呼べません。同一ページの JS から `window.Unionx.gui` で利用します。
>
> **DOM が必要です。** ブラウザのメインスレッドなら headless 起動（既定）のままでも使えます（jsdom 上で `createWindow` / `listWindows` を確認）。Web Worker や Node など `document` がない環境では `ENOTSUP`（`DOM is unavailable for OS.gui`）で reject／throw されます。tty 用の全画面 CSS は GUI には使われません（tty モードのときだけ注入されます）。

### 10.1 ポリシー（`/etc/wpk.conf`）
呼び出しのたびに `/etc/wpk.conf` を読み直して許可判定します。

| キー | 意味 |
|---|---|
| `gui_allow`（別名 `gui_policy` / `gui_enabled`） | 未指定 = **全許可**。`true/yes/on/1/all/*/allow/enabled` = 許可、`false/no/off/0/none/deny/disabled` = 拒否。それ以外はカンマ/空白区切りの許可リスト（操作名・`pkg:<名前>`・パッケージ名・`*`・`all`・`opts.mode` の値） |
| `gui_deny` | 拒否リスト。**allow より優先**。`*`/`all`・操作名・`pkg:<名前>`・パッケージ名 |

操作名: `window` / `layer`（split・overlay） / `toast` / `dialog` / `alert` / `confirm` / `prompt`。比較は大文字小文字を区別しません。
パッケージ単位で判定したい場合は各メソッドの `opts` に `pkg`（または `package` / `caller`）を渡します。拒否時は `EPERM`。

### 10.2 `OS.gui` メソッド一覧

| メソッド | 戻り値 | 説明 |
|---|---|---|
| `isAllowed(op, opts?)` | `boolean` | ポリシー判定のみ |
| `hasLayer()` | `boolean` | GUIレイヤーが存在するか |
| `listWindows()` | `Array<{id, title, x, y, w, h, minimized, maximized}>` | 重なり順（最前面が末尾） |
| `createWindow(opts?)` | ウィンドウハンドル | §10.3 |
| `closeWindow(id)` | `boolean` | ポリシーチェックなし |
| `focusWindow(id)` | `boolean` | |
| `moveWindow(id, x, y)` | `boolean` | 画面内にクランプ |
| `resizeWindow(id, w, h)` | `boolean` | 最小 160×90 |
| `mountToLayer(content, opts?)` | マウントハンドル | §10.4 |
| `createToast(message, opts?)` | `{id, el, close}` | §10.5 |
| `createDialog(typeOrOpts, optsOrMsg?)` | `Promise<...>` | §10.6 |

### 10.3 `createWindow(opts)`

```ts
createWindow(opts?: {
  title?: string;                       // 既定: ウィンドウID
  x?: number; y?: number;               // 既定: 段付き配置 (40+22k, 36+22k)
  w?: number; h?: number;               // 既定: min(480, 画面幅-40) × min(320, 画面高-60)
  minimizable?: boolean;                // 既定 true（以下も同様に !== false で有効）
  maximizable?: boolean;
  closable?: boolean;
  resizable?: boolean;
  pkg?: string;                         // ポリシー判定用
}): WindowHandle
```

タイトルバーのドラッグで移動、右下のグリップでリサイズ、ボタン `_`（最小化）/ `+`（最大化）/ `x`（閉じる）。タッチ操作にも対応します。

`WindowHandle`:

| メンバ | 説明 |
|---|---|
| `id` | `'win-N'` |
| `el` | **本文領域の DOM 要素**。ここに自由に要素を追加する |
| `close()` | 閉じる |
| `focus()` / `move(x,y)` / `resize(w,h)` | 前面化／移動／サイズ変更（ポリシー再チェックあり） |
| `setTitle(t)` | タイトル変更 |
| `minimize()` / `maximize()` / `restore()` | 状態変更 |
| `on(event, cb)` | イベント購読。解除関数を返す |

ウィンドウイベント:

| event | payload |
|---|---|
| `focus` | `{id, zIndex}` |
| `blur` | `{id}` |
| `move` | `{id, x, y}` |
| `resize` | `{id, w, h}` |
| `minimize` / `maximize` / `restore` | `{id}` |
| `title` | `{id, title}` |
| `close` | `{id}` |

### 10.4 `mountToLayer(content, opts)`
`content` は **HTML文字列 / DOM Node / その他（`textContent` 扱い）**。

```ts
mountToLayer(content, opts?: {
  mode?: 'window' | 'split' | 'overlay';   // 既定 'window'。他の値はoverlay扱い
  position?: 'right' | 'bottom';           // split のみ。既定 'right'（幅45vw／高さ40vh）
  title?: string; closable?: boolean; zIndex?: number;
  // mode:'window' のときは createWindow の opts も有効
}): { id: string; mode: string; el: HTMLElement; close(): boolean; window?: WindowHandle }
```

- `window`: 通常ウィンドウ（`window` 操作の許可が必要）
- `split`: 画面右または下に固定された分割パネル
- `overlay`: 全画面の半透明オーバーレイ
（`split` / `overlay` は `layer` 操作の許可が必要。ID は `'mnt-N'`。）

### 10.5 `createToast(message, opts)`

```ts
createToast(message: string, opts?: {
  type?: 'error' | 'warn' | 'ok';   // 枠線色が変わる
  title?: string;                    // "[title] message" 形式で表示
  duration?: number;                 // ms。既定 3500、0 以下で自動消去しない
}): { id: string; el: HTMLElement; close(): boolean }
```

画面右下にスタック表示されます。

### 10.6 `createDialog(type | opts, opts | message)`

```ts
createDialog('alert' | 'confirm' | 'prompt', message | opts)
createDialog({ type, message, title, okText, cancelText, inputType, defaultValue, placeholder })
```

| type | resolve する値 |
|---|---|
| `alert` | `undefined` |
| `confirm` | `true`（OK）／`false`（キャンセル・Esc） |
| `prompt` | 入力文字列（OK・Enter）／`null`（キャンセル・Esc） |

- モーダル。重ねて開くと z-index が加算され、**Esc で最前面のダイアログのみ**キャンセルされます。
- 不正な `type` は `EINVAL`、ポリシー拒否は `EPERM` で reject。
- `message` は `textContent` で挿入されるためHTMLは解釈されません。

> 一方、`createWindow` / `mountToLayer` に **HTML文字列** を渡すと `innerHTML` で挿入されます。信頼できない文字列を渡さないでください。

---

## 11. postMessage API と `/etc/wpk.conf`

iframe や別ウィンドウから `sysAPI` を呼び出せます。**ポリシーに許可されたオリジン・メソッドのみ**実行されます。

### 11.1 リクエスト／レスポンス

```js
// 呼び出し側 → UnionX ページ（type は `unionx:call`。`unixos:call` は無視され、応答もありません）
target.postMessage({
  type: 'unionx:call',
  id: 'req-1',                       // 任意の相関ID
  method: 'readFile',                // sysAPI のメソッド名（'users.list' のようにドット区切り可）
  args: ['/etc/hostname', 'utf8']    // 配列（配列以外は1要素配列として扱う）
}, targetOrigin);

// UnionX → 呼び出し側
{ type: 'unionx:result', id: 'req-1', ok: true,  value: '...' }
{ type: 'unionx:result', id: 'req-1', ok: false, error: { code: 'EPERM', message: '...', path: undefined } }
```

- 返信は `ev.source` へ、`ev.origin` 宛に送られます（origin が `'null'` の場合のみ `'*'`）。
- 値は **構造化クローン安全な形に変換**されます: `Uint8Array` → 数値配列、`Error` → `{code, message, path}`、関数・シンボルは除外、ネストは深さ8まで。
- メソッド探索は `OS.api` 自身のプロパティのみ（`__proto__` / `constructor` / `prototype` は拒否）。**関数でないもの、存在しないものは `ENOENT`**。

### 11.2 ポリシーのキー

| キー（別名） | 既定値 | 説明 |
|---|---|---|
| `allowed_origins`（`allow_origins` / `postmessage_origins` / `origins`） | 同一オリジンのみ | 許可オリジン。`*` で全許可、`null` で opaque origin を許可 |
| `allowed_methods`（`allow_methods` / `postmessage_methods` / `methods`） | 下記の既定リスト | 許可メソッド。`*` で全許可 |
| `gui_allow` / `gui_deny` | §10.1 | GUI API 用 |

**既定で許可されるメソッド**（読み取り系中心。書き込み・削除・kill・パーティション操作は含まれません）:

```
getSystemInfo, getCurrentUser, getCwd, getEnv,
readFile, exists, stat, readdir, listCommands,
getProcesses, execCommand, users.list, users.groups,
partitions.list
```

> ⚠️ 既定リストに `execCommand` が含まれます。許可オリジンから任意のシェルコマンドを実行できる点に注意してください。厳格にしたい場合は `allowed_methods` を明示してください。

### 11.3 設定ファイル形式
`key=value` / `key: value` 形式（`#` コメント、`[section]` 行は無視）または JSON オブジェクトのどちらでも書けます。リストはカンマまたは空白区切りです。**リクエストごとにファイルを読み直す**ので、再起動なしで反映されます。

```ini
# /etc/wpk.conf
allowed_origins=https://example.com https://app.example.com
allowed_methods=getSystemInfo,readFile,readdir,storage.get
gui_allow=window toast dialog
gui_deny=pkg:untrusted
```

```json
{
  "allowed_origins": ["https://example.com"],
  "allowed_methods": ["getSystemInfo", "readFile"],
  "gui_allow": false
}
```

既定ファイルには `REPO_DIR` / `DB_FILE` / `CACHE_DIR` / `AUTO_DEPS` / `VERIFY_HASH`（パッケージマネージャ設定）のみが書かれており、上記キーを追記するまでは既定値が使われます。

---

## 12. コマンドの自作（`#!/bin/js`）

実行可能ファイルの1行目が `#!/bin/js`（または `#!/usr/bin/env js`）の場合、残りの本文が `AsyncFunction('ctx', body)` として実行されます。`#!/bin/sh` は組み込みシェルが解釈し、その他のシバンは指定のインタプリタコマンドを呼びます。

### 12.1 `ctx` オブジェクト

| プロパティ | 説明 |
|---|---|
| `ctx.argv` | `[コマンド名, ...引数]` |
| `ctx.env` | 環境変数オブジェクト |
| `ctx.cwd` | カレントディレクトリ |
| `ctx.cred` | 実行時の cred（SUID/SGID 反映後） |
| `ctx.stdin` | `read(n)` / `readLine()` / `readAll()` / `isTTY` |
| `ctx.stdout` / `ctx.stderr` | `write(stringまたはbytes)` / `isTTY` |
| `ctx.fs` | `OS.vfs.as(ctx.cred)` — 権限チェック付きの同期VFS |
| `ctx.os` | `window.Unionx` |
| `ctx.tty` | 接続中のTTY |
| `ctx.signal` | `AbortSignal`（Ctrl-C などで abort） |
| `ctx.proc` | カーネルのプロセスオブジェクト |
| `ctx.spawn(cmdline, opts?)` | 子コマンド実行。`Promise<exitCode>` |

### 12.2 終了コード
`return` した数値が終了コード（`& 255`）。`return` なしは 0。例外は stderr にメッセージを出して 1、abort は 130。
シェルの規約により **127**＝コマンドが見つからない、**126**＝実行権限なし／ディレクトリ／`noexec` マウント。

### 12.3 例

```js
await sysAPI.registerCommand('/usr/local/bin/hello', `#!/bin/js
const name = ctx.argv[1] || 'world';
ctx.stdout.write('Hello, ' + name + '!\\n');
const st = ctx.fs.stat('/etc/hostname');
ctx.stdout.write('size=' + st.size + '\\n');
return 0;
`);
const r = await Unionx.exec('hello UnionX');   // sysAPI.execCommand と同じ（r.ok が付く）
// r = { stdout: 'Hello, UnionX!\nsize=...\n', stderr: '', code: 0, ok: true }
```

### 12.4 パッケージ（`pkg`）
`.wpk`（JSON、または `manifest.json` / `wpk.json` / `package.json` を含むZIP）をインストールするパッケージマネージャが同梱されています。JS からは `Unionx.pkg.*`（§2.5）でも操作できます。

```
pkg install <path|url> [--force] [--no-verify] [--sha256 HEX]
```

インストール状態は `DB_FILE`（既定 `/var/lib/pkg/installed.json`）に保存され、リモート取得などは `/etc/wpk.conf` で制御されます。

---

## 13. 低水準 `OS.*` API

ライブラリ的に使える内部APIです。sysAPI より自由度が高い反面、権限チェックは呼び出し側の責任になります（`OS.vfs` 直接呼び出しは root として動作）。

### 13.1 `OS.util`
`ERRNO`、`err(code, msg, path)`、`path.{normalize, join, resolve(cwd, ...), dirname, basename, extname, isAbsolute}`、`encodeUtf8`、`decodeUtf8`、`toBytes`、`concatBytes`、`now()`（ms）、`nowSec()`、`formatDate`、`sprintf` / `printf`、`formatMode`、`parseMode`、`ansi`（ANSI色ヘルパ）

### 13.2 `OS.vfs`（同期VFS）
`OS.vfs` 自体が **root 視点**のビューで、`OS.vfs.as(cred)` で指定ユーザー視点のビューを作ります。全て同期呼び出しで、失敗時は `UnionxError` を throw します。

| 分類 | メソッド |
|---|---|
| 参照 | `stat` `lstat` `readFile` `readText` `readdir` `readlink` `exists` `access(path, mode)` `realpath` `statfs` |
| 更新 | `writeFile(path, data, opts)` `appendFile` `mkdir(path, opts)` `rmdir` `unlink` `rename` `symlink` `link` `truncate` `utimes` `chmod` `chown` `mknod(path, type, opts)` |
| マウント | `mount(target, fs, opts)` `umount(target)` `mounts()` |
| 監視 | `watch(path, cb)` |
| 補助 | `resolve(cwd, path)` `registerDevice` `flush()`（Promise。全マウントを書き戻し）`FS`（FSクラス） |

### 13.3 `OS.defs`（ファイル定義レジストリ）
起動時に VFS へ展開される初期ファイル（`/etc/*`、コマンド本体など）の登録表です。

```js
OS.defs.add('/usr/local/bin/foo', { type: 'file', mode: '0755', uid: 0, gid: 0, content: '#!/bin/js\n...' });
OS.defs.get(path) / remove(path) / list()
OS.defs.installAll(fs, { overwrite })
```

### 13.4 `OS.kernel`

| メンバ | 説明 |
|---|---|
| `bootTime` / `uptime()` | 起動時刻（ms）／稼働秒 |
| `sysctl.{get, set, all, list, loadConf(path)}` | カーネルパラメータ（`set` で bus `sysctl:change`）。`loadConf` の既定は `/etc/sysctl.conf` |
| `proc.spawn(opts)` | `{name, ppid, cred, tty, cwd, env, cmdline}` でプロセス生成 |
| `proc.list()` / `get(pid)` | 一覧／取得 |
| `proc.kill(pid, sig)` / `reap` / `wait` | シグナル送信・回収・待機 |
| `proc.currentPid()` / `setCurrentPid(pid)` | 現在のpid |
| `proc.generators` | `/proc` 生成関数群 |
| `selftest()` / `selftest2()` | 自己診断 |

### 13.5 `OS.users`
`load` / `reload`、`hash(pw, salt, iter)`、`listUsers()`、`listGroups()`、`getUser(nameOrUid)`、`getGroup(nameOrGid)`、`credForUser(nameOrUid)`、`authenticate(name, pw)`（Promise）、`addUser(opts)`（Promise。`{name, uid?, gid?, system?, ...}`）、`delUser(name, opts)`、`modUser(name, changes)`、`setPassword(name, pw)`、`addGroup(opts)`、`delGroup(name)`、`modGroup(name, changes)`

データは `/etc/passwd` `/etc/shadow` `/etc/group` `/etc/gshadow` が実体です。パスワードはソルト付きSHA-256の反復ハッシュで保存されます。

### 13.6 `OS.perm`
`R_OK` `W_OK` `X_OK` `F_OK`、`S_ISUID` `S_ISGID` `S_ISVTX`、`ROOT_CRED`、`normalizeCred(c)`、`isRoot(c)`、`inGroup(c, gid)`、`check(stat, cred, mode)`、`canTraverse`、`canRemove`、`applyUmask`、`newInodeOwner`、`canChmod`、`canChown`

### 13.7 `OS.crypto`
`randomBytes(n)`、`randomHex(n)`、`uuidv4()`、`sha256(data)`（Promise）、`sha256Hex(data)`（Promise）、`hashPassword(pw, salt, iter)`、`verifyPassword`、`crc32(bytes)`

### 13.8 `OS.klog`（カーネルログ）
`OS.klog(level, msg)` — レベル: `emerg(0) alert crit err warn notice info(6) debug(7)`。
`klog.entries(opts)`、`klog.dmesg(opts)`、`klog.clear()`、`klog.syslog(facility, level, tag, msg)`、`klog.auth(msg)`（auth.log）、`klog.wtmp(rec)`

### 13.9 `OS.idb`（IndexedDB ラッパ）
`DEFAULT_DB`、`open`、`ensureStore`、`deleteStore`、`listStores`、`transaction`、`get`、`put`、`delete`、`getAll`、`getAllKeys`、`clear`、`createPartitionStore`、`deletePartitionStore`
（VFSの永続層・パーティション用ストアに使用。アプリのデータ保存には §7 の `sysAPI.storage` を推奨）

### 13.10 `OS.blk`（ブロックデバイス・パーティション）
`disks()`、`readTable(dev)`、`writeTable`、`createPartition`、`deletePartition`、`mkfs(dev, type, opts)`、`mount` / `umount`、`fsck`、`df()`、`du`、`lsblk`、`blkid`、`parseFstab` / `defaultFstab` / `automount`、`factoryInit` / `init`、`resolveDev`、`syncDevNodes`、`flushAll`、`parseMBR` / `serializeMBR` / `parseGPT` / `serializeGPT`、定数 `SECTOR_SIZE` `BLOCK_SIZE` `GPT_TYPES` `MBR_TYPE_NAMES` `FS_MAGIC`

### 13.11 `OS.tty`
`init(rootEl)`、`open(vt)` / `getVT(n)`（VTオブジェクト。§5）、`switchVT(n)`、`activeVT()`、`size()`（`{cols, rows}`）、`resize()`。仮想コンソールは tty1〜tty6 の6面で、ANSI・代替画面・モバイル入力に対応します。

### 13.12 `OS.sh`（POSIX sh 互換シェル）

| メソッド | 説明 |
|---|---|
| `exec(cmdline, opts)` | `Promise<exitCode>`。`opts: {cred, env, cwd, stdin, stdout, stderr, signal, proc, tty, ppid}`（`stdout`/`stderr` は `{write, isTTY}`） |
| `interpret(script, ctx, opts)` | スクリプト全体を実行 |
| `which(name, env, cred)` | PATH 解決 |
| `startInteractive` | 対話シェル開始 |
| `createTtyStdin` / `createTtyStdout` | TTY アダプタ |
| `parse(src)` | 構文解析 |
| `evalArith(expr, vars)` / `formatPrompt(ps, state)` | 算術評価／プロンプト整形 |

### 13.13 `OS.boot`
`start()`、`shutdown(kind, opts)`、`reboot(opts)`、`poweroff(opts)`、`cmdline()`、`args()`。ブートローダー → カーネル初期化 → init / rcS / getty / login の順で起動します。

---

## 14. 使用例

> ここでは sysAPI（UnixOS 互換）の例を中心に示します。UnionX 固有のファサード（`Unionx.exec` / `fs` / `pkg` / `upload`）の例は §2 にあります。

### 14.1 コマンドを実行して結果を取得

```js
const { stdout, stderr, code } = await sysAPI.execCommand('ls -l /etc | head -5');
console.log(code, stdout);

// stdin を渡す
const r = await sysAPI.execCommand('sort | uniq -c', { stdin: 'b\na\nb\n' });
```

### 14.2 長時間コマンドをストリーム受信

```js
const p = await sysAPI.spawn('ping -c 4 localhost');
p.stdout.onData(text => console.log(text));
const code = await p.wait();
// 中断するなら p.kill();
```

### 14.3 ファイル読み書き

```js
await sysAPI.mkdir('/tmp/app', { recursive: true });
await sysAPI.writeFile('/tmp/app/note.txt', 'こんにちは', { mode: 0o644 });
const text = await sysAPI.readFile('/tmp/app/note.txt', 'utf8');
const bytes = await sysAPI.readFile('/tmp/app/note.txt');   // Uint8Array
const stop = await sysAPI.onFsChange(e => console.log(e.event, e.path));
```

### 14.4 ストレージ

```js
await sysAPI.storage.set('theme', 'dark');                 // 自分のユーザー領域
const app = sysAPI.storage.forPackage('myapp');             // パッケージ専用
await app.set('config', { fontSize: 14 });
console.log(await app.get('config'), await app.keys());
```

### 14.5 ウィンドウ・ダイアログ・トースト

```js
const win = Unionx.gui.createWindow({ title: 'Info', w: 420, h: 260 });
win.el.textContent = 'Hello from UnionX';
win.on('close', () => console.log('closed'));

Unionx.gui.createToast('保存しました', { type: 'ok', duration: 2000 });

if (await Unionx.gui.createDialog('confirm', '削除しますか？')) {
  await sysAPI.deleteFile('/tmp/app', { recursive: true });
}
const name = await Unionx.gui.createDialog({ type: 'prompt', title: '名前', message: '入力してください', defaultValue: 'guest' });

// パネル表示
Unionx.gui.mountToLayer('<pre>logs...</pre>', { mode: 'split', position: 'bottom', title: 'Log' });
```

### 14.6 ボタンにコマンドを割り当て

```html
<form id="f"><input name="q"><button>実行</button><pre id="out"></pre></form>
<script>
  sysAPI.bindElementToCommand(document.getElementById('f'), 'grep -i hello', {
    inputSelector: 'input', outputSelector: '#out'
  });
</script>
```

### 14.7 iframe から postMessage で呼び出し（クライアント実装例）

```js
function callUnionx(win, origin, method, ...args) {
  return new Promise((resolve, reject) => {
    const id = crypto.randomUUID();
    const onMsg = ev => {
      const d = ev.data;
      if (!d || d.type !== 'unionx:result' || d.id !== id) return;
      window.removeEventListener('message', onMsg);
      d.ok ? resolve(d.value) : reject(Object.assign(new Error(d.error.message), d.error));
    };
    window.addEventListener('message', onMsg);
    win.postMessage({ type: 'unionx:call', id, method, args }, origin);
  });
}

const info = await callUnionx(parent, 'https://unionx.example', 'getSystemInfo');
const bytes = new Uint8Array(await callUnionx(parent, 'https://unionx.example', 'readFile', '/etc/hostname'));
```

### 14.8 ログイン済みセッションで操作

```js
const cred = await sysAPI.users.authenticate('alice', 'secret', { setSession: true });
if (!cred) throw new Error('login failed');
console.log(await sysAPI.getCurrentUser());   // alice として以降の操作が行われる
```

---

## 15. 注意事項・制限

1. **未ログイン時は root 相当**: `OS.users.current()` が存在しない場合、セッション cred が未設定の間は `uid=0` で動作します。外部公開するページでは `users.authenticate(..., {setSession:true})` でセッションを確立するか、各呼び出しで `opts.cred` を明示してください。
2. **postMessage の既定許可に `execCommand` が含まれます**: 同一オリジン以外を許可する場合は `allowed_methods` を必ず絞ってください。`allowed_origins=*` と組み合わせると任意サイトからシェル実行が可能になります。
3. **GUI は sysAPI／postMessage から呼べません**: `window.Unionx.gui` を同一ページ内から直接使います。
4. **`innerHTML` 挿入**: `createWindow` の `el` への自由な書き込み、および `mountToLayer` に渡す文字列はサニタイズされません。
5. **ストレージのスコープ**: `system` スコープは root のみ。`opts.scope` に任意文字列は使えず、`[a-zA-Z0-9._-]+` のパッケージ名か `user:<uid>` / `system` に限られます。
6. **永続化**: VFS はメモリ上で動作し、write-behind で IndexedDB に書き戻されます。書き込み系 sysAPI は `flush()` を待ちますが、`OS.vfs` を直接操作した場合は自分で `OS.vfs.flush()` を呼んでください。
7. **パスワードハッシュは非公開**: `users.list` は `/etc/shadow` の内容を一切返しません。
8. **戻り値の型変換**: postMessage 越しでは `Uint8Array` が数値配列に変わるため、受け取り側で `new Uint8Array(value)` に戻してください。
9. **本ドキュメントの範囲**: `unionx.js` のソース（part1〜part6D、part5B）を読み取り、Node 22（IndexedDB 互換層）と jsdom 上で実際に起動して確認しました。個別コマンドのオプション仕様は `UnionX-Commands.md` と `man` ページ（`unionx.js` に同梱）を参照してください。`OS.*` 低水準APIのうち引数の細部を記していないものは、ソースの該当セクションが一次情報です。
10. **IndexedDB が必須**: IndexedDB がない環境では起動に失敗し、`Unionx.ready` は `UnionxError`（`IndexedDB is not available`）で reject されます。Node で使う場合は `fake-indexeddb` などの互換層を先に読み込んでください。
11. **`Unionx.shutdown()` / `poweroff` 後**: headless では `boot:halt` が発行され、ファイルシステムの sync とマウント解除が行われるだけで、画面もプロセス終了もありません。実機確認では、`poweroff` / `halt` / `shutdown -h now` の後も `Unionx.exec` は動き続けました（停止後の状態を前提にした使い方は避け、確実に再初期化したい場合はページを再読み込みしてください）。

---

## 16. UnixOS との互換性

UnionX は UnixOS（`unix-cui-system-v3.html`）と**同じコードベース**です。`unix-cui-system-v3.html` 内の全スクリプトと `unionx.js` を、名前（`UnixOS`→`Unionx`、`unixos`→`unionx`）だけ正規化して比較したところ、差分は **367 行のみ**で、すべて「headless 起動の追加（`OS.boot` まわり）」と「`Unionx.*` ファサードの追加（ファイル末尾）」でした。コマンド・VFS・ユーザー管理・sysAPI・GUI・低水準 `OS.*` の実装は同一です。

### 16.1 互換性の結論

| レイヤ | 互換性 | 備考 |
|---|---|---|
| コマンド（`ls` `grep` `awk` `pkg` ほか） | ✅ 同一 | オプション・終了コードとも同じ。OS 名の表記（`Unionx`）とホスト名 `unionx` が違うだけ（`UnionX-Commands.md` 末尾参照） |
| sysAPI（メソッド名・引数・戻り値・エラーコード） | ✅ 同一 | `sysAPI.*` だけで書かれたコードは無変更で動く |
| `OS.*` 低水準API | ✅ 同一（UnionX は追加のみ） | 追加: `OS.exec/run/spawn/fs/pkg/upload/…`、`OS.ready/start/config/name/version`、`OS.boot.booted/headless/started/error()`、`OS.injectCss()` |
| GUI API | ✅ 同一 | 要 DOM（§10） |
| postMessage API | ⚠️ 形は同一、**type 名が別** | `unixos:call`/`unixos:result` → `unionx:call`/`unionx:result` |
| DOM イベント | ⚠️ **接頭辞が別** | `unixos:<name>` → `unionx:<name>` |
| グローバル名 | ⚠️ **別** | `window.UnixOS` → `window.Unionx`（`window.sysAPI` は共通） |
| エラーの `name` | ⚠️ 別 | `UnixOSError` → `UnionxError`（`code` / `errno` / `message` / `path` は同一） |
| 保存データ | ❌ **共有されない** | VFS は `UnixOS_DB` → `Unionx_DB`、KV は `unixos_api_storage` → `unionx_api_storage`。自動移行なし（§16.5） |
| 起動 | ⚠️ 既定が別 | UnixOS: 全画面 TTY（ブートメニュー／ログイン）。UnionX: 既定 headless（`data-mode="tty"` で UnixOS と同じ） |

### 16.2 名前の対応表

| 種別 | UnixOS | UnionX |
|---|---|---|
| 配布物 | `unix-cui-system-v3.html`（単一HTML） | `unionx.js`（`<script>` 1本） |
| グローバル | `window.UnixOS` | `window.Unionx` |
| sysAPI | `window.sysAPI`（= `UnixOS.api`） | `window.sysAPI`（= `Unionx.api`） |
| GUI | `UnixOS.gui` | `Unionx.gui` |
| DOM イベント | `unixos:boot` `unixos:login` `unixos:logout` `unixos:command` `unixos:package` `unixos:partition:change` `unixos:resize` `unixos:vfs:change` `unixos:gui:open` `unixos:gui:close` `unixos:error` | `unionx:` + 同名 |
| postMessage 要求 | `{type:'unixos:call', id, method, args}` | `{type:'unionx:call', id, method, args}` |
| postMessage 応答 | `{type:'unixos:result', id, ok, value\|error}` | `{type:'unionx:result', id, ok, value\|error}` |
| エラー名 | `UnixOSError` | `UnionxError` |
| KV の IndexedDB | `unixos_api_storage`（store `kv`） | `unionx_api_storage`（store `kv`） |
| VFS の IndexedDB | `UnixOS_DB` | `Unionx_DB` |
| 起動設定 | なし（ページ読み込みで自動起動） | `data-mode` / `window.UnionxConfig` |
| 既定ホスト名 / OS 名 | `unixos` / `UnixOS` | `unionx` / `Unionx` |
| `/etc/wpk.conf` のキー | `allowed_origins` `allowed_methods` `gui_allow` `gui_deny` ほか | **同一**（postMessage の type 名だけ違う） |

### 16.3 UnixOS 向けコードを UnionX で動かす（グローバル名・DOMイベントの互換シム）

`unionx.js` の**後**に読み込みます。`window.UnixOS` を `window.Unionx` の別名にし、`unionx:*` イベントを `unixos:*` としても発火します（一方向。`unixos:*` を外から発火して OS に伝える用途は対象外）。

```js
// unixos-compat.js
(function () {
  if (!window.Unionx) throw new Error('load unionx.js first');

  // 1) グローバル別名（同一オブジェクト。UnixOS.gui / UnixOS.api / UnixOS.vfs もそのまま使える）
  window.UnixOS = window.Unionx;

  // 2) DOM イベント: unionx:* を unixos:* としても発火
  if (typeof document !== 'undefined') {
    ['boot', 'login', 'logout', 'command', 'package', 'partition:change',
     'resize', 'vfs:change', 'gui:open', 'gui:close', 'error'].forEach(function (n) {
      document.addEventListener('unionx:' + n, function (e) {
        document.dispatchEvent(new CustomEvent('unixos:' + n, { detail: e.detail }));
      });
    });
  }
})();
```

動作確認（jsdom 上）: `window.UnixOS === window.Unionx` が真、`Unionx.exec('echo hi')` で `unionx:command` と `unixos:command` の両方が同じ `detail`（`{cmd, code, uid, cwd}`）で発火。

**シムで直らないもの**

- `err.name === 'UnixOSError'` のような判定 → `err.code`（`'ENOENT'` など）で判定してください。`name` は `UnionxError` になります。
- `OS.name`（`'Unionx'`）、`/etc/os-release`、`uname` の値などで OS 名を判定している場合。
- 画面を前提にしたコード。既定の headless には TTY がありません（§5）。UnixOS と同じ画面にしたい場合は `data-mode="tty"` で起動します。
- postMessage の type（次項）と保存データ（§16.5）。

> 注: postMessage の `unixos:call` を `unionx:call` に**ホスト側シムで転送する方法は推奨しません**。ページ自身に再送すると送信元が同一オリジンに見え、`/etc/wpk.conf` の `allowed_origins` による制限を迂回してしまいます。

### 16.4 postMessage: UnixOS / UnionX の両方に話せるクライアント

ホストは自分の type（`unixos:call` または `unionx:call`）にしか反応せず、もう一方は無視します（UnionX が `unixos:call` を無視し、応答しないことを確認済み。UnixOS 側は `data.type !== 'unixos:call'` で return する実装）。したがってクライアントが**両方の type を送って、どちらの応答も受け付ける**ようにすれば、接続先がどちらでも動きます。応答は1回だけ届きます。

```js
function callOS(win, origin, method, ...args) {
  return new Promise((resolve, reject) => {
    const id = crypto.randomUUID();
    const onMsg = ev => {
      const d = ev.data;
      if (!d || (d.type !== 'unionx:result' && d.type !== 'unixos:result') || d.id !== id) return;
      window.removeEventListener('message', onMsg);
      d.ok ? resolve(d.value) : reject(Object.assign(new Error(d.error.message), d.error));
    };
    window.addEventListener('message', onMsg);
    for (const t of ['unionx:call', 'unixos:call']) win.postMessage({ type: t, id, method, args }, origin);
  });
}

const host = await callOS(parent, 'https://example.com', 'readFile', '/etc/hostname', 'utf8');   // 'unionx\n'
```

許可の判定（`allowed_origins` / `allowed_methods`、既定の許可メソッド一覧、`EPERM` / `ENOENT`）はどちらも §11 と同じです。ホスト側の `/etc/wpk.conf` はそのまま使い回せます。

### 16.5 データ移行（UnixOS → UnionX）

UnionX は UnixOS とは別の IndexedDB を使うため、同じオリジンに両方を置いても**ファイルもユーザーもストレージも共有されません**。次の方法で移せます（どちらも UnionX 側で往復を確認済み）。

**(a) ファイル・ユーザー（VFS）: `tar` ＋ `download` / `upload`**

UnixOS 側（端末で）:

```sh
tar -czf /tmp/backup.tar.gz /home /etc/passwd /etc/shadow /etc/group /etc/gshadow
download /tmp/backup.tar.gz
```

UnionX 側:

```js
await Unionx.upload(fileInput.files, '/tmp');            // または [{name:'backup.tar.gz', data: blob}]
await Unionx.run('tar -xzf /tmp/backup.tar.gz -C /');
```

- 所有者・パーミッション（例: `user:user` / `0600`）は復元されます。パスワードのハッシュ方式は同一コードなので、取り込んだ `/etc/shadow` のまま認証できる想定です（UnixOS 実機との突き合わせまでは行っていません）。
- **`/etc/hostname` `/etc/os-release` `/etc/motd` `/etc/issue` `/etc/sysctl.conf` は含めないでください**。UnixOS の名前（`unixos` / `UnixOS`）が UnionX に持ち込まれます。
- UnionX は既定で `user`（uid 1000）を持ちます。UnixOS 側に同名・同 uid のユーザーがいる場合は、取り込みで上書きされます。

**(b) KV ストレージ（`sysAPI.storage`）**

UnixOS を動かしていたのと**同じオリジン**で、UnionX から次を1回実行します（レコード形式は `{k: ns + '\0' + key, ns, value}`。`sysAPI.storage.set` 経由なので権限チェックも通常どおり）。

```js
async function migrateFromUnixOS() {
  const names = ((indexedDB.databases && await indexedDB.databases()) || []).map(d => d.name);
  if (!names.includes('unixos_api_storage')) return 0;          // 旧DBが無ければ何もしない
  const db = await new Promise((res, rej) => {
    const r = indexedDB.open('unixos_api_storage'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error);
  });
  const rows = await new Promise((res, rej) => {
    const r = db.transaction('kv').objectStore('kv').getAll(); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error);
  });
  db.close();
  await Unionx.ready;
  for (const row of rows) {
    const key = row.k.slice(row.ns.length + 1);
    const scope = row.ns.startsWith('pkg:') ? row.ns.slice(4) : row.ns;   // 'system' / 'user:<uid>' / パッケージ名
    await sysAPI.storage.set(key, row.value, { scope });
  }
  return rows.length;
}
```

`system` スコープは root のみ書き込めます（既定の headless は root 相当なので通ります。§3.3）。

### 16.6 UnionX 向けコードを UnixOS でも動かす（逆方向）

- **`sysAPI.*` だけを使う**コードは、そのまま両方で動きます（`window.sysAPI` は共通）。
- `Unionx.*` ファサード（`exec` / `run` / `fs` / `pkg` / `upload` / `ready` など）は **UnixOS にはありません**。両対応にするなら、次のように sysAPI に寄せます。

| UnionX | 両対応の書き方 |
|---|---|
| `await Unionx.exec(c)` → `r.ok` | `const r = await sysAPI.execCommand(c); const ok = r.code === 0;` |
| `await Unionx.fs.readText(p)` | `await sysAPI.readFile(p, 'utf8')` |
| `await Unionx.fs.writeText(p, t)` | `await sysAPI.writeFile(p, t)` |
| `await Unionx.fs.rm(p, {recursive:true})` | `await sysAPI.deleteFile(p, {recursive:true})` |
| `await Unionx.pkg.install(x)` | `await sysAPI.execCommand('pkg install ' + path)` |
| `await Unionx.ready` | UnixOS にはありません。起動完了の待ち方は各環境で別に用意してください |

- 例外は `err.code` で判定（`err.name` は環境で違います）。
- イベントは `sysAPI.on('command', cb)` なら接頭辞に依存しません。DOM の `document.addEventListener` を使う場合だけ接頭辞（`unionx:` / `unixos:`）の違いが出ます。

### 16.7 UnixOS コードの書き換えチェックリスト

| 検索する文字列 | 置き換え（またはシムで吸収） |
|---|---|
| `UnixOS`（グローバル参照） | `Unionx`（§16.3 のシムで `window.UnixOS` を別名にできる） |
| `unixos:`（DOM イベント） | `unionx:`（シムで両方発火） |
| `'unixos:call'` / `'unixos:result'` | `'unionx:call'` / `'unionx:result'`（§16.4 のクライアントで両対応） |
| `UnixOSError` | `err.code` で判定 |
| `unixos_api_storage` / `UnixOS_DB` | 直接開いているコードは `unionx_api_storage` / `Unionx_DB` へ（通常は sysAPI 経由なので不要） |
| `unix-cui-system-v3.html` を `<iframe>` や `fetch` で読む | `<script src="unionx.js">`（画面が必要なら `data-mode="tty"`） |
| `hostname` / `uname` の値で OS を判別 | `Unionx.name` / `sysAPI.getSystemInfo().osRelease.ID`（`unionx`） |

### 16.8 UnionX 側の既知の問題

- `Unionx.fs.partitions()` は常に `TypeError` になります（§2.2）。`sysAPI.partitions.list()` / `create()` / `remove()` / `format()` / `mount()` / `umount()` を直接使ってください。`unionx.js` の `OS.fs` 内 `partitions: viaApi('partitions')` が、関数でないオブジェクトを `apply` している実装上のバグです。
