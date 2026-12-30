# `voltaic check --watch`

`check_watch` checks a file on every save in two passes. The provisional pass, the
compiler's and Lattice's own findings, is printed at once; the rustc pass starts after a
debounce and is cancelled by the next save. The design is
[doc 109 §5.2](<../../../docs/109 - 111 - The Query Layer.md#52-voltaic-check---watch>);
the language server runs the same two passes from
`crates/voltaic-lsp/vlt/checks.vlt.md`.

```voltaic
import std.sync.mpsc
import std.sync.mpsc.RecvTimeoutError
import std.time.{Duration, Instant}

import notify.{RecursiveMode, Watcher}
import voltaic_diag.Diagnostic
import voltaic_driver.{Provisional, RustcPass}

import crate.watch_command.{Target, is_change, is_relevant}
```

`DEBOUNCE_MS` is the wait before rustc starts, and `VOLTAIC_CHECK_DEBOUNCE_MS`
overrides it.

```voltaic
pub(crate) const DEBOUNCE_MS : u64 = 300
pub(crate) const DEBOUNCE_VARIABLE : &str = "VOLTAIC_CHECK_DEBOUNCE_MS"
```

`check_watch` watches the file's directory. A change to a Voltaic source or a sidecar
cancels the running cycle and marks the file dirty; on the next quiet tick a new cycle
begins. Every tick advances the current cycle.

```voltaic
pub(crate) check_watch : &Path -> bool -> voltaic_driver.Skip -> Result () String
check_watch input plain skip =
  target      = (Target.resolve input)?
  debounce    = Duration.from_millis $ debounce_ms!
  channel     = mpsc.channel!
  tx          = channel.0
  rx          = channel.1
  mut watcher = (notify.recommended_watcher $ event -> drop $ tx@owned.send event).map_err (e -> format "error: cannot start the file watcher: {e}")

  dir_shown = target.dir.display!.to_string!
  watched = watcher.watch (&target.dir) RecursiveMode.NonRecursive
  (watched.map_err (e -> format "error: cannot watch {dir_shown}: {e}"))?
  shown = input.display!.to_string!
  ms    = debounce.as_millis!
  eprintln "checking {shown} on every save: Lattice at once, rustc {ms} ms after the last save — press ctrl-c to stop"

  cycle = Cycle.begin input plain
  dirty = false
  loop
    received = rx.recv_timeout $ Duration.from_millis 10
    | received is Ok (Ok event)                       =
      | is_change (&event.kind) and event.paths.iter!.any (p -> is_relevant p or voltaic_driver.is_sidecar p) =
        cycle.cancel!
        dirty = true
    | received is Ok (Err e)                          = eprintln "error: the file watcher reported: {e}"
    | received is Err (RecvTimeoutError.Timeout)      =
      | dirty =
        cycle = Cycle.begin input plain
        dirty = false
    | received is Err (RecvTimeoutError.Disconnected) =
      break
    cycle.advance debounce plain skip
  Ok ()

pub(crate) debounce_ms : u64
debounce_ms = ((std.env.var DEBOUNCE_VARIABLE).ok!.and_then (v -> v.parse!.ok!)).unwrap_or DEBOUNCE_MS

test "the debounce is about three hundred milliseconds"
  assert_eq DEBOUNCE_MS 300
```

A `Cycle` is one save's check: when it began, the provisional findings, the pass
waiting for its debounce, and the rustc pass running. `advance` starts rustc once the
debounce has passed, unless nothing rustc reads has changed since its last clean run on
the file ([#538](<../../../docs/143 - The Workspace and the Freeze.md#5-538--skipping-rustc>)),
and when rustc answers prints its verdict with the provisional findings it confirmed. `Cycle::begin` reads the file, runs and prints the provisional
pass, and keeps it for rustc unless it is final.

```voltaic
data Cycle
  path    PathBuf
  saved   Instant
  lattice (Vec Diagnostic)
  pending (Option Provisional)
  running (Option RustcPass)

  cancel : &mut Self -> ()
  cancel =
    | it.running.as_mut! is Some pass = pass.cancel!
    running = None
    pending = None

  advance : &mut Self -> Duration -> bool -> voltaic_driver.Skip -> ()
  advance debounce plain skip =
    | pending.is_some! and saved.elapsed! >= debounce =
      | pending.take! is Some pass =
        key =
          | skip == voltaic_driver.Skip.Never = None
          | _                                 = pass.skip_key true
        | skip == voltaic_driver.Skip.Allowed and key.as_deref!.is_some_and (k -> voltaic_driver.is_recorded (&path) k) =
          elapsed = saved.elapsed!.as_millis!
          eprintln "rustc: clean, reused: nothing it reads has changed since its last clean run ({elapsed} ms)"
          ()
        | _                                                                                                                  =
          outcome = RustcPass.start_warm pass
          | outcome is Ok started    =
            running = Some $ started.with_key key
          | outcome is Err complaint = eprintln "{complaint}"
          ()
        ()
      | _                               = ()
    | _                                                         =
      | it.running.as_mut! is Some running_local =
        | running_local.poll! is Some verdict =
          pass    = running_local.label!.to_string!
          running = None
          elapsed = saved.elapsed!.as_millis!
          | verdict is Err complaint = eprintln "{pass}: could not answer ({elapsed} ms)\n{complaint}"
          | verdict is Ok outcome    =
            confirmed = voltaic_driver.confirmed lattice.as_slice! (&outcome)
            heading =
              | outcome.failed = "failed"
              | _              = "clean"
            eprintln "{pass}: {heading} ({elapsed} ms)"
            | not confirmed.is_empty! = eprint "{(voltaic_diag.render (&confirmed) plain)}"
          ()
        | _                                   = ()
        ()
      | _                                          = ()
      ()

Cycle.begin : &Path -> bool -> Cycle
Cycle.begin input plain =
  saved = Instant.now!
  shown = input.display!.to_string!
  read  = std.fs.read_to_string input
  | read is Err e =
    eprintln "error: cannot read {shown}: {e}"
    Cycle path: input.to_path_buf! saved: saved lattice: Vec.new! pending: None running: None
  | _             =
    source  = voltaic_driver.voltaic_text input read.unwrap_or_default!
    pass    = voltaic_driver.provisional input (&source)
    elapsed = saved.elapsed!.as_millis!
    found   = pass.diagnostics.len!
    state =
      | pass.failed    = "failed, before rustc"
      | pass.is_final! = "final"
      | _              = "provisional"
    eprintln "lattice: {found} finding(s), {state} ({elapsed} ms)"
    | not pass.diagnostics.is_empty! = eprint "{(voltaic_diag.render (&pass.diagnostics) plain)}"
    lattice = pass.diagnostics.clone!
    pending =
      | pass.is_final! = None
      | _              = Some pass
    Cycle path: input.to_path_buf! saved: saved lattice: lattice pending: pending running: None
```
