<div align="center">

<h1>&lt;:3)~</a></h1>

<h2>UnionX</h2>

<p><b>A Linux-style runtime for the Web.</b><br>
Shell, filesystem and packages from a single script tag.</p>

<p>
  <img src="https://img.shields.io/badge/version-2.0.1-blue" alt="version 2.0.1">
  <img src="https://img.shields.io/badge/posix--plus-2.2.0-8A2BE2" alt="posix-plus 2.2.0">
  <img src="https://img.shields.io/badge/runtime-JavaScript-yellow?logo=javascript" alt="JavaScript">
  <img src="https://img.shields.io/badge/platform-browser-orange" alt="browser">
</p>

<p>
  <a href="https://polandballhub-operator.github.io/unionx-web-bin/#"><b>Website</b></a> ·
  <a href="https://polandballhub-operator.github.io/unionx-web-bin/unionx-cui"><b>Try the terminal</b></a> ·
  <a href="./unionxapi.md">API</a> ·
  <a href="./unionxcommand.md">Commands</a> ·
  <a href="./COMPARE_v1_v8.md">v1 vs v8</a>
</p>

</div>

---

## Quick start

```html
<script src="https://cdn.jsdelivr.net/gh/PolandBallHub-Operator/unionx-web-bin@main/unionx-upp-v8.js"></script>
<script type="module">
  await Unionx.ready;

  const r = await Unionx.exec('uname -a');
  console.log(r.stdout, r.stderr, r.code);

  await Unionx.fs.writeText('/home/user/hello.txt', 'Hello from UnionX');
  console.log(await Unionx.fs.readText('/home/user/hello.txt'));
</script>
```

> [!TIP]
> `@main` always follows the latest code. Pin a tag or commit hash in production.

## Features

| | |
|---|---|
|  **Shell** | Pipes, redirects, functions, arrays, `[[ ]]` |
|  **Virtual filesystem** | Linux-style paths, permissions, persisted in IndexedDB |
|  **posix-plus** | `bc`, `ed`, `pax`, `patch`, `m4`, `od`, `at` and more |
|  **Packages** | Install `.wpk` files with `pkg` |
|  **Partitions** | Inspect and resize with `vfs` |
|  **IPC** | FIFOs and sockets through `Unionx.ipc` |

## JavaScript API

| API | Description |
|---|---|
| `Unionx.ready` / `Unionx.start()` | Wait for startup / start manually |
| `Unionx.exec()` / `Unionx.run()` | Run a command, get the result / stdout only |
| `Unionx.spawn()` | Run with streaming I/O |
| `Unionx.commands()` / `Unionx.registerCommand()` | List / add commands |
| `Unionx.fs` | Read, write, copy, move, delete |
| `Unionx.pkg` | `install`, `list`, `info`, `remove` |
| `Unionx.upload()` / `Unionx.download()` | Move files between browser and VFS |

See the [API reference](./unionxapi.md) for details.

## Packages

```sh
pkg install ./my-package.wpk
pkg list
pkg info my-package
pkg remove my-package
```

## Runtime modes

```html
<script src="./unionx-upp-v8.js" data-mode="tty"></script>
```

| `data-mode` | Behavior |
|---|---|
| `headless` (default) | No terminal UI |
| `tty` | Full-screen terminal |
| `manual` | Waits for `Unionx.start()` |

Add `data-bundled="off"` to skip installing the posix-plus utilities.

## Compatibility

| Test (Node 22 + fake-indexeddb) | v1 | v8 |
|---|---|---|
| POSIX utilities present | 65/155 | **120/155** |
| Basic behavior | 86/131 | **125/131** |
| Edge cases | 20/32 | **28/32** |
| `test/unixgeek.sh` | **306/308** | 305/308 |

> [!WARNING]
> Known issues in v8: fd 3 is not passed to some external commands, and `alias` does not work in non-interactive scripts. See [the full list](./COMPARE_v1_v8.md).

> [!NOTE]
> UnionX is not Linux, a VM or an emulator. It does not run ELF binaries or Linux packages, and it is not POSIX certified. Stored data is subject to browser quota and storage policies.

## UnexsOS

UnionX is the underlying library. **UnexsOS** is a separate, shell-focused product built on top of it.

## License

See the repository's license information.

---

<div align="center">

<a href="https://polandballhub-operator.github.io/unionx-web-bin/#"><code>&lt;:3)~</code></a>

<sub>Recommended keyboard (not advertising): <a href="https://play.google.com/store/apps/details?id=juloo.keyboard2">Unexpected Keyboard</a></sub>

</div>

https://polandballhub-operator.github.io/mousekernel-os/mousekernel-enterprise-switch.html
NS向け
