# TrapScript for VS Code

Support for [TrapScript](https://github.com/ysxiaixsy/cmsc-124-rust), a small scripting language
written in internet slang, in `.trap` files:

- syntax colouring, including `we out` as a deal's fallback while `we` and `out` stay ordinary names
- the TrapScript icon on `.trap` files
- `Ctrl+/` comments, bracket matching, and auto-closing quotes
- snippets: `hold`, `locked`, `spittin`, `ong`, `ongnah`, `spin`, `motion`, `deal`
- a Run button in the editor's title bar, which runs the file with the installed `trapscript` command
  in a terminal you can type into, for programs that read input with `spill`

The Run button needs TrapScript installed so that `trapscript` is on your PATH. If it's somewhere else,
set **TrapScript: Path** (`trapscript.path`) to the full path of `trapscript.exe`.
