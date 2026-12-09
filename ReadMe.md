gloat - [Glojure](https://github.com/glojurelang/glojure) Automation Tool
==================================================================

[![Try Gloat Live Demo](
https://img.shields.io/badge/Try_Gloat-Live_Demo-blue?logo=github)](
https://codespaces.new/gloathub/gloat?quickstart=1)

<img src="www/docs/img/gloat.jpeg" alt="Gloat Mascot" width="400">

[Gloat](https://gloathub.org) compiles [Clojure](https://clojure.org) or
[YAMLScript](https://yamlscript.org) to [Go](https://go.dev) code or native
binaries

> Cross-compiles to 20+ platforms including [Wasm](https://webassembly.org/).


## Synopsis

Before using the **Try Gloat - Live Demo** badge above, read the
[Gloat Live Demo](#gloat-live-demo) section below.

```bash
# Compile to native binary (default)
gloat app.clj                   # Creates ./app binary
gloat app.clj -o myapp          # Creates ./myapp binary

# Output intermediate formats
gloat app.ys -t clj             # Clojure to stdout
gloat app.ys -t go              # Go to stdout

# Create files with -t .ext shorthand
gloat app.ys -t .clj            # Creates app.clj
gloat app.ys -t .go             # Creates app.go

# Create a portable Go project directory
gloat app.ys -o build/          # Creates build/ directory

# Cross-compile
gloat app.ys -o app-linux --platform=linux/amd64
gloat app.ys -o app.exe --platform=windows/amd64

# Compile and run
gloat --run app.ys              # Compile and run (no binary kept)
gloat --run app.ys -- <args...> # Pass arguments to program

# Start the Glojure REPL
gloat --repl                    # Auto-detects ./gljdeps.edn
gloat --repl=mydir              # Use mydir/ as build directory
gloat --repl --deps=gljdeps.edn # Explicit deps file

# WebAssembly targets
gloat app.ys -o app.wasm        # WASI target
gloat app.ys -o app.wasm -t js  # JavaScript target
```


## Description

Gloat compiles Clojure (`.clj`, or `.glj` when it uses Go interop) or
YAMLScript (`.ys`) source files to any of these forms:

* Native binaries
  * Cross compile to 20+ OS/Arch environments
* Web Assembly
  * Wasi P1 - Run on server
  * JS Wasm - Run in browser
* Shared libraries (`.so`, `.dylib`, `.dll`)
  * With `.h` header files for FFI binding
* Go source files
* Standalone Go build directories
* Standalone Babashka (Clojure) files

```txt
.ys  →  ys -c   →  .clj
                    ↓
.clj  ────────→  glj compile  →  .go
                                  ↓
                             go build  →  binary/wasm
```

The tool has **zero external dependencies**.
The core tools (bb, glj, and go) are installed the first time you run `gloat`
via the [Makes](https://github.com/makeplus/makes) build system. The `ys`
compiler is installed on demand when compiling YAMLScript source.

All of these tools will be installed local to the gloat repository under
`/path/to/gloat/.cache/.local/` and you will be prompted about it first.


## Gloat Live Demo

The gloat repository comes with a lot of demo programs.
You can find them in the `demo/clojure/`, `demo/yamlscript/`, and
`demo/interop/` directories.

A great way to view the demos is to start the Gloat Demo Webpage Server with:
```
$ make serve-demo
...some output...
Starting server on http://localhost:8080
Press Ctrl+C to stop
```

That serves a webpage that will let you try all of the examples interactively.

In the webpage you can choose an example and then click **Compile**, which
sends it back to the local server, turns it into a Wasm file that can run in
the browser.
It will also show you the Glojure and the Go code that was generated to create
the Wasm.
After a program compiles, you can run it with the **Run** button.


### Run the Demo Now!

At the top of this file, you may have noticed this badge:
[![Gloat Live Demo](
https://img.shields.io/badge/Try_Gloat-Live_Demo-blue?logo=github)](
https://codespaces.new/gloathub/gloat?quickstart=1)

GitHub users can click that and see the demo without cloning this repository.
It opens in a GitHub Codespaces session, which starts as an empty VScode editor
session.
If you **wait a couple minutes (literally)** the demo will start in an editor
pane.

> **Notes:**
> The demo page **literally takes 1-2 minutes to start**.
> Use Cmd/Ctrl + Shift + P -> View Creation Log to see full logs.
> After the demo starts in the editor, you can pop it out to a separate browser
> pane.


### Using `gloat --run` to run examples

Try these:
```
gloat --run demo/yamlscript/dragon-curve.ys
gloat -r demo/clojure/even-or-odd.clj -- 7 42 31337
```

To pass options to a program run with `gloat --run`, put the after a `--` arg.


## Shared Library Bindings

Gloat can compile YAMLScript to shared libraries (`.so`/`.dylib`/`.dll`)
with auto-generated C header files, enabling FFI (Foreign Function Interface)
bindings from **23 programming languages**.

The [`demo/so-bindings/`](
https://github.com/gloathub/gloat/tree/main/demo/so-bindings) directory
contains working examples for every supported language, all calling the same
shared library compiled from a single YAMLScript source file
(`demo/so-bindings/example.ys`).

The library exports 6 functions: `factorial`, `greet`, `repeat_string`,
`shout_it`, `maybe`, and `sort_json_array`.

Supported languages:
Ada, C, C++, C#, Crystal, D, Dart, Delphi, Fortran, Go, Haskell,
Java, Julia, Lua, Nim, Node.js, Perl, Python, Raku, Ruby, Rust, V,
Zig

```bash
# Build the shared library and run the standard language bindings
make test-so-bindings

# Include the slow Haskell and Lua bindings
make -C demo/so-bindings test slow=1

# Build and test the bindings with either let-go engine
GLOAT_ENGINE=lgvm make -C demo/so-bindings test
GLOAT_ENGINE=lglvm make -C demo/so-bindings test

# Run a single language binding
make -C demo/so-bindings/python run
```

The default `glj` engine and both VM-backed let-go engines support shared
libraries. `lgvm` invokes the bundled bytecode, while `lglvm` uses native
lowered Go functions where possible and falls back to the bundled VM for the
rest.


## Go Interface Interop

Gloat supports hybrid builds where a handwritten Go shim implements a Go
interface and delegates all logic to compiled Clojure code via
`glj.Var("ns", "fn").Invoke(...)`.

The [`demo/interop/bubbletea/`](
https://github.com/gloathub/gloat/tree/main/demo/interop/bubbletea) directory
shows this pattern using [Bubbletea](https://github.com/charmbracelet/bubbletea),
a Go TUI framework.
Bubbletea requires implementing the `tea.Model` interface, which Glojure cannot
do directly (no `deftype`/`reify`).
The solution: a small `shim.go` implements `tea.Model` and calls Clojure
functions for `init-model`, `update-model`, and `view-model`.

```bash
cd demo/interop/bubbletea
make build
./picker
```


## Installation


### Quick Install

For Bash or Zsh, install gloat for the current shell session:

```bash
source <(curl -sL in-1.cc) gloat
```

For Fish:

```fish
curl -sL in-1.cc | source - gloat
```

This uses [in-1](https://in-1.cc) to install gloat and its dependencies under
`/tmp/in-1`, and adds the `gloat` command to your `PATH` along with tab
completion and the `gloat*` man pages.
To keep it for good, install the `in-1` command and run `in-1 --local gloat`.


### Makefile Installer

Install gloat to `~/.local` with the Makefile installer:

```bash
make -f <(curl -sL gloathub.org/make) install
```

This clones the gloat repository to `~/.local/share/gloat`, creates a symlink
at `~/.local/bin/gloat`, and installs all dependencies automatically.

Make sure `~/.local/bin` is in your `PATH`, then run `gloat --help`.

Run `make -f <(curl -sL gloathub.org/make) help` to see all available targets.

```bash
# Install to a custom prefix
make -f <(curl -sL gloathub.org/make) install PREFIX=~/mytools

# Install a specific version
make -f <(curl -sL gloathub.org/make) install VERSION=v0.1.2

# Also install the glj compiler
make -f <(curl -sL gloathub.org/make) install-glj

# Uninstall
make -f <(curl -sL gloathub.org/make) uninstall
```


### Clone and Setup

Clone this repository and source the appropriate rc file for your shell:

```bash
$ git clone https://github.com/gloathub/gloat

# For Bash, Fish or Zsh
$ source gloat/.rc

$ gloat --help
==> Installing gloat dependencies locally into:

    /home/ingy/src/gloat/worktree/clojure-rewrite/.cache/.local/

Press Enter to continue (or Ctrl-C to cancel)...
...installs stuff within the gloat repo dir...

$ man gloat
```

The first time you run the `gloat` command, its core dependencies will be
installed under the `/path/to/gloat/.cache/.local/` directory. The YAMLScript
compiler is added there the first time you compile a `.ys` file.

Sourcing the rc file adds `gloat` to your PATH and automatically loads shell
completions for your shell.

To make `gloat` a permanent install, add this to your shell's rc file:

```bash
# For Bash: add to ~/.bashrc
# For Zsh: add to ~/.zshrc
# For Fish: add to ~/.config/fish/config.fish
source /absolute/path/to/gloat/.rc
```


## Output Formats

| Format | Flag | Description |
|--------|------|-------------|
| `bin`  | `-t bin` or no extension | Native executable (default) |
| `clj`  | `-t clj` | Clojure source |
| `bb`   | `-t bb` | Babashka self-contained script |
| `go`   | `-t go` | Go source |
| `dir`  | `-o path/` | Portable Go project directory |
| `lib`  | `.so` or `.dylib` extension | Shared library |
| `wasm` | `.wasm` extension | WebAssembly (WASI) |
| `js`   | `-t js` with `.wasm` | WebAssembly (JavaScript) |

The output format is inferred from the `-o` extension, or can be explicitly
set with `-t`.


## Compilation Engines

Use `-E` / `--engine` to select a compilation engine. Run `gloat --engines`
to list the available engines and implementation status.

The `jolt` engine compiles namespaced Clojure programs to host-native
executables with Jolt:

```bash
gloat --engine=jolt app.clj
gloat -Ejolt app.clj -o app
gloat -Ejolt --run app.clj -- arg1 arg2
gloat -Ejolt -Xprune project/ -o app
```

Jolt is installed in Gloat's local cache the first time this engine is used.
For directory input, Jolt resolves the directory's `deps.edn`; file and stdin
input use the current directory as the project root. Explicit input sources
take precedence over the project's normal source paths. Sources must contain
exactly one `-main` namespace, or `--ns` must select one when there are several.
`-Xprune` enables Jolt's whole-program tree shaking.

This initial implementation supports Clojure binary output only. It does not
support YAMLScript, shared libraries, cross-compilation, `gljdeps.edn`, Go
modules, or other `-X` processing extensions.

The `graalvm` engine compiles self-contained, namespaced Clojure programs to
host-native executables with GraalVM Native Image:

```bash
gloat --engine=graalvm app.clj
gloat -Egraalvm app.clj -o app
gloat -Egraalvm --run app.clj -- arg1 arg2
```

Use `-O` / `--optimize` to set the Native Image optimization level (`0`, `1`,
`2`, `3`, `b` or `s`).
The default is `1`, which builds much faster than the Native Image default
of `2`:

```bash
gloat -Egraalvm -O3 app.clj -o app
```

GraalVM and Leiningen are installed in Gloat's local cache the first time this
engine is used. This initial implementation supports Clojure binary output
only. It does not support YAMLScript, shared libraries, cross-compilation,
`gljdeps.edn`, Go modules, or `-X` processing extensions.


## Directory Output

When outputting to a directory (`-o build/`), gloat generates a self-contained
Go project that builds with zero pre-installed dependencies:

```
build/
├── Makefile           # Makes-based build (auto-installs Go)
├── go.mod             # Go module definition
├── main.go            # Entry point
└── pkg/app/core/      # Glojure runtime code
```

Anyone can build it with just `make` - Go is automatically installed.


## Cross-Compilation

Use `--platform=OS/ARCH` to cross-compile for different platforms:

```bash
# Linux targets
gloat app.ys -o app-linux-amd64 --platform=linux/amd64
gloat app.ys -o app-linux-arm64 --platform=linux/arm64

# macOS targets
gloat app.ys -o app-darwin-amd64 --platform=darwin/amd64
gloat app.ys -o app-darwin-arm64 --platform=darwin/arm64

# Windows targets
gloat app.ys -o app.exe --platform=windows/amd64
gloat app.ys -o app-win-arm64.exe --platform=windows/arm64

# WebAssembly targets
gloat app.ys -o app.wasm --platform=wasip1/wasm    # WASI
gloat app.ys -o app.wasm --platform=js/wasm        # JavaScript
```

Common platform targets:

| OS        | Architectures                  |
|-----------|--------------------------------|
| `linux`   | `amd64`, `arm64`, `386`, `arm` |
| `darwin`  | `amd64`, `arm64`               |
| `windows` | `amd64`, `arm64`, `arm`, `386` |
| `freebsd` | `amd64`, `arm64`, `386`        |
| `openbsd` | `amd64`, `arm64`               |
| `netbsd`  | `amd64`, `arm64`               |
| `wasip1`  | `wasm`                         |
| `js`      | `wasm`                         |

Less common platform architectures:

| OS          | Architectures                              |
|-------------|--------------------------------------------|
| `linux`     | `ppc64le`, `s390x`, `riscv64`, `mips64le`  |
| `dragonfly` | `amd64`                                    |


## Extensions

Extensions add post-compilation processing steps.
Enable them with `-X` (or `--ext`):

    gloat app.ys -o app.js -Xhtml
    gloat app.ys -o app.wasm -Xprune,gzip

Multiple extensions can be combined with commas:

    gloat app.ys -o app.js -Xserve,prune

Run `gloat --extensions` to list all available extensions.


### brotli

Compress WASM output with [Brotli](https://github.com/google/brotli)
(auto-installed if needed).
Applies to `wasm` and `js` output formats.

    gloat app.ys -o app.wasm -Xbrotli


### deps

Print the dependency graph of the compiled program (implies `prune`).
With no value, prints a flat list; with `=tree`, prints a tree.

    gloat app.ys -o app -Xdeps          # Flat list
    gloat app.ys -o app -Xdeps=tree     # Tree view


### goimports

Include the Go standard library (~135 packages) in the runtime pkgmap.
By default, gloat excludes these to produce smaller binaries — AOT-compiled
programs use direct Go imports instead of pkgmap lookups, so the pkgmap
entries are not needed.
Use this extension only if your program performs dynamic Go interop at
runtime (e.g. calling Go packages by name via the interpreter).
Applies to binary builds (`bin`, `lib`, `wasm`, `js`, `dir`).

    gloat app.ys -o app -Xgoimports


### gzip

Compress WASM output with gzip (requires `gzip` on PATH).
Applies to `wasm` and `js` output formats.

    gloat app.ys -o app.wasm -Xgzip


### html

Generate a self-contained HTML page for running a JS/WASM module in
the browser.
Only valid with `js` format (`-o app.js`).

    gloat app.ys -o app.js -Xhtml

This generates `app.html` alongside `app.js`, with the Go WASM
runtime (`wasm_exec.js`) inlined.
After generation, gloat prints the command to serve locally.
Program arguments come from the page URL query.
Arguments are separated by commas and percent-decoded individually:

    http://localhost:8000/app.html?one,two
    http://localhost:8000/app.html?one%2Ctwo

The first URL passes two arguments.
The second passes one argument containing a comma.

> **Note:** `fetch()` requires HTTP, not `file://`, so a local
> server is needed to run WASM in the browser.


### open

Open the page in your default browser after starting the server.
Implies `-Xserve` (which implies `-Xhtml`).
Only valid with `js` format.

    gloat app.ys -o app.js -Xopen

The implication chain: `-Xopen` → `-Xserve` → `-Xhtml`.


### prune

Prune unused `clojure.core` and YAMLScript runtime functions from
the compiled output, producing smaller binaries.
Applies to binary builds (`bin`, `lib`, `wasm`, `js`, `dir`).

    gloat app.ys -o app -Xprune
    gloat app.ys -o app.wasm -Xprune


### report

Write a binary size analysis report.
Applies to binary builds (`bin`, `lib`, `wasm`, `js`).

    gloat app.ys -o app -Xreport
    gloat app.ys -o app -Xreport=out.md
    gloat app.ys -o app -Xreport=keep
    gloat app.ys -o app -Xreport=keep+out.md
    gloat app.ys -o app -Xreport=html
    gloat app.ys -o app -Xreport=report.html
    gloat app.ys -o app -Xreport=open
    gloat app.ys -o app -Xreport=keep+report.html

By default, the report is written to `report.md` (Markdown) and the
unstripped binary (needed for symbol analysis) is deleted afterward.
Use `=keep` to save the unstripped binary as `<output>-unstripped`,
or `=filename.md` to write the report to a specific path.
Use `=html` or `=filename.html` for an HTML report with sortable
table columns.
Use `=open` to generate an HTML report and open it in a browser
(implies `html`).
Combine options with `+`.
The report includes source files, section breakdown, category analysis,
top packages, and top symbols by size.


### serve

Start a local HTTP server after building.
Implies `-Xhtml`.
Only valid with `js` format.

    gloat app.ys -o app.js -Xserve
    gloat app.ys -t js -Xserve

An explicit output creates persistent sibling files, such as `app.js`
and `app.html`.
Without `-o`, the second command creates `app/index.js` and
`app/index.html`, then serves this URL:

    http://localhost:8000/app/index.html

The files remain after the server stops.
Add arguments to the URL query, for example `?3` or `?one,two`.


## Options

```
-o, --out ...    Output file or directory
-f, --force      Overwrite existing output files

-t, --to ...     Output format (inferred from -o; see --formats)
--formats        List available output formats

--ns ...         Override namespace
--module ...     Go module name (e.g., github.com/user/project)

-E, --engine ... Compilation engine: glj, graalvm, jolt, lgvm, lglvm, or lgl (default: glj)
--engines        List available compilation engines
-O, --optimize ... GraalVM optimization level: 0, 1, 2, 3, b or s (default: 1)

--platform ...   Cross-compile (e.g., linux/amd64; see --platforms)
--platforms      List available cross-compilation platforms

-X, --ext ...    Enable a processing extension (see --extensions)
--extensions     List available processing extensions

-r, --run        Compile and run (pass program args after --)
-T, --time       With --run: print the run time (not compile) to stderr

--repl           Start REPL client; see 'man gloat-repl'
--nrepl          Start nREPL server; see 'man gloat-repl'
--srepl          Start socket REPL server; see 'man gloat-repl'
--deps ...       Path to gljdeps.edn (Go module deps; AOT or REPL)
--classpath ...  Classpath for REPL load paths (e.g. . or src:test)

-C, --color      Syntax highlight Clojure code
-F, --fmt        Format Clojure code (GLOAT_FMT; default: zprint)
-w, --width ...  Width for --fmt formatting

--shell          Start a sub-shell or run a command (-- cmd...)
--shell-all      Like --shell but install all dev tools

--complete ...   Generate shell completion script (bash, fish, zsh)
--which ...      Print path to command that gloat uses: go, glj, etc

-v, --verbose    Print timing for each compilation step
-q, --quiet      Suppress progress messages

--upgrade        Upgrade gloat (use --upgrade=v1.2.3 to pin a version)
--reset          Remove all cached dependencies and reinstall

-h, --help       Show this help
--version        Show version
```

## Formatting and Coloring Clojure Code

`-F` / `--fmt` formats one Clojure input path with zprint by default and writes
plain text to standard output. It reads standard input when the path is `-` or
omitted:

```bash
gloat -F foo.clj
gloat --fmt - < foo.clj
curl -s https://example.com/code.clj | gloat -F
gloat -F - <(curl -s https://example.com/code.clj)
```

When standard output is an interactive terminal and `less` is available,
formatted output is displayed with `less -rFRX`. Redirected and piped output is
written directly without invoking a pager. Set `GLOAT_CLJ_PAGER` to a complete
pager command, or to `none` or `0` to disable automatic paging.

Set `GLOAT_FMT` to use a different complete stdin-to-stdout formatter command.
Commands beginning with `cljfmt` or `zprint` are installed automatically;
other commands must already be on `PATH`:

```bash
GLOAT_FMT='cljfmt fix -' gloat -F foo.clj
GLOAT_FMT='cljfmt --function-arguments-indentation zprint fix -' \
  gloat -F foo.clj
```

cljfmt also loads `.cljfmt.edn` or `cljfmt.edn` from the current directory or
its parents.

Use `-w` / `--width` to set the default zprint formatter's width. It requires
`--fmt` and cannot be combined with `GLOAT_FMT`; put formatter-specific options
directly in the `GLOAT_FMT` command:

```bash
gloat -F -w 40 foo.clj
gloat -FCw40 foo.clj
```

`-C` / `--color` writes the input using the same ANSI syntax highlighting and
rainbow brackets as the Glojure REPL. Coloring is always enabled, including
when output is redirected or piped:

```bash
gloat -C foo.clj
gloat --color - < foo.clj
```

Interactive color output is also displayed with `less -rFRX` when available.
Explicit pipes and redirects bypass the automatic pager.

The options can be combined in either order. Formatting always happens before
coloring:

```bash
gloat -FC foo.clj
gloat --color --fmt foo.clj
```

These commands do not change the input file.

Compiler commands also read standard input when their source path is omitted.
For example, these commands are equivalent:

```bash
gloat -t clj -
gloat -t clj
```


## Shell Completion

Gloat provides tab completion for all shells.
Completions are automatically loaded when you source `.rc` from bash, zsh or
fish.

To manually generate or reload completions:

```bash
# Bash
eval "$(gloat --complete=bash)"

# Zsh
eval "$(gloat --complete=zsh)"

# Fish
gloat --complete=fish | source
```

Completions provide:
- All command-line options (short and long forms)
- Available values for `--to` (output formats)
- Available values for `--platform` (cross-compilation targets)
- Available values for `--ext` (processing extensions)
- File completion for source files (`.ys`, `.clj`, `.glj`)
- File completion for `--out` output paths
- Directory completion for `--repl` build directory
- File completion for `--deps` (`.edn` files)


## The Gloat Shell

The Makefile is set up so that you don't need to install any dependencies.
They get installed the first time they are needed by a rule invoked by a `make`
command that you run.

However, these tools are only accessible inside the Makefile; to the rules that
get run when you use `make` commands.
In other words, they are NOT available for you to run directly in your shell.

Sometimes you want to run these commands like `go`, `glj`, `ys` and `bb`
directly in your shell.
Gloat provides two shell variants:

* `gloat --shell` — Starts a subshell with the core tools (bb, glj, go)
  plus `wasmtime` on PATH.
  This is the everyday variant for compiling and running programs.

* `gloat --shell-all` — Like `--shell` but also installs all developer tools
  (ys, gh, go-md2man, shellcheck, brotli, etc.).
  Use this when you need the full development environment.

Your shell prompt will be prefixed with `(gloat) ` so that you know you are in
the subshell.

To leave this environment and get back to the shell that you started in, just
press Ctrl-D or run the `exit` command.

Both variants also support running a single command without starting an
interactive shell, using `--` followed by the command:

```bash
# Run a command string via bash -c (single argument)
gloat --shell -- 'glj --version'

# Run a command with separate arguments (direct exec)
gloat --shell -- glj --version

# Use --shell-all for commands that need dev tools
gloat --shell-all -- go-md2man --help
```


## The Glojure REPL

`gloat --repl` starts an interactive [Glojure](
https://github.com/glojurelang/glojure)
REPL with full access to Go packages.
Unlike typical Clojure REPLs, this one features full vi and emacs editing with
multiline support, namespace-aware tab completion with descriptive menus, smart
2-space indentation, Ctrl+Z job control with clean terminal restore, Ctrl+R
reverse history search, bracketed paste, and Ctrl+C interrupt of long-running
evaluations.

See [doc/gloat-repl.md](doc/gloat-repl.md) or `man gloat-repl` for the
full reference.

```bash
gloat --repl            # Start REPL (auto-detects ./gljdeps.edn)
gloat --repl=mydir      # Use mydir/ as the REPL build directory
```


### REPL Build Directory

Without a deps file or explicit build directory, `gloat --repl` runs `glj`
in the current directory and creates no build files.

When Go dependencies are involved, the REPL needs a Go module directory to
bootstrap dependencies and generate import glue code. The build directory is
resolved in this priority order:

1. `--repl=dir` — explicit directory
2. `GLOAT_REPL=dir` — environment variable
3. `./gljrepl/` — auto-selected when `./gljdeps.edn` is present in the
   current directory
4. Shared cache — fallback for explicit deps files that are not tied to the
   current directory


### External Go Dependencies

To make Go packages available in the REPL, declare them in a `gljdeps.edn`
file:

```clojure
{:deps {github.com:yaml:go-yaml  {:mvn/version "v3.0.1"}
        github.com:google:uuid   {:mvn/version "v1.6.0"}}}
```

The deps file is located via `--deps`, `GLOAT_GLJDEPS`, or auto-detection of
`./gljdeps.edn` in the current directory.
Process substitution works too, for one-off experiments:

```bash
gloat --repl --deps=<(echo '{:deps {github.com:yaml:go-yaml {:mvn/version "v3.0.1"}}}')
```

On first run, `glj` fetches the declared packages with `go get`, generates
import glue code, and re-launches itself with the new packages on the load
path.
Subsequent runs in the same build directory skip the fetch if versions match.


## Advanced Configuration

### Locating Commands

`gloat --which=CMD` prints the absolute path of a command after setting up
Gloat's tool PATH. Use commas to resolve more than one command. It is intended
for scripting:

```bash
glj=$(gloat --which=glj)
"$glj" --nrepl=.nrepl-port

gloat --which=glj,go,ys
```

If Gloat-managed tools have not yet been installed, gloat will install them
first; any install output is suppressed so the captured value is just the path.
A tool that Gloat manages, such as `glj`, `go` or `lg`, resolves to the version
Gloat pins even when another version is on PATH; other commands, such as `git`,
come from PATH.

### Resetting Dependencies

If your cached dependencies become corrupted or you want a clean reinstall,
run:

```bash
gloat --reset
```

This removes the `.cache/` directory entirely (binaries, build artifacts,
REPL working dirs).
The next invocation of gloat will reinstall all dependencies from scratch.

### Upgrading or Pinning a Version

Move to the latest released version:

```bash
gloat --upgrade
```

Pin (or roll back) to a specific version. Gloat will switch the checkout,
clear `.cache/`, and reinstall the dependencies that pair with that release
(including the matching GLJ version) before the upgrade command exits:

```bash
gloat --upgrade=v1.2.3
```

If your clone has uncommitted changes, `--upgrade` will refuse and ask you
to stash or commit them first.

### Building Glojure from Source

By default, gloat downloads a pre-built `glj` binary from GitHub releases.
If a pre-built binary is not available for your platform, or you need to test
unreleased Glojure changes, you can build `glj` from source.

Set `GLOJURE_FROM_SOURCE` as an environment variable:

```bash
export GLOJURE_FROM_SOURCE=true
```

### Using a Local Glojure Checkout

To develop gloat against a local glojure checkout (e.g. to test
unreleased changes), set `GLOJURE_DIR` to the path of your local
glojure repository:

```bash
export GLOJURE_DIR=~/src/glojure
```

This tells gloat to use your local glojure for `go mod replace`
directives and to build `glj` from that directory.
Combined with `make repl`, this builds glj from your local checkout
and starts a REPL with it:

```bash
make repl
```


## Environment Variables

| Variable | Description |
|----------|-------------|
| `GLOJURE_DIR` | Path to a local glojure checkout for development. |
| `GLOAT_GLJDEPS` | Path to a `gljdeps.edn` file for `--repl`. Equivalent to `--deps=`. |
| `GLOAT_FMT` | Complete stdin-to-stdout command used by `--fmt` (default: `zprint`). |
| `GLOAT_MODULE` | Go module name for compiled output. Equivalent to `--module`. |
| `GLOAT_NAMESPACE` | Namespace override for compiled output. Equivalent to `--ns`. |
| `GLOAT_CLJ_PAGER` | Pager command for interactive `--fmt` and `--color` output (default: `less -rFRX`; `none` or `0` disables). |
| `GLOAT_REPL` | Default build directory for `--repl`. Overridden by `--repl=dir`. |
| `GLOAT_SHELL` | Preferred shell for `--shell` when the parent shell cannot be detected (default: `bash`). |
| `GLOAT_X_PRUNE` | Set to any non-empty value to enable the `prune` extension without `-Xprune`. |


## See Also

* **gloat-repl**(1) -- full REPL reference (`man gloat-repl`)


## Copyright and License

Copyright 2026 - Ingy dot Net

MIT License - See [License](License) file.

## Native shared-library files

For Glojure shared libraries, set `GLOAT_EXTRA_GO_MAIN_DIR` to a directory
containing handwritten `.go`, `.c`, and `.h` files.
Gloat copies those files into the generated main package and builds the whole
package with CGO enabled.
An existing generated filename, including `main.go`, causes an error.
A missing source directory also causes an error.
Other output formats do not use this setting.

Use `(def EXPORT {})` when the native files implement all public exports.
A nonempty `EXPORT` map can still generate additional functions alongside them.
This setting is separate from `GLOAT_EXTRA_GO_DIR`, which supplies a package
under the generated module's `internal/` directory.
