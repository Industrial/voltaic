# The background rustc pass

A save publishes two passes of diagnostics. The provisional one, Voltaic's own and
Lattice's, is published at once by [`serve`](serve.vlt.md). The rustc pass, which builds
the generated Rust, is slow, so it runs here on a worker thread: a save queues a job, the
job waits out a debounce, and when rustc answers the worker publishes the combined set
for the document. A newer save or a change cancels the job for the same document. The
design is [doc 109 §6](<../../../docs/109 - 111 - The Query Layer.md#6-slice-3-the-language-server-publishes-both-passes>).

```voltaic
import std::str::FromStr
import std::sync::mpsc
import std::sync::mpsc::RecvTimeoutError
import std::thread::JoinHandle
import std::time::{Duration, Instant}

import crossbeam_channel::Sender as Outbox
import lsp_server::{Connection, Message, Notification}
import lsp_types::notification::Notification as NotificationTrait
import lsp_types::notification::{DidChangeTextDocument, DidCloseTextDocument, DidOpenTextDocument, DidSaveTextDocument, PublishDiagnostics}
import lsp_types::{Diagnostic, PublishDiagnosticsParams, Uri}
import voltaic_driver::RustcPass

import crate::serve::{Documents, labelled, path_of, publish}
```

`DEBOUNCE_MS` is the wait after a save before rustc starts. The three labels name the
source of each published diagnostic: `voltaic-lattice` for a provisional finding of the
inference engine, `voltaic` for the compiler's own, and `rustc` for the build.

```voltaic
pub(crate) const DEBOUNCE_MS : u64 = 300
pub(crate) const LATTICE : &str = "voltaic-lattice"
pub(crate) const RUSTC : &str = "rustc"
pub(crate) const VOLTAIC : &str = "voltaic"
```

A `Job` is what the server sends the worker: a document, and its saved text, or `None`
when the document changed or closed and its pending check should be dropped. A
`Waiting` job holds the text until its debounce is due. A `Running` one holds the
provisional diagnostics beside the rustc pass started for them.

```voltaic
pub(crate) data Job
  uri    Uri
  source (Option String)

data Waiting
  uri    Uri
  source String
  due    Instant

data Running
  uri     Uri
  source  String
  lattice (Vec voltaic_diag::Diagnostic)
  pass    RustcPass
```

`Checks` is the server's handle on the worker: the sending end of the job channel and
the worker's thread. `saved` queues a check of the saved text and `changed` cancels
whatever is pending for the document.

```voltaic
pub(crate) data Checks
  jobs   (Option (mpsc::Sender Job))
  worker (Option (JoinHandle ()))

  pub(crate) saved : &Self -> &Uri -> &str -> ()
  saved uri source = it.send uri (Some $ source.to_string ())

  pub(crate) changed : &Self -> &Uri -> ()
  changed uri = it.send uri None

  send : &Self -> &Uri -> Option String -> ()
  send uri source =
    Some sender = jobs.as_ref () else return ()
    _sent = sender.send (Job {
      uri = uri.clone (),
      source,
    })
    ()
```

`Checks::start` opens the channel and spawns `work` with the outbox the server writes
its messages to.

```voltaic
pub(crate) Checks::start : Outbox Message -> Duration -> Self
Checks::start outbox debounce =
  pair   = mpsc::channel ()
  queue  = pair.1
  handle = std::thread::spawn $ move \-> work queue outbox debounce
  Checks {
    jobs = Some pair.0,
    worker = Some handle,
  }
```

Dropping `Checks` closes the channel, which ends the worker, and joins its thread.

```voltaic
instance Drop Checks
  drop : &mut Self -> ()
  drop it =
    drop $ it.jobs.take ()
    | it.worker.take () is Some handle =
      _joined = handle.join ()
    ()
```

`Checks::debounce` reads `initializationOptions.check.debounceMs` from the client's
parameters and falls back to `DEBOUNCE_MS`.

```voltaic
pub(crate) Checks::debounce : &serde_json::Value -> Duration
Checks::debounce params = Duration::from_millis $ ((params.pointer "/initializationOptions/check/debounceMs").and_then serde_json::Value::as_u64).unwrap_or DEBOUNCE_MS

test "the rustc pass waits about three hundred milliseconds"
  assert_eq! \-> Checks::debounce $ &serde_json::Value::Null \-> Duration::from_millis 300
```

`work` is the worker's loop, ticking every ten milliseconds. A job first removes any
waiting job and cancels any running pass for its document; a job with text then waits
until its debounce is due. A closed channel cancels every running pass and ends the
loop. Each tick it starts the jobs that are due: it runs the provisional pass, skips a
document whose provisional pass produced no Rust to build (its diagnostics are already published),
publishes a reused clean verdict when nothing rustc reads has changed since its last clean
run on the file, and otherwise starts rustc warm, keyed so that a clean answer is recorded
for the next save. It then polls each running pass, and publishes the verdict of every
one that has finished.

```voltaic
work : mpsc::Receiver Job -> Outbox Message -> Duration -> ()
work queue outbox debounce =
  mut waiting : Vec Waiting = Vec::new ()
  mut running : Vec Running = Vec::new ()
  loop
    received = queue.recv_timeout $ Duration::from_millis 10
    | received is Ok job                               =
      waiting.retain (\w -> w.uri != job.uri)
      mut each = running.iter_mut ()
      loop
        Some one = each.next () else break
        | one.uri == job.uri = one.pass.cancel ()
      running.retain (\r -> r.uri != job.uri)
      | job.source is Some source = waiting.push (Waiting {
        uri = job.uri,
        source,
        due = Instant::now () + debounce,
      })
    | received is Err (RecvTimeoutError::Timeout)      = ()
    | received is Err (RecvTimeoutError::Disconnected) =
      mut each = running.iter_mut ()
      loop
        Some one = each.next () else break
        one.pass.cancel ()
      return ()
    now = Instant::now ()
    mut ready : Vec Waiting = Vec::new ()
    mut held : Vec Waiting = Vec::new ()
    mut each = waiting.into_iter ()
    loop
      Some one = each.next () else break
      | one.due <= now = ready.push one
      | _              = held.push one
    waiting := held
    mut starting = ready.into_iter ()
    loop
      Some one = starting.next () else break
      pass    = voltaic_driver::provisional (&path_of (&one.uri)) (&one.source)
      lattice = pass.diagnostics.clone ()
      | pass.is_final () =
        continue
      key =
        | voltaic_driver::Skip::from_env () == voltaic_driver::Skip::Never = None
        | _                                                                = pass.skip_key true
      | key.as_deref ().is_some_and (\k -> voltaic_driver::is_recorded (&path_of (&one.uri)) k) =
        _sent = outbox.send (published (&one.uri) (reused (lattice.as_slice ()) (&one.source)))
        continue
      | RustcPass::start_warm pass is Ok started                                                = running.push (Running {
        uri = one.uri,
        source = one.source,
        lattice,
        pass = started.with_key key,
      })
    mut finished : Vec usize = Vec::new ()
    mut polled = running.iter_mut ().enumerate ()
    loop
      Some pair = polled.next () else break
      Some verdict = pair.1.pass.poll () else continue
      finished.push pair.0
      shown = verdict_of pair.1 verdict
      _sent = outbox.send (published (&pair.1.uri) shown)
    mut gone = finished.into_iter ().rev ()
    loop
      Some at = gone.next () else break
      running.remove at
  ()
```

`verdict_of` builds the published list. When rustc could not run, it is the
provisional diagnostics alone. Otherwise it is the provisional diagnostics that still
stand against rustc's outcome, then rustc's own, each labelled with its source.

```voltaic
verdict_of : &Running -> Result voltaic_driver::CheckOutcome String -> Vec Diagnostic
verdict_of one verdict =
  | verdict is Err _      = (one.lattice.iter ().map (\d -> labelled d (&one.source) (source_of d))).collect ()
  | verdict is Ok outcome =
    mut found : Vec Diagnostic = ((voltaic_driver::standing (one.lattice.as_slice ()) (&outcome)).iter ().map (\d -> labelled d (&one.source) (source_of d))).collect ()
    found.extend (outcome.diagnostics.iter ().map (\d -> labelled d (&one.source) RUSTC))
    found
```

`reused` is the verdict of a skipped pass: nothing rustc reads has changed since its last
clean run on the file, so rustc's verdict is clean and the provisional diagnostics that
stand against a clean build are published
([doc 143 §5](<../../../docs/143 - The Workspace and the Freeze.md#5-538--skipping-rustc>)).
`VOLTAIC_NO_SKIP=1` in the server's environment always runs rustc.

```voltaic
reused : &[voltaic_diag::Diagnostic] -> &str -> Vec Diagnostic
reused lattice source =
  clean = voltaic_driver::CheckOutcome {
    diagnostics = Vec::new (),
    failed = false,
  }
  ((voltaic_driver::standing lattice (&clean)).iter ().map (\d -> labelled d source (source_of d))).collect ()
```

`source_of` labels a diagnostic `voltaic-lattice` when it is provisional and
`voltaic` otherwise.

```voltaic
pub(crate) source_of : &voltaic_diag::Diagnostic -> &'static str
source_of diagnostic =
  | voltaic_driver::is_provisional diagnostic = LATTICE
  | _                                         = VOLTAIC
```

`published` wraps a list of diagnostics as a `textDocument/publishDiagnostics`
notification for a document.

```voltaic
pub(crate) published : &Uri -> Vec Diagnostic -> Message
published uri diagnostics =
  params = PublishDiagnosticsParams {
    uri = uri.clone (),
    diagnostics,
    version = None,
  }
  Message::Notification (Notification {
    method = PublishDiagnostics::METHOD.to_string (),
    params = (serde_json::to_value params).unwrap_or serde_json::Value::Null,
  })
```

`checked` is what the server calls for every notification. A save republishes the
provisional pass. An open or a save queues a rustc check of the document's text, and a
change or a close cancels the pending one.

```voltaic
pub(crate) checked : &Notification -> &Documents -> &Checks -> &Connection -> ()
checked notification documents checks connection =
  method  = notification.method.as_str ()
  written = (notification.params.pointer "/textDocument/uri").and_then serde_json::Value::as_str
  Some text = written else return ()
  Ok uri = Uri::from_str text else return ()
  | method == DidSaveTextDocument::METHOD =
    _published = (publish connection (&uri) documents).ok ()
  wanted = method == DidOpenTextDocument::METHOD || method == DidSaveTextDocument::METHOD
  | wanted                                                                            = checks.saved (&uri) ((documents.text (&uri)).unwrap_or_default ())
  | method == DidChangeTextDocument::METHOD || method == DidCloseTextDocument::METHOD = checks.changed (&uri)
  ()
```
