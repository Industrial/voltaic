# Voltaic for Zed

A manifest, a language config, plan 41's three queries, and a small Rust crate
that tells Zed how to start `voltaic-lsp` and the debugger. Zed is
tree-sitter-native, so the grammar does the highlighting.

## Install

1. **Put `voltaic-lsp` and `voltaic` on `PATH`:**

   ```bash
   cargo install --path crates/voltaic-lsp
   cargo install --path crates/voltaic-cli
   ```

   `voltaic` is only needed for debugging, and so is `lldb-dap`, which ships
   with LLDB.

2. **Install this directory as a dev extension.** In Zed: `zed: install dev
   extension`, then pick `editors/zed/`. Zed builds the grammar from
   `[grammars.voltaic] path` — point it at this checkout's `tree-sitter-voltaic/`
   if you moved either directory. It also compiles `src/lib.rs` to WebAssembly,
   for which Zed needs a Rust installed through `rustup`.

## Debugging

The extension registers a debug adapter named `voltaic`, which is `voltaic dap`
(`www/src/reference/debugging.md`). Build the program with debug information,
then add an entry to `.zed/debug.json`:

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

Set breakpoints in a `.vlt` file's gutter and start the session with
`debugger: start`. The options are those of every other client — `args`, `env`,
`stopOnEntry`, `showGenerated`, `mapRoots` — and `debug_adapter_schemas/voltaic.json`
describes them. One is Zed's own: `"backend": "<program>"` names the adapter
`voltaic dap` runs behind it, where the default is `lldb-dap`. Only
`"request": "launch"` is supported.

## Layout

```
extension.toml                      the manifest
Cargo.toml, Cargo.lock, src/lib.rs  the code Zed compiles: the server's and the debugger's commands
debug_adapter_schemas/voltaic.json  the options of a `.zed/debug.json` entry
languages/voltaic/config.toml         suffixes, comments, indent, server
languages/voltaic/highlights.scm      copies of tree-sitter-voltaic/queries/
languages/voltaic/injections.scm
languages/voltaic/locals.scm
```

`.vlt` is claimed; `.vrs` is not. It is ordinary Rust — the compiler's whole
premise — so Zed's own Rust support handles it, and claiming it here would take
highlighting *away* from the file.

## The queries are copies, and the gate makes that safe

Zed reads its queries from inside the extension, so unlike Neovim — which is
handed the query text at setup time — there is no way to avoid a second copy.
A second copy of a file is a file that drifts.

`crates/voltaic-cli/tests/editors.rs` therefore asserts these three are
**byte-identical** to `tree-sitter-voltaic/queries/`. That is the same mechanism
the golden corpus uses: a copy is allowed when a build fails the moment it
stops matching. Re-copy with:

```bash
cp tree-sitter-voltaic/queries/*.scm editors/zed/languages/voltaic/
```

## Verified by

`editors.rs` parses `extension.toml` and `languages/voltaic/config.toml`, checks
every key against an allow-list from Zed's documented schema, asserts every
path the manifest names exists, and compares the three queries byte for byte.

`zed_debug_adapter_parts_agree` checks that the manifest's `[debug_adapters.voltaic]`,
the schema and `src/lib.rs` name the same adapter, and that every launch option
the VS Code debugger declares is in the schema. CI compiles the crate against
`zed_extension_api` (`cargo check --locked --manifest-path editors/zed/Cargo.toml`).

**That is weaker than the other clients and the tests' names say so** — they are
`zed_config_parses` and `zed_debug_adapter_parts_agree`, not `zed_works`. No gate
installs the extension into Zed, starts the language server from it or runs a
debug session in it. Plan 49 §1.4 is the ladder; doc 127 §9 is the debugger's
share of it.
