# 127 — Plan 129: Source debugging

Industrial/voltaic#43. Doc 89 row 129. Written 2026-12-20.

A breakpoint set on a `.vlt` line stops there, step-over follows `.vlt` lines, and locals
appear under their source names with the compiler's `__vlt_` binders hidden. `voltaic dap`
does it as a Debug Adapter Protocol proxy in front of `lldb-dap`, translating positions
through the per-line source maps the compiler already writes (`docs/11 - 06 - Source
Map.md`). The new crate is `voltaic-dap`, written in Voltaic.

## 1. Rulings this plan implements

The owner accepted all seven recommendations of the 2026-12-06 triage comment on #43
(ruling of 2026-12-12).

| # | Ruling | Where |
|---|---|---|
| 1 | The route is a DAP proxy, `voltaic dap`, in front of `lldb-dap`, codelldb or gdb's DAP mode; prototyped first, DWARF rewriting only if DAP fails | §2, §3 |
| 2 | Step-over repeats the debugger's `next` until the mapped `.vlt` line changes; no columns in v1 | §4.3 |
| 3 | `__vlt_` locals hidden by default; a launch option shows them, marked | §4.4 |
| 4 | A breakpoint on a line with no code moves to the next mapped line, reported `verified` with the adjusted line | §4.1 |
| 5 | A new `voltaic-dap` crate in `.vlt`, hand-written messages over `serde_json`, in `seed/GENERATION` and every crate list | §5 |
| 6 | `lldb` in `devenv.nix`; a Linux-only scripted session as a test, skipped with a message without `lldb-dap` | §6 |
| 7 | Order: the prototype and the decision, then the adapter and the test, then the editor configurations and a book page | §7 |

## 2. The prototype (wave 1)

Measured on this machine, 2026-12-20, with LLDB 21.1.8.

The program was `crates/voltaic-cli/tests/dap/stepping.vlt.md`, built with `voltaic build`
and compiled with `rustc -g` from the `.vrs`. Two questions decided the route.

**Does the generated Rust carry usable line tables?** Yes, with nothing added. `rustc`
records the `.vrs` file and its lines, so `lldb` stops on `stepping.vrs:13` and shows the
locals under the names the `.vlt` gave them (`x`, `y`, `total`), because the emitter
writes the user's names unchanged. The only thing missing is that the editor holds a
`.vlt`, not a `.vrs`.

**Can translation alone close that gap?** Yes. The map is a list of generated lines, each
naming the `.vlt` line it came from or `-` for a line the compiler wrote itself. A
breakpoint on `.vlt` line *L* goes on the first generated line whose origin is *L*, and a
frame on generated line *G* shows the origin of *G*. Both directions are table lookups
over a file the compiler already writes, and both work identically for `lldb-dap`,
codelldb and gdb's DAP mode, because the proxy sees only protocol messages.

One measurement settled §4.3. On line 16, `println! \-> "{z} {(z + 1 : i32)}"`, the
ascription lowers to a four-line block, and lldb's own `next` from the line before it
stops on Rust lines 19, 20 and 18 — three stops, all on `.vlt` line 16. A proxy that
forwarded `next` unchanged would make the user press it three times on one line.

**The decision: the DAP route.** It works, it needs no change to rustc or to the
binary, and one adapter serves VS Code, Neovim, Helix and Zed. The DWARF-rewrite route
(rewriting `.debug_line` after linking, with `gimli`) was **not** prototyped, as ruling 1
directs: it would also have served plain `gdb`/`lldb` on the command line, but it is
platform-specific (dSYM on macOS), modifies binaries, and nothing the prototype found
needed it. It stays the fallback if a future need is the command-line debugger.

## 3. Shape

```
editor ──DAP──▶ voltaic dap ──DAP──▶ lldb-dap ──▶ the program
       ◀──────              ◀──────
```

`voltaic dap` spawns the adapter (`lldb-dap` by default, `--adapter <program>` or
`VOLTAIC_DAP_ADAPTER` otherwise, with `-- <args>` passed to it), and reads both streams on
two threads into one channel. A single loop owns all state, so nothing is shared between
threads: `Proxy::from_client` and `Proxy::from_backend` each take one message and return
the messages to send. That is also what makes the translation testable without a
debugger (`crates/voltaic-dap/tests/proxy.rs`).

The proxy's own requests (§4.3) are numbered from 10⁹, so their responses cannot collide
with the editor's sequence numbers, and are consumed rather than forwarded.

## 4. What is translated

### 4.1 Breakpoints

`setBreakpoints` on a `.vlt` source is rewritten to the generated file. Each line goes to
the first generated line whose origin is the smallest mapped `.vlt` line at or after it,
so a blank line, a comment or a `main =` head (which emits nothing) moves to the next line
with code. The response is mapped back, the adjusted line reported with `verified: true`,
and the editor's own `source` object restored. A line with nothing mapped at or after it
is answered `verified: false` with `VLT0192`; a `.vlt` with no map at all is answered with
`VLT0191`, without troubling the adapter. `breakpointLocations` is answered from the map:
the `.vlt` lines in the range that have code.

`breakpoint` events from the adapter are mapped back the same way.

### 4.2 Stack frames

A `stackTrace` response's frames are mapped when their source has a map beside it
(`<file>.map`, the name `map_beside` gives). A frame on a synthetic line shows the nearest
mapped line above it, which is what a closing brace belongs to. The column becomes 1,
since there is no column mapping (ruling 2). A frame with no map — the standard library,
a dependency — passes through untouched.

### 4.3 Stepping

On `next` or `stepIn` (not `granularity: instruction`), the proxy first asks the adapter
for the thread's top frame and records its `.vlt` place: file, line and function name.
It then forwards the editor's request. When the step stops, it holds the `stopped`
event, asks for the top frame again, and either releases the event — the `.vlt` place
changed, or the frame left mapped code — or sends the same step again. A synthetic line
in a mapped file counts as the line above it, so a closing brace is stepped through. A
breakpoint or an exception during the repeats ends them and is forwarded as it is. The
repeats are capped at 10,000. `stepOut` and `continue` pass through.

### 4.4 Locals

`variables` responses drop every variable whose name begins `__vlt_`. With
`showGenerated: true` in the launch arguments they stay, marked
`presentationHint.kind: "virtual"`. The other locals need no renaming: the emitter writes
the names the `.vlt` uses.

### 4.5 Finding the maps

For a `.vlt` file the proxy looks beside it for `<name>.vrs.map` or `<name>.rs.map`, then
walks the launch's `cwd`, the program's directory, `mapRoots` and the directory `voltaic
dap` started in, to a depth of eight, skipping hidden directories and `node_modules`. A
map belongs to the `.vlt` when its header's source path, resolved, is that file, or the
file's path ends with it — which is how a build script's map in `target/…/out/`, whose
header says `src/app.vlt`, is matched. The newest match wins, for the stale `OUT_DIR`s an
old build leaves.

## 5. The crate

`crates/voltaic-dap`, `.vlt` under `vlt/`, generated `src/` ignored like every other:

| File | Holds |
|---|---|
| `wire.vlt` | `Content-Length` framing over `serde_json::Value` |
| `maps.vlt` | `Maps` (finding and caching maps) and `Mapped` (the three line queries) |
| `proxy.vlt` | `Proxy`, the translation state machine, and the refusals |
| `serve.vlt` | `dap_command`, `serve_with`: the adapter process, the two pumps and the loop |

It depends on `serde_json` and `voltaic-diag` only, and is a dependency of `voltaic-cli`
for the `dap` command, so it is published (`docs/RELEASING.md`). It is in `seed/GENERATION`
(row 129, `g2`), the workspace members and dependencies, `.gitignore`'s generated trees,
`no_comments.rs`'s list, `cli_surface.rs`'s surface and `voltaic-cli/moon.yml`'s
`dependency_sources`. `moon_project_graph`, `directory_structure` and `port` read the
crate list from the tree and needed nothing.

**No new seed.** The crate's `.vlt` uses only surface the current `seed/voltaic-g2.wasm`
parses: `./bootstrap.sh` regenerates it like the rest.

## 6. Codes

| Code | Raised when |
|---|---|
| `VLT0191` | a breakpoint is set in a `.vlt` for which no source map is found |
| `VLT0192` | a breakpoint's line has no code, and no line after it has any |
| `VLT0193` | the debug adapter cannot be started |

Each is pinned by `crates/voltaic-dap/tests/refusals/*.stderr`, which `code_coverage.rs`
reads as a corpus.

## 7. Gates

- `crates/voltaic-cli/tests/dap.rs` — the scripted session. It builds the fixture, compiles
  it with `rustc -g`, and drives `voltaic dap` with `lldb-dap` behind it: a breakpoint on a
  blank line moves and stops on the next, one past the last code is refused, step-in enters
  `add` with `main`'s frame below it, six step-overs land on six consecutive `.vlt` lines
  (one of them three Rust steps), and the locals hold `x`, `y`, `total` and no `__vlt_`.
  Two more sessions stop inside a closure over `__vlt_1`, hidden and then shown (§10), and
  the whole exchange is compared with `tests/dap/session.transcript`.
  Linux only; without an `lldb-dap` that answers `--version` it prints why and passes.
- `crates/voltaic-dap/tests/proxy.rs` — the translation, message by message, with no
  debugger: breakpoints both ways, frames, hiding and showing generated locals, the step
  loop's repeats, `breakpointLocations`, and the three refusals.
- CI installs Ubuntu's `lldb` and names its `lldb-dap` through `VOLTAIC_DAP_ADAPTER`,
  failing the step if none is found, so the session cannot silently skip there.

## 8. Not done, and why

- **Zed** was listed here until 2026-12-20; §9 is the adapter.
- **Neovim and Helix** need no code: `nvim-dap` and Helix run an adapter command, and the
  book page says which. No configuration file is committed for them.
- **macOS** is expected to work through the same `lldb-dap` and is not tested.
- **gdb's DAP mode** is reachable with `--adapter gdb -- -i dap` and untried.
- **Columns** (ruling 2): a step is a line. A `.vlt` line holding two statements is one
  stop.
- **An editor recording** (the ticket's REVIEW evidence) was not made: the work was done
  in sessions with no screen. §10 is the transcript that stands in for it, and says what a
  transcript cannot show.

## 9. The Zed adapter

Added 2026-12-20, closing the first bullet of §8.

Zed does not take a debug adapter from configuration. An extension registers one from
three parts, and `editors/zed` now has all three:

| Part | File | Holds |
|---|---|---|
| the registration | `extension.toml` | `[debug_adapters.voltaic]` and its `schema_path` |
| the schema | `debug_adapter_schemas/voltaic.json` | the launch options of a `.zed/debug.json` entry |
| the code | `src/lib.rs`, `Cargo.toml`, `Cargo.lock` | where the binary is, and the launch request |

The code is Rust against `zed_extension_api` 0.7.0, which Zed compiles to WebAssembly when
the extension is installed. It translates nothing: `get_dap_binary` answers `voltaic dap`
(the user's configured path, else `voltaic` on the worktree's `PATH`), run in the
worktree's root with the shell's environment, and passes the configuration through as the
`launch` arguments. `"backend": "<program>"` in the configuration becomes `--adapter
<program>`, which is the Zed spelling of VS Code's `voltaic.debug.adapter` setting.
`dap_request_kind` answers `launch` and refuses `attach`, which `voltaic dap` would forward
but nothing tests. `dap_config_to_scenario` builds a configuration from Zed's *new
session* dialog.

**It is hand-written Rust, and the rule that every crate is written in Voltaic does not
reach it.** That rule is about `crates/`, whose `src/` the seed regenerates. A Zed
extension is built by Zed from the directory the user points it at, so its source has to
be in the tree as Rust: a `.gitignore`d `src/` would make *install dev extension* fail on
a clean clone. The crate has its own empty `[workspace]`, so it is not a member of this
one, and its dependencies stay out of the root `Cargo.lock` and out of every moon target.

**The same change made the language server start.** `extension.toml` has declared
`[language_servers.voltaic-lsp]` since plan 49, and Zed asks the extension's code for that
server's command. With no code there was nothing to ask, and the trait's default answer is
an error. `language_server_command` now answers `voltaic-lsp` from the worktree's `PATH`.
This was not observed failing in Zed; it follows from the API, and it is recorded because
the manifest's claim was untested either way.

What is checked, weakest to strongest:

- `zed_debug_adapter_parts_agree` (`crates/voltaic-cli/tests/editors.rs`): the manifest's
  table, the schema and the code name the same adapter; every launch option VS Code's
  debugger declares is in the Zed schema; the crate is a `cdylib` outside this workspace.
- CI runs `cargo check --locked --manifest-path editors/zed/Cargo.toml`, so the code is
  compiled against Zed's API. Measured here on 2026-12-20: it checks, is clean under
  `clippy -D warnings`, and builds for `wasm32-wasip1` (273 KB). `wasm32-wasip2`, the target
  current Zed builds for, has no standard library in this devenv and was not built.
- **Not done: a session in Zed itself.** Nothing here installs the extension into a Zed
  and starts a debug session. `editors/README.md`'s ladder says the same.

## 10. The evidence

The ticket's REVIEW step asks for *the scripted session and a recording in one editor*.
The scripted session is `crates/voltaic-cli/tests/dap.rs`. The recording is replaced by a
transcript, `crates/voltaic-cli/tests/dap/session.transcript`, which the same test writes
and compares as exact text. It is three sessions through `voltaic dap` with `lldb-dap`
behind it:

1. **Breakpoints, stepping and locals** over `stepping.vlt`. A breakpoint on blank line 12
   is reported at 13 and stops there; one on line 18 is refused with `VLT0192`; step-in
   enters `add` at line 6 with `main` at 13 below it; six step-overs stop on lines 7, 13,
   14, 15, 16 and 17; and at each stop the locals are the names the `.vlt` wrote, with
   their values (`total = 7, x = 2, y = 5, z = 14` at the last).
2. **The compiler's binders, hidden.** `binders.vlt`'s line 11 is `inc = add 1`, which
   the compiler lowers to a closure over `__vlt_1`. The breakpoint stops inside that
   closure, and no local is listed.
3. **The same, with `showGenerated`.** The one local is `__vlt_1 = 5 (virtual)`.

Sessions 2 and 3 exist because session 1 could not show the hiding. Its `__vlt_t` lives
inside one `.vlt` line, a stop is always at the start of one, and so no stop there has a
generated binder in scope: *"no `__vlt_` local is listed"* held with or without the proxy.
The earlier test asserted exactly that, so it could not have told hiding from doing
nothing.

The transcript keeps what the proxy answers for and drops what varies by machine: a path
is shown as its file name, a function without its crate, and an unnamed local (a
closure's environment, whose value is an address) is left out.

What it is not: it shows the protocol, not an editor. That a gutter click becomes the
`setBreakpoints` above, and that the stop is drawn on the `.vlt` line, is the editor's
half and is not recorded. VS Code's half is the contribution in
`editors/vscode/package.json`; Zed's is §9.
