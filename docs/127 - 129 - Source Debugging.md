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

The program was `crates/voltaic-cli/tests/dap/stepping.vlt`, built with `voltaic build`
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
  Linux only; without an `lldb-dap` that answers `--version` it prints why and passes.
- `crates/voltaic-dap/tests/proxy.rs` — the translation, message by message, with no
  debugger: breakpoints both ways, frames, hiding and showing generated locals, the step
  loop's repeats, `breakpointLocations`, and the three refusals.
- CI installs Ubuntu's `lldb` and names its `lldb-dap` through `VOLTAIC_DAP_ADAPTER`,
  failing the step if none is found, so the session cannot silently skip there.

## 8. Not done, and why

- **Zed.** A Zed debug adapter is registered from a compiled extension
  (`debug_adapters` plus Rust code that returns the binary), not from configuration; the
  `editors/zed` extension has no Rust today. Left for its own change.
- **Neovim and Helix** need no code: `nvim-dap` and Helix run an adapter command, and the
  book page says which. No configuration file is committed for them.
- **macOS** is expected to work through the same `lldb-dap` and is not tested.
- **gdb's DAP mode** is reachable with `--adapter gdb -- -i dap` and untried.
- **Columns** (ruling 2): a step is a line. A `.vlt` line holding two statements is one
  stop.
- **An editor recording** (the ticket's REVIEW evidence) cannot be made from this session;
  the scripted session is the evidence here.
