# TrapScript tools

Turns [TrapScript](https://github.com/ysxiaixsy/cmsc-124-rust) into something you install like
Python: a `trapscript` command on your PATH, and a VS Code extension for `.trap` files.

The interpreter itself lives in its own repository and is pinned here as the `interpreter/`
submodule, so this repo never changes it. To move to a newer interpreter, check out the commit you
want inside `interpreter/` and commit the submodule.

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

`installer/trapscript.iss` builds `trapscript-0.1.0-setup.exe` with [Inno Setup 6](https://jrsoftware.org/isinfo.php):

```
.\scripts\build.ps1
iscc installer\trapscript.iss
```

It installs for the current user, puts `trapscript` on the user PATH, and takes it off again when
uninstalled from Windows' Apps settings.

## VS Code extension

`vscode/` is the extension: colouring, the file icon, comments and brackets, snippets, and a Run
button. See `vscode/README.md`. Package it with `npx @vscode/vsce package --skip-license` inside
`vscode/`, then install the `.vsix` with `code --install-extension trapscript-0.1.0.vsix`.

## Releases

`.github/workflows/release.yml` builds `trapscript` for Windows, macOS (Apple silicon), and Linux, the
Windows installer, and the `.vsix`. Pushing a tag such as `v0.1.0` attaches them all to a GitHub
release. It needs this repo pushed to GitHub, and the interpreter repo to be public (or a token)
so the submodule can be checked out.

## Known gaps

- `trapscript --help` still prints its usage as `./run ...`, the course's name for the command. Changing
  it means changing the interpreter repo, which is being graded until Dec 9.
- There is no `trapscript --version` yet, for the same reason.
- The extension colours syntax but doesn't check it as you type yet.
- A file that starts with a byte-order mark (some Windows editors add one, and Windows PowerShell
  adds one when piping text) is rejected with `Unexpected character` on line 1. The fix is for the
  interpreter to skip a leading byte-order mark, which also means changing the interpreter repo.
