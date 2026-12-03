# TrapScript tools

Turns [TrapScript](https://github.com/ysxiaixsy/cmsc-124-rust) into something you install like
Python: a `trapscript` command on your PATH, and a VS Code extension for `.trap` files.

The interpreter itself lives in its own repository and is pinned here as the `interpreter/`
submodule, so this repo never changes it. To move to a newer interpreter, check out the commit you
want inside `interpreter/` and commit the submodule.

## Get started

### 1. Install TrapScript

Download from the [latest release](https://github.com/ysxiaixsy/trapscript-tools/releases/latest).

**Windows:** download `trapscript-<version>-setup.exe` and run it. It isn't code-signed, so Windows
SmartScreen may say "Windows protected your PC": choose **More info**, then **Run anyway**. It
installs for your user only, with no administrator rights, and puts `trapscript` on your PATH.
Uninstall it from Windows' Apps settings.

**macOS (Apple silicon):** download `trapscript-macos-arm64`, then:

```
chmod +x trapscript-macos-arm64
mkdir -p ~/.local/bin && mv trapscript-macos-arm64 ~/.local/bin/trapscript
xattr -d com.apple.quarantine ~/.local/bin/trapscript
```

The last line lets macOS run a download that isn't signed. If `~/.local/bin` isn't on your PATH,
add `export PATH="$HOME/.local/bin:$PATH"` to your shell profile.

**Linux (x86-64):** download `trapscript-linux-x64`, then:

```
chmod +x trapscript-linux-x64
mkdir -p ~/.local/bin && mv trapscript-linux-x64 ~/.local/bin/trapscript
```

Open a **new** terminal and check it's there:

```
trapscript --version
TrapScript 0.1.0
```

That's the language's version, from the interpreter. A release here can repackage the same version
of the language, so its number (v0.1.1, ...) can be ahead of it. Then start the REPL:

```
trapscript
> spittin "hello";
hello
```

Close the REPL with Ctrl+Z then Enter on Windows, or Ctrl+D on macOS and Linux.

### 2. Add the VS Code extension (optional)

In VS Code, open the Extensions view, search **TrapScript**, and click **Install**. It's
[on the Visual Studio Marketplace](https://marketplace.visualstudio.com/items?itemName=trapscript.trapscript)
as `trapscript.trapscript`. Restart VS Code if it was open before you installed TrapScript, so it
sees the new `trapscript` command. You get colouring, the TrapScript file icon, snippets, and a
▶ Run button for `.trap` files.

Without the Marketplace (VSCodium, Cursor, or offline), download `trapscript.vsix` from the same
release instead, click **⋯** at the top of the Extensions view, choose **Install from VSIX…**,
and pick the file.

### 3. Write your first program

Save this as `hello.trap`:

```
hold name = "world";
spittin "hello, " + name;

motion double(n) {
  typeshi n * 2;
}
spittin "two doubled is " + sayit(double(2));
```

Run it with the ▶ button in VS Code, or from a terminal:

```
trapscript hello.trap
```

```
hello, world
two doubled is 4
```

`hold` makes a variable, `spittin` prints, `motion` makes a function, and `typeshi` returns from
it. `sayit` turns a number into text, because TrapScript never does that for you. The full
language is described in the
[TrapScript README](https://github.com/ysxiaixsy/cmsc-124-rust#readme), and
[`examples/hustle.trap`](https://github.com/ysxiaixsy/cmsc-124-rust/blob/main/examples/hustle.trap)
is a longer program to read.

## Use it

```
trapscript hello.trap           run a program
trapscript                      start the REPL
trapscript --parse hello.trap   show the parse tree (also --tokenize and --eval)

The command is `trapscript` rather than `trap` because `trap` is a reserved word in PowerShell,
Windows' default terminal, where `trap hello.trap` is a syntax error.
```

Exit codes: `0` if the program ran, `65` if it was rejected before running, `70` for a runtime error.

## Build and install from source

Needs Rust (stable). Clone with the submodule:

```
git clone --recurse-submodules <this repo>
```

Windows (PowerShell):

```
.\scripts\build.ps1
.\install\install.ps1
```

This installs `trapscript.exe` to `%LOCALAPPDATA%\Programs\TrapScript\bin` and adds that folder to your
user PATH (no administrator rights). Open a new terminal afterwards. `-NoPath` skips the PATH change,
and `.\install\uninstall.ps1` removes both.

macOS and Linux:

```
./scripts/build.sh
./install/install.sh
```

This installs `trapscript` to `~/.local/bin` (set `PREFIX` to change it). `./install/uninstall.sh`
removes it.

## Windows installer

`installer/trapscript.iss` builds `trapscript-0.1.2-setup.exe` with [Inno Setup 6](https://jrsoftware.org/isinfo.php):

```
.\scripts\build.ps1
iscc installer\trapscript.iss
```

It installs for the current user, puts `trapscript` on the user PATH, and takes it off again when
uninstalled from Windows' Apps settings.

## VS Code extension

`vscode/` is the extension: colouring, the file icon, comments and brackets, snippets, and a Run
button. See `vscode/README.md`. Package it with `npx @vscode/vsce package --skip-license` inside
`vscode/`, then install the `.vsix` with `code --install-extension trapscript-0.1.1.vsix`.

It's published on the Visual Studio Marketplace under the publisher `trapscript`, by hand rather
than from the release workflow. To publish a change: raise `"version"` in `vscode/package.json`,
tag a release so the workflow builds `trapscript.vsix`, then upload that file at
[marketplace.visualstudio.com/manage](https://marketplace.visualstudio.com/manage) (the
extension's **⋯ → Update**). VS Code then updates everyone who installed it from the Marketplace.

## Releases

`.github/workflows/release.yml` builds `trapscript` for Windows, macOS (Apple silicon), and Linux, the
Windows installer, and the `.vsix`. Pushing a tag such as `v0.1.0` attaches them all to a GitHub
release. It needs this repo pushed to GitHub, and the interpreter repo to be public (or a token)
so the submodule can be checked out.

## Known gaps

- The extension colours syntax but doesn't check it as you type yet.
