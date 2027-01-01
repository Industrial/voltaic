# Running inline evaluations

`Evaluations` runs the candidates [`evaluate`](evaluate.vlt.md) chooses and keeps what
they answered. A save sends the candidates that may run on save and have no outcome yet
to a worker thread, which runs `voltaic eval` on each in turn under one time limit for
the batch. Outcomes are cached by key, so an unchanged binding is not run again. The
server reads the cache for inlay hints, code lenses and hover. The mechanism and its
limits are [doc 113 §4](<../../../docs/113 - 115 - Inline Evaluation.md#4-mechanism-and-limits>), and the cache is
[§6](<../../../docs/113 - 115 - Inline Evaluation.md#6-the-cache>).

```voltaic
import std.fs.File
import std.process.{Child, Command, Stdio}
import std.sync.atomic.{AtomicU64, AtomicUsize, Ordering}
import std.sync.mpsc
import std.thread.JoinHandle
import std.time.Instant

import crossbeam_channel.Sender as Outbox
import lsp_server.{Message, Request, RequestId}
import lsp_types.{CodeLens, Command as LensCommand, Hover, HoverContents, InlayHint, InlayHintLabel, InlayHintTooltip, Position, Range, Uri}

import crate.evaluate.{Candidate, Outcome, candidates, lock_of, read_output, without_main}
import crate.serve.{offset_of, path_of, position_of}
```

`COMMAND` is the command a code lens runs, `TIMEOUT_MS` the default limit for a batch,
and `REFRESH` the request that asks the client to fetch inlay hints again.

```voltaic
pub(crate) COMMAND : &str = "voltaic.evaluate"
pub(crate) TIMEOUT_MS : u64 = 2000
pub(crate) REFRESH : &str = "workspace/inlayHint/refresh"
```

`Settings` is read from the client's `initializationOptions.inlineEvaluation`:
evaluation is on unless it is turned off or the workspace is not trusted, the limit and
the command can be set, and `refresh` records whether the client accepts a refresh
request. The default command is the `voltaic` beside the server's own binary, or the
one on `PATH`.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Settings
  pub(crate) enabled bool
  pub(crate) timeout Duration
  pub(crate) command (Vec String)
  pub(crate) refresh bool

pub(crate) Settings.read : &serde_json.Value -> Self
Settings.read params =
  enabled = (flag params "/initializationOptions/inlineEvaluation/enabled").unwrap_or true
  trusted = (flag params "/initializationOptions/inlineEvaluation/trusted").unwrap_or true
  limit = ((params.pointer "/initializationOptions/inlineEvaluation/timeoutMs").and_then serde_json.Value.as_u64).unwrap_or TIMEOUT_MS
  listed : Vec String = (((params.pointer "/initializationOptions/inlineEvaluation/command").and_then serde_json.Value.as_array).map (words -> ((words.iter!.filter_map serde_json.Value.as_str).map str.to_string).collect!)).unwrap_or_default!
  command =
    | listed.is_empty! = default_command!
    | _                = listed
  Settings
    enabled: enabled and trusted
    timeout: Duration.from_millis limit
    command: command
    refresh: (flag params "/capabilities/workspace/inlayHint/refreshSupport").unwrap_or false

flag : &serde_json.Value -> &str -> Option bool
flag params at = (params.pointer at).and_then serde_json.Value.as_bool

default_command : Vec String
default_command =
  beside = std.env.current_exe!.ok!.and_then (exe -> exe.parent!.map (dir -> dir.join "voltaic"))
  | &beside is Some path and path.is_file! = vec $ path.display!.to_string!
  | _                                      = vec $ "voltaic".to_string!

test "evaluation is on by default, for two seconds"
  settings = Settings.read $ &serde_json.Value.Null
  assert settings.enabled
  assert_eq settings.timeout (Duration.from_millis TIMEOUT_MS)
  assert $ not settings.refresh

test "an untrusted workspace turns evaluation off"
  @voltaic::allow unwrap
  params : serde_json.Value = .expect "the probe is JSON" $ serde_json.from_str "{{\"initializationOptions\": {{\"inlineEvaluation\": {{\"trusted\": false}}}}}}"
  assert $ not (Settings.read $ &params).enabled

test "the limit and the command are configurable"
  @voltaic::allow unwrap
  params : serde_json.Value = .expect "the probe is JSON" $ serde_json.from_str "{{\"initializationOptions\": {{\"inlineEvaluation\": {{\"timeoutMs\": 500, \"command\": [\"sh\", \"stub.sh\"]}}}}, \"capabilities\": {{\"workspace\": {{\"inlayHint\": {{\"refreshSupport\": true}}}}}}}}"
  settings = Settings.read $ &params
  assert_eq settings.timeout (Duration.from_millis 500)
  assert_eq settings.command (vec "sh".to_string! "stub.sh".to_string!)
  assert settings.refresh
```

A `Job` is one batch: the round it belongs to, the document's text, the directory to
run in, and the candidates. A run ends `Finished` with an outcome, `Expired` at the
limit, or `Cancelled` by a newer round.

```voltaic
pub(crate) data Job
  pub(crate) round  u64
  pub(crate) source String
  pub(crate) dir    PathBuf
  pub(crate) wanted (Vec Candidate)

pub(crate) data Ran
  = Finished Outcome
  | Expired
  | Cancelled
```

`Evaluations` holds the shared cache, the current round, the job channel and its
worker, the keys each document had at its last save, and the scratch directory the
worker writes into. With evaluation off it has no channel, and every member answers
nothing.

- `saved` drops the cached outcomes of keys the document no longer has, and submits
  the candidates that run on save and have no outcome, or timed out last time.
- `commanded` runs one named binding, the code lens's command, with any hoisted text
  appended to the document.
- `submit` starts a new round, which cancels the one before, and sends the job.
- `outcomes` pairs each candidate of the document with its cached outcome.
- `hints`, `lenses` and `annotated` show them: a hint after each evaluated binding in
  range, an *Evaluate* lens on each binding that does not run on save, and the full
  outcome added to the hover over a binding.

```voltaic
pub(crate) data Evaluations
  cache   (Arc (Mutex (HashMap u64 Outcome)))
  current (Arc AtomicU64)
  jobs    (Option (mpsc.Sender Job))
  worker  (Option (JoinHandle ()))
  known   (HashMap Uri (Vec u64))
  root    PathBuf

  pub(crate) saved : &mut Self -> &Uri -> &str -> ()
  saved uri source =
    | jobs.is_none! = ()
    | _                  =
      plan           = candidates source (&lock_of (&path_of uri))
      keys : Vec u64 = (plan.iter!.map (c -> c.key)).collect!
      previous       = (known.insert uri.clone! keys.clone!).unwrap_or_default!
      mut wanted     = Vec.new!
      mut held       = cache.lock!.unwrap_or_else std.sync.PoisonError.into_inner
      gone = previous.iter!
      loop
        Some key = gone.next! else break
        | not keys.contains key = held.remove key
      each = plan.into_iter!
      loop
        Some one = each.next! else break
        | one.auto and (held.get (&one.key)).is_none_or (o -> *o == Outcome.TimedOut) = wanted.push one
      drop held
      it.submit uri source wanted

  pub(crate) commanded : &Self -> &Uri -> &str -> &str -> ()
  commanded uri source name =
    | jobs.is_none! = ()
    | _                  =
      plan = candidates source (&lock_of (&path_of uri))
      wanted : Vec Candidate = (plan.into_iter!.filter (c -> c.name == name)).collect!
      | wanted.is_empty! = ()
      | _                =
        hoisted : String = (wanted.iter!.map (c -> c.hoisted.as_str!)).collect!
        it.submit uri (&format "{source}{hoisted}") wanted

  submit : &Self -> &Uri -> &str -> Vec Candidate -> ()
  submit uri source wanted =
    round = current.fetch_add 1 Ordering.SeqCst + 1
    | wanted.is_empty!                 = ()
    | jobs.as_ref! is Some sender =
      document = path_of uri
      dir =
        | document.parent!.is_some_and Path.is_dir = document.parent!.map_or root.clone! Path.to_path_buf
        | _                                        = root.clone!
      _sent = sender.send (Job round: round source: source.to_string! dir: dir wanted: wanted)
    | _                                = ()

  outcomes : &Self -> &str -> &Uri -> Vec (Candidate, Outcome)
  outcomes source uri =
    | jobs.is_none! = Vec.new!
    | _                  =
      plan = candidates source (&lock_of (&path_of uri))
      held = cache.lock!.unwrap_or_else std.sync.PoisonError.into_inner
      (plan.into_iter!.filter_map (c -> (held.get (&c.key)).cloned!.map (o -> (c, o)))).collect!

  pub(crate) hints : &Self -> &str -> &Uri -> Range -> Vec InlayHint
  hints source uri within =
    low   = offset_of source within.start
    high  = offset_of source within.end
    found = Vec.new!
    it1 = (it.outcomes source uri).into_iter!
    loop
      Some pair = it1.next! else break
      | pair.0.at < low or pair.0.at > high = ()
      | _                                   = found.push (InlayHint
        position: position_of source pair.0.at
        label: InlayHintLabel.String $ pair.1.label!
        kind: None
        text_edits: None
        tooltip: Some $ InlayHintTooltip.String $ pair.1.full!
        padding_left: Some true
        padding_right: None
        r#data: None)
    found

  pub(crate) lenses : &Self -> &str -> &Uri -> Vec CodeLens
  lenses source uri =
    | jobs.is_none! = Vec.new!
    | _                  =
      plan  = candidates source (&lock_of (&path_of uri))
      found = Vec.new!
      each = plan.into_iter!
      loop
        Some one = each.next! else break
        | one.auto = ()
        | _        =
          at = position_of source one.at
          found.push (CodeLens
            range: Range start: (Position line: at.line character: 0) end: at
            command: Some (LensCommand
              title: "Evaluate".to_string!
              command: COMMAND.to_string!
              arguments: Some $ vec (serde_json.Value.String $ uri.as_str!.to_string!) (serde_json.Value.String one.name))
            r#data: None)
      found

  pub(crate) annotated : &Self -> Option Hover -> &str -> &Uri -> Position -> Option Hover
  annotated found source uri at =
    shown  = found?
    hover  = shown
    offset = offset_of source at
    each = (it.outcomes source uri).into_iter!
    loop
      Some pair = each.next! else break
      | offset < pair.0.item.0 or offset > pair.0.item.1   = ()
      | &mut hover.contents is HoverContents.Markup markup = markup.value.push_str (&format "\n\n```\n{(pair.1.full!)}\n```")
    Some hover
```

`Evaluations::start` makes a scratch directory name unique to the process and the
instance, and spawns `work` unless evaluation is off.

```voltaic
pub(crate) Evaluations.start : Outbox Message -> Settings -> Self
Evaluations.start outbox settings =
  n       = NEXT.fetch_add 1 Ordering.Relaxed
  pid     = std.process.id!
  root    = std.env.temp_dir!.join (format "voltaic-lsp-{pid}-{n}")
  cache   = Arc.new $ Mutex.new $ HashMap.new!
  current = Arc.new $ AtomicU64.new 0
  | not settings.enabled = Evaluations cache: cache current: current jobs: None worker: None known: HashMap.new! root: root
  | _                    =
    pair   = mpsc.channel!
    shared = Arc.clone $ &cache
    rounds = Arc.clone $ &current
    chosen = settings
    dir    = root.clone!
    queue  = pair.1
    handle = std.thread.spawn $ -> work (queue@owned) outbox shared rounds chosen dir
    Evaluations
      cache: cache
      current: current
      jobs: Some pair.0
      worker: Some handle
      known: HashMap.new!
      root: root
```

Dropping `Evaluations` cancels the running round, closes the channel, joins the worker
and removes the scratch directory.

```voltaic
instance Drop Evaluations
  drop : &mut Self -> ()
  drop it =
    it.current.fetch_add 1 Ordering.SeqCst
    drop $ it.jobs.take!
    | it.worker.take! is Some handle =
      _joined = handle.join!
    _removed = (std.fs.remove_dir_all $ &it.root).ok!

rust """
  pub(crate) static NEXT: AtomicUsize = AtomicUsize::new(0);
"""
```

`work` takes each job that is still the current round, runs its batch, and, if the
round is still current, stores the outcomes and asks the client to refresh its hints
when it can.

```voltaic
work : mpsc.Receiver Job -> Outbox Message -> Arc (Mutex (HashMap u64 Outcome)) -> Arc AtomicU64 -> Settings -> PathBuf -> ()
work queue outbox cache current settings root =
  it = queue.into_iter!
  loop
    Some job = it.next! else break
    | current.load Ordering.SeqCst != job.round = ()
    | _                                         =
      found = batch (&job) settings root $ &current
      | current.load Ordering.SeqCst != job.round = ()
      | _                                         =
        mut held = cache.lock!.unwrap_or_else std.sync.PoisonError.into_inner
        each = found.into_iter!
        loop
          Some pair = each.next! else break
          held.insert pair.0 pair.1
        drop held
        | settings.refresh =
          _sent = outbox.send (Message.Request (Request
            id: RequestId.from $ format "voltaic-evaluate-{job.round}"
            method: REFRESH.to_string!
            params: serde_json.Value.Null))
```

`batch` writes the document, without `main`, to the scratch directory and runs each
candidate in turn. After the first that hits the limit, the rest are recorded as timed
out without running, and a cancelled run ends the batch.

```voltaic
batch : &Job -> &Settings -> &Path -> &AtomicU64 -> Vec (u64, Outcome)
batch job settings root current =
  deadline = Instant.now! + settings.timeout
  loaded   = root.join "document.vlt"
  found    = Vec.new!
  written  = (std.fs.create_dir_all root).and_then (_ -> std.fs.write (&loaded) (without_main $ &job.source))
  | written is Err e =
    each = job.wanted.iter!
    loop
      Some one = each.next! else break
      found.push (one.key, Outcome.Failed $ format "cannot write the document for evaluation: {e}")
    found
  | _                =
    expired   = false
    cancelled = false
    each = job.wanted.iter!
    loop
      Some one = each.next! else break
      | cancelled = ()
      | expired   =
        found.push (one.key, Outcome.TimedOut)
        ()
      | _         =
        ran = run job settings root (&loaded) (&one.name) deadline current
        | ran is Ran.Finished outcome = found.push (one.key, outcome)
        | ran is Ran.Expired          =
          found.push (one.key, Outcome.TimedOut)
          expired = true
        | ran is Ran.Cancelled        =
          cancelled = true
    found
```

`run` starts `voltaic eval --session <dir> --load <document> <name>` in the document's
directory, with its output captured to files, and polls it every ten milliseconds until
it exits, the round changes, or the limit passes. `polled` is one poll: how the run
ended, or nothing while it is still running.

```voltaic
run : &Job -> &Settings -> &Path -> &Path -> &str -> Instant -> &AtomicU64 -> Ran
run job settings root loaded name deadline current =
  | settings.command.first! is Some program =
    out_path = root.join "stdout"
    err_path = root.join "stderr"
    | (File.create $ &out_path) is Ok out =
      | (File.create $ &err_path) is Ok err =
        mut command = Command.new program
        command.args (settings.command.iter!.skip 1)
        command.args (["eval", "--session"])
        command.arg (root.join "session")
        command.arg "--load"
        command.arg loaded
        command.arg name
        command.current_dir (&job.dir)
        command.stdin Stdio.null!
        command.stdout (Stdio.from out)
        command.stderr (Stdio.from err)
        spawned = command.spawn!
        | spawned is Ok started =
          mut child = started
          loop
            | polled (&mut child) job deadline current (&out_path) (&err_path) is Some ran =
              break ran
        | spawned is Err e      = Ran.Finished $ Outcome.Failed $ format "cannot run `{program}`: {e}"
      | _                                   = Ran.Finished $ Outcome.Failed $ "cannot capture the evaluation's errors".to_string!
    | _                                   = Ran.Finished $ Outcome.Failed $ "cannot capture the evaluation's output".to_string!
  | _                                       = Ran.Finished $ Outcome.Failed $ "no command to evaluate with".to_string!

polled : &mut Child -> &Job -> Instant -> &AtomicU64 -> &Path -> &Path -> Option Ran
polled child job deadline current out_path err_path =
  | current.load Ordering.SeqCst != job.round =
    _ = child.kill!
    _ = child.wait!
    Some Ran.Cancelled
  | Instant.now! >= deadline                  =
    _ = child.kill!
    _ = child.wait!
    Some Ran.Expired
  | _                                         =
    waited = child.try_wait!
    | waited is Ok None          =
      std.thread.sleep $ Duration.from_millis 10
      None
    | waited is Ok (Some status) = Some $ Ran.Finished $ concluded status.success! out_path err_path
    | waited is Err e            = Some $ Ran.Finished $ Outcome.Failed $ format "cannot wait for the evaluation: {e}"
```

`concluded` reads the captured output of a run that succeeded, and the captured errors
of one that did not.

```voltaic
concluded : bool -> &Path -> &Path -> Outcome
concluded succeeded out_path err_path =
  | succeeded = read_output $ &(std.fs.read_to_string out_path).unwrap_or_default!
  | _         =
    complaint = (std.fs.read_to_string err_path).unwrap_or_default!
    Outcome.Failed $ complaint.trim!.to_string!
```
