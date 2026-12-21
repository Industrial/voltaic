# Debugging

`voltaic dap` puts a debugger on `.vlt` lines. It is a Debug Adapter Protocol
proxy: the editor talks to it, it talks to `lldb-dap`, and it translates between
the two through the source maps `voltaic build` and `voltaic gen` already write.
A breakpoint set on a `.vlt` line is sent to the Rust line generated from it, a
stack frame in the generated Rust comes back on its `.vlt` line, and step-over
moves one `.vlt` line at a time.

## Setup

You need three things on `PATH`: `voltaic`, `lldb-dap` (it ships with LLDB;
the repository's devenv shell provides it) and a build of your program with
debug information, which is what `cargo build` gives you by default.

### VS Code and Cursor

The extension under `editors/vscode` contributes a `voltaic` debug type. Add a
launch configuration to `.vscode/launch.json`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "voltaic",
      "request": "launch",
      "name": "Debug Voltaic",
      "program": "${workspaceFolder}/target/debug/my-program",
      "cwd": "${workspaceFolder}"
    }
  ]
}
```

Set breakpoints in the `.vlt` gutter and press F5. Two settings choose the
programs: `voltaic.debug.path` (default `voltaic`) and `voltaic.debug.adapter`
(default `lldb-dap`).

### Zed

The extension under `editors/zed` registers a debug adapter named `voltaic`.
Install it as a dev extension, then add an entry to `.zed/debug.json`:

```json
[
  {
    "label": "Debug Voltaic",
    "adapter": "voltaic",
    "request": "launch",
    "program": "$ZED_WORKTREE_ROOT/target/debug/my-program",
    "cwd": "$ZED_WORKTREE_ROOT"
  }
]
```

Set breakpoints in the `.vlt` gutter and run `debugger: start`. The extension
runs `voltaic dap` from `PATH`; `"backend": "<program>"` in the entry names
another adapter for it to run behind it.

### Any other DAP client

Neovim's `nvim-dap` and Helix run a debug adapter as a command. Give them
`voltaic dap`, with the same launch arguments as above. `voltaic dap --adapter
<program>` names another adapter, and `VOLTAIC_DAP_ADAPTER` does the same from
the environment.

## Launch options

Beside `lldb-dap`'s own (`program`, `args`, `cwd`, `stopOnEntry`, …), which are
passed through:

| Option | Default | Effect |
|---|---|---|
| `showGenerated` | `false` | show the compiler's `__vlt_` locals, marked as virtual, instead of hiding them |
| `mapRoots` | `[]` | more directories to search for source maps |

## How a position is translated

- **Breakpoints.** A breakpoint goes on the first Rust line generated from its
  `.vlt` line. A line with no code of its own — a blank line, a comment, a
  `main =` head — moves to the next line that has some, and the editor is told
  where it went. A line with nothing after it is refused with `VLT0192`.
- **Stack frames.** A frame on a Rust line generated from a `.vlt` line shows
  that line. A frame on a line the compiler wrote itself, such as a closing
  brace, shows the `.vlt` line before it. A frame in code with no map, such as
  the standard library, is left as it is.
- **Stepping.** One `.vlt` line can be several Rust lines, so step-over and
  step-in repeat the debugger's own step until the `.vlt` line changes. Columns
  are not mapped; a step is a line.
- **Locals** keep the names you wrote, because the generated Rust uses them.
  The compiler's own `__vlt_` binders are hidden unless `showGenerated` is set.

## Finding the maps

For a `.vlt` file, `voltaic dap` looks for `<name>.vrs.map` or `<name>.rs.map`
beside it, then under the working directory, the program's directory and
`mapRoots`. That includes `target/`, where a build script's `OUT_DIR` keeps the
maps `voltaic_driver::compile_dir` writes. When several builds left one, the
newest wins.

## When it refuses

| Code | Means |
|---|---|
| `VLT0191` | no source map was found for the `.vlt`: build it first |
| `VLT0192` | the line has no code, and no line after it has any |
| `VLT0193` | the debug adapter could not be started |

## Platforms

Linux is tested: a scripted session through `lldb-dap` runs in CI
(`crates/voltaic-cli/tests/dap.rs`), and what it exchanged is kept as text in
`crates/voltaic-cli/tests/dap/session.transcript`. The editor configurations
are checked for consistency and the Zed extension is compiled, but no editor
is driven through a session. macOS uses the same `lldb-dap` and is
expected to work, but is not tested. gdb's DAP mode (`gdb -i dap`) can be named
with `--adapter`; it is untried.
