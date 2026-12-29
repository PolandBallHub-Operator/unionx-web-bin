Unionx
https://polandballhub-operator.github.io/unionx-web-bin/unionx-cui

**対象版: v8 posix-plus**(`unionx-upp-v8.js` / Unionx 2.0.1 + posix-plus 2.2.0)

<p align="center">
  <img src="https://img.shields.io/badge/Unionx-2.0.1%20posix--plus%202.2.0-blue?style=for-the-badge" alt="Unionx version">
  <img src="https://img.shields.io/badge/JavaScript-Runtime-yellow?style=for-the-badge&logo=javascript" alt="JavaScript">
  <img src="https://img.shields.io/badge/CDN-Ready-brightgreen?style=for-the-badge" alt="CDN Ready">
  <img src="https://img.shields.io/badge/Platform-Web%20Browser-orange?style=for-the-badge&logo=googlechrome" alt="Web Browser">
  <img src="https://img.shields.io/badge/Package%20Manager-pkg-informational?style=for-the-badge" alt="Package Manager">
</p>A Linux-style runtime for the Web.

Unionx is a JavaScript library that brings a Linux-like development environment to web applications.

「It has no connection to  Linux. It's not a VM. There's no package compatibility. It's simply been rebuilt using JavaScript.」

It provides Linux-style command execution, a virtual filesystem, package management, and persistent browser storage capabilities through a single JavaScript runtime.

Designed to be distributed through a CDN, Unionx makes it easier for developers to add filesystem and system-like functionality to their web applications without building these components from scratch.

---

Overview

Unionx is not a Linux distribution or a Linux binary emulator.

It is an independent JavaScript runtime that recreates useful Linux-style interfaces and workflows inside the browser.

Instead of implementing filesystem management, command execution, and package handling separately in every web application, developers can use Unionx as a shared runtime library.

Core Features

- Linux style Command Execution — Execute shell commands directly from JavaScript.
- Virtual Filesystem (VFS) — Manage files and directories using familiar Linux-style paths.
- Persistent Storage — Support for browser-backed filesystem storage, including IndexedDB-backed filesystems.
- Package Manager — Install and manage ".wpk" packages using "pkg".
- JavaScript API — Access filesystem, commands, packages, and runtime functionality programmatically.
- CDN Integration — Load Unionx with a single script tag.
- Headless Runtime — Run the backend without displaying a terminal interface.
- TTY Mode — Optionally launch a full-screen terminal interface.

---

v8 posix-plus

- CDN: `<script src="https://cdn.jsdelivr.net/gh/PolandBallHub-Operator/unionx-web-bin@main/unionx-upp-v8.js"></script>`
- Adds POSIX and GNU-style utilities (bc, ed, pax, patch, m4, od, at and more), `vfs` partition resizing, FIFO/socket IPC (`Unionx.ipc`), arrays and `[[ ]]`.
- Disable the bundled utilities with `data-bundled="off"`.
- Size: 4.7 MB (about 860 KB gzipped); v1 is 2.1 MB (about 450 KB).
- Compatibility and known issues: see "COMPARE_v1_v8.md". Not POSIX certified.

---

Quick Start

1. Load Unionx

Add the library to your HTML page:

<script src="./unionx-upp-v8.js"></script>

For CDN deployment, replace the path with your hosted Unionx URL.

2. Execute Commands

await Unionx.ready;

const result = await Unionx.exec("uname -a");

console.log(result.stdout);
console.log(result.stderr);
console.log(result.code);

3. Use the Filesystem

await Unionx.ready;

// Create a directory
await Unionx.fs.mkdir("/home/user/app");

// Write a file
await Unionx.fs.writeText(
  "/home/user/app/data.txt",
  "Hello from Unionx!"
);

// Read a file
const content = await Unionx.fs.readText(
  "/home/user/app/data.txt"
);

console.log(content);

4. Install Packages

await Unionx.ready;

await Unionx.pkg.install(
  "https://example.com/my-package.wpk"
);

Packages can also be managed through the "pkg" command.

pkg list
pkg install ./my-package.wpk
pkg info my-package
pkg remove my-package

---

JavaScript API

Unionx exposes a global "Unionx" object.

API| Description
"Unionx.ready"| Promise resolved when the runtime has started
"Unionx.start()"| Start the runtime manually
"Unionx.exec()"| Execute a shell command
"Unionx.run()"| Execute a command and return stdout
"Unionx.spawn()"| Start a process with streaming I/O
"Unionx.commands()"| List available commands
"Unionx.registerCommand()"| Register a custom command
"Unionx.fs"| Filesystem operations
"Unionx.pkg"| Package management
"Unionx.upload()"| Upload browser files into the VFS
"Unionx.download()"| Export VFS files to the browser

Filesystem API

await Unionx.fs.writeText("/data/config.json", "{}");

const data = await Unionx.fs.readText("/data/config.json");

const exists = await Unionx.fs.exists("/data/config.json");

const files = await Unionx.fs.readdir("/data");

await Unionx.fs.mkdir("/data/new-folder");

await Unionx.fs.rm("/data/old-file.txt");

The filesystem API supports common operations such as reading, writing, appending, copying, moving, deleting, listing directories, and managing file permissions.

Command Execution

const result = await Unionx.exec(
  "ls -la /home/user"
);

if (result.ok) {
  console.log(result.stdout);
} else {
  console.error(result.stderr);
}

For applications that need streaming output:

const process = await Unionx.spawn("top");

process.stdout.onData((chunk) => {
  console.log(chunk);
});

const exitCode = await process.wait();

---

Package Management

Unionx includes a package management system based on the ".wpk" package format.

Packages can contain a "manifest.json" descriptor and files to be deployed into the virtual filesystem.

Supported package operations include:

pkg install package.wpk
pkg list
pkg info package-name
pkg remove package-name

This provides a consistent way to distribute and install application components within the Unionx environment.

---

Storage and Web Applications

One of Unionx's main goals is to simplify storage implementation for web applications.

Rather than implementing an independent file-management layer for every application, developers can use a shared Unix-style filesystem interface.

Potential use cases include:

- Web-based file managers
- Code editors and development environments
- Notes and Markdown applications
- Browser-based IDEs
- Application configuration storage
- Local project workspaces
- Package-based web applications
- Applications that need structured file and directory management

Unionx also supports IndexedDB-backed filesystem functionality, allowing filesystem data to be stored through the browser's persistent storage mechanisms.

This makes Unionx useful as a common storage and runtime layer for multiple web application projects.

---

Runtime Modes

Unionx supports different startup modes.

Mode| Description
"headless"| Starts the runtime without displaying a terminal.
"tty"| Launches the full-screen terminal interface.
"manual"| Disables automatic startup and waits for "Unionx.start()".

Example:

<script src="./unionx-upp-v8.js" data-mode="headless"></script>

Manual startup:

<script src="./unionx-upp-v8.js" data-mode="manual"></script>

<script>
  Unionx.start();
</script>

The default mode is "headless".

---

Unexs OS

UnexsOS is a separate product built on top of the Unionx library.

While Unionx is designed as a backend runtime and development library for web applications, UnexsOS provides a complete shell-oriented environment built around the Unionx functionality.

The relationship can be summarized as:

Unionx
│
├── JavaScript Runtime
├── Virtual Filesystem
├── Command Execution
├── Package Management
├── Storage Layer
└── Public JavaScript API
     │
     └── UnexsOS
          ├── Shell Interface
          ├── Terminal Environment
          ├── Linux-style Commands
          └── Interactive CUI Experience

Unionx is the underlying library. UnexsOS is its shell-focused product.

The two names represent different products and purposes.

---

Project Goals

Unionx aims to make Linux-style functionality accessible to ordinary web applications.

Its main objectives are:

1. Make filesystem integration easier for web developers.
2. Provide a reusable runtime through a CDN.
3. Reduce the need to implement storage and file-management systems independently.
4. Provide a familiar command-oriented interface for application development.
5. Enable package-based extension of web application environments.

---

Demo

See "index.html" for a live demo.

The demo runs shell commands in the page.

---

Technical Notes

- Unionx is implemented in JavaScript.
- It provides its own Linux-style runtime and virtual filesystem.
- It is not the Linux kernel.
- It does not claim compatibility with native Linux ELF binaries.
- Filesystem persistence depends on the configured storage backend and browser capabilities.
- Browser storage is subject to browser quota and storage policies.

---

License

See the repository's license information.

---

<p align="center">
  <b>Unionx — Linux-style functionality, built for the Web.</b>
</p>
Recommended keyboard (not advertising)
https://play.google.com/store/apps/details?id=juloo.keyboard2
