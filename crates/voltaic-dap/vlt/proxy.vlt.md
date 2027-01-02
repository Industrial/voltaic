# Translating one message

The `Proxy` is the whole of a session's state and the only place a message is
understood. It has two entry points, `from_client` for what the editor sends and
`from_backend` for what the debug adapter sends. Each takes one message and returns
the messages to send in its place, each addressed to one side. It does no I/O, which
is what lets `crates/voltaic-dap/tests/proxy.rs` test the translation with no debugger.

Four things are translated, and everything else passes through untouched:

- breakpoints set in a Voltaic file
  ([doc 127 §4.1](<../../../docs/127 - 129 - Source Debugging.md#41-breakpoints>));
- the stack frames of a stopped thread
  ([§4.2](<../../../docs/127 - 129 - Source Debugging.md#42-stack-frames>));
- a step, which is repeated until the Voltaic line changes
  ([§4.3](<../../../docs/127 - 129 - Source Debugging.md#43-stepping>));
- locals, which lose the compiler's own `__vlt_` names
  ([§4.4](<../../../docs/127 - 129 - Source Debugging.md#44-locals>)).

```voltaic
import std.collections.HashMap
import std.path.{Path, PathBuf}

import serde_json.{Map, Value}
import voltaic_diag.Code

import crate.maps.{Mapped, Maps}
```

`GENERATED` is the prefix of a compiler-made local. `FIRST_SEQ` is where the proxy's
own request numbers start, far above any an editor uses, so a response to one of them
can be told from a response the editor is waiting for. `STEP_LIMIT` caps how often
one step is repeated.

```voltaic
pub GENERATED : &str = "__vlt_"
pub FIRST_SEQ : i64 = 1000000000
pub STEP_LIMIT : usize = 10000
```

The small types name what the proxy keeps between messages:

- an `Outgoing` is a message and the side it goes to;
- a `Placement` is where one requested breakpoint went: a line, or a refusal to report;
- a `Pending` is a request the proxy sent or rewrote, kept by sequence number so its
  response can be handled. `Swallow` marks a response to drop;
- a `Place` is a Voltaic position, the file, line and function of a top frame;
- a `Step` is a step in progress: the command to repeat, where it began, the
  `stopped` event being held back, and how many repeats so far.

```voltaic
@derive Debug Clone PartialEq
pub data Outgoing
  = ToClient Value
  | ToBackend Value

@derive Debug Clone PartialEq Eq
pub(crate) data Placement
  = Placed usize
  | Refused String

@derive Debug Clone PartialEq
pub(crate) data Pending
  = Breakpoints Value (Vec Placement)
  | StepStart i64 Value
  | StepCheck i64
  | Swallow

@derive Debug Clone PartialEq Eq
pub(crate) data Place
  pub(crate) path PathBuf
  pub(crate) line usize
  pub(crate) name String

@derive Debug Clone PartialEq
pub(crate) data Step
  pub(crate) command String
  pub(crate) origin  Place
  pub(crate) held    (Option Value)
  pub(crate) count   usize
```

`Proxy` holds the map cache, the `showGenerated` launch option, the next sequence
number, and the pending requests and steps. Its members fall into the groups the
introduction lists.

`from_client` picks out `launch` and `attach` (read by `configure` for the map roots
and options), `setBreakpoints` and `breakpointLocations` on a Voltaic file, and `next`
and `stepIn`. `from_backend` sends a response to `response`, which looks up what was
pending for it and hands it to `answered`, and an event to `event`.

`breakpoints` rewrites a request to the generated file and remembers each line's
`Placement`; `merged`, below, builds the answer the editor sees. `begin_step`,
`check_step` and `stopped` are the stepping loop. `frames`, `locate`,
`breakpoint_back` and `variables` rewrite a response or an event in place.

```voltaic
@derive Debug Clone Default
pub data Proxy
  maps           Maps
  show_generated bool
  next_seq       i64
  pending        (HashMap i64 Pending)
  steps          (HashMap i64 Step)

  pub add_root : &mut Self -> &Path -> ()
  add_root root = maps.add_root root

  pub from_client : &mut Self -> Value -> Vec Outgoing
  from_client message =
    | text_of (&message) "type" != "request" = vec $ Outgoing.ToBackend message
    | _                                      =
      command = text_of (&message) "command"
      | command == "launch" or command == "attach"                                   =
        it.configure (&message)
        vec $ Outgoing.ToBackend message
      | command == "setBreakpoints" and is_voltaic (&message)                        = it.breakpoints message
      | command == "breakpointLocations" and is_voltaic (&message)                   = vec $ Outgoing.ToClient $ it.locations (&message)
      | (command == "next" or command == "stepIn") and not by_instruction (&message) = it.begin_step message
      | _                                                                            = vec $ Outgoing.ToBackend message

  pub from_backend : &mut Self -> Value -> Vec Outgoing
  from_backend message =
    kind = text_of (&message) "type"
    | kind == "response" = it.response message
    | kind == "event"    = it.event message
    | _                  = vec $ Outgoing.ToClient message

  configure : &mut Self -> &Value -> ()
  configure message =
    show_generated = ((message.pointer "/arguments/showGenerated").and_then Value.as_bool).unwrap_or false
    | (message.pointer "/arguments/cwd").and_then Value.as_str is Some cwd                                                    = maps.add_root (Path.new cwd)
    | (message.pointer "/arguments/program").and_then Value.as_str is Some program and (Path.new program).parent! is Some dir = maps.add_root dir
    | (message.pointer "/arguments/mapRoots").and_then Value.as_array is Some listed                                          =
      each = listed.iter!
      loop
        Some one = each.next! else break
        | one.as_str! is Some root = maps.add_root (Path.new root)

  seq : &mut Self -> i64
  seq =
    | it.next_seq < FIRST_SEQ =
      next_seq = FIRST_SEQ
    it.next_seq += 1
    it.next_seq

  request : &mut Self -> &str -> Value -> Pending -> Outgoing
  request command arguments pending_local =
    seq = it.seq!
    pending.insert seq pending_local
    Outgoing.ToBackend $ object $ vec ("seq", Value.from seq) ("type", Value.from "request") ("command", Value.from command) ("arguments", arguments)

  reply : &mut Self -> &Value -> Value -> Outgoing
  reply asked body =
    seq         = it.seq!
    request_seq = ((asked.get "seq").and_then Value.as_i64).unwrap_or 0
    Outgoing.ToClient $ object $ vec ("seq", Value.from seq) ("type", Value.from "response") ("request_seq", Value.from request_seq) ("success", Value.Bool true) ("command", (asked.get "command").cloned!.unwrap_or Value.Null) ("body", body)

  breakpoints : &mut Self -> Value -> Vec Outgoing
  breakpoints message =
    path     = PathBuf.from $ source_path $ &message
    original = (message.pointer "/arguments/source").cloned!.unwrap_or Value.Null
    wanted   = requested_lines $ &message
    | maps.for_source (&path) is Some found =
      shown_path = path.display!.to_string!
      placements : Vec Placement = (wanted.iter!.map (pair -> placement (&found) pair.0 $ &shown_path)).collect!
      forwarded : Vec Value = Vec.new!
      each = wanted.iter!.zip placements.iter!
      loop
        Some pair = each.next! else break
        | pair.1 is Placement.Placed _ and found.placed pair.0.0 is Some at =
          mut one = pair.0.1.clone!
          | one.as_object_mut! is Some fields =
            fields.insert "line".to_string! (Value.from at.0)
            fields.remove "column"
          forwarded.push one
      mut rewritten = message.clone!
      generated     = found.generated.display!.to_string!
      name          = (found.generated.file_name!.map (n -> n.to_string_lossy!.to_string!)).unwrap_or_default!
      | rewritten.pointer_mut "/arguments" is Some arguments and arguments.as_object_mut! is Some fields =
        fields.insert "source".to_string! (object $ vec ("name", Value.from name) ("path", Value.from generated))
        fields.insert "breakpoints".to_string! (Value.Array forwarded)
        fields.remove "lines"
      seq = ((message.get "seq").and_then Value.as_i64).unwrap_or 0
      pending.insert seq (Pending.Breakpoints original placements)
      vec $ Outgoing.ToBackend rewritten
    | _                                          =
      shown   = path.display!
      refused = (wanted.iter!.map (_ -> Placement.Refused $ refusal Code.DebugMapMissing $ format "no source map was found for `{shown}`; build it with `voltaic build` or `voltaic gen` first")).collect!
      body    = merged (&original) refused (&[]) None
      vec $ it.reply (&message) body

  locations : &mut Self -> &Value -> Value
  locations message =
    path  = PathBuf.from $ source_path message
    first = ((message.pointer "/arguments/line").and_then Value.as_u64).unwrap_or 1
    last  = ((message.pointer "/arguments/endLine").and_then Value.as_u64).unwrap_or first
    lines =
      | maps.for_source (&path) is Some found = found.lines_between (as_usize first) (as_usize last)
      | _                                          = Vec.new!
    listed : Vec Value = (lines.into_iter!.map (line -> object $ vec ("line", Value.from line))).collect!
    body = object $ vec ("breakpoints", Value.Array listed)
    it.reply_value message body

  reply_value : &mut Self -> &Value -> Value -> Value
  reply_value asked body =
    | it.reply asked body is Outgoing.ToClient value = value
    | _                                                = Value.Null

  begin_step : &mut Self -> Value -> Vec Outgoing
  begin_step message =
    | (message.pointer "/arguments/threadId").and_then Value.as_i64 is Some thread =
      | steps.contains_key (&thread) = vec $ Outgoing.ToBackend message
      | _                                 =
        arguments = object $ vec ("threadId", Value.from thread) ("startFrame", Value.from 0) ("levels", Value.from 1)
        vec $ it.request "stackTrace" arguments (Pending.StepStart thread message)
    | _                                                                            = vec $ Outgoing.ToBackend message

  response : &mut Self -> Value -> Vec Outgoing
  response message =
    request_seq = ((message.get "request_seq").and_then Value.as_i64).unwrap_or 0
    | pending.remove (&request_seq) is Some pending_local = it.answered pending_local message
    | _                                                        =
      command    = text_of (&message) "command"
      translated = message
      | command == "stackTrace" = it.frames (&mut translated)
      | command == "variables"  = it.variables (&mut translated)
      vec $ Outgoing.ToClient translated

  answered : &mut Self -> Pending -> Value -> Vec Outgoing
  answered pending_local message =
    | pending_local is Pending.Swallow                         = Vec.new!
    | pending_local is Pending.Breakpoints original placements =
      returned : Vec Value = ((message.pointer "/body/breakpoints").and_then Value.as_array).cloned!.unwrap_or_default!
      mapped = maps.for_source (&PathBuf.from (((original.get "path").and_then Value.as_str).unwrap_or ""))
      mut answer = message.clone!
      body = merged (&original) placements returned.as_slice! $ mapped.as_ref!
      | answer.as_object_mut! is Some fields = fields.insert "body".to_string! body
      vec $ Outgoing.ToClient answer
    | pending_local is Pending.StepStart thread request        =
      | it.top_place (&message) is Some origin = steps.insert thread (Step command: (text_of (&request) "command") origin: origin held: None count: 0)
      vec $ Outgoing.ToBackend request
    | pending_local is Pending.StepCheck thread                = it.check_step thread (&message)

  check_step : &mut Self -> i64 -> &Value -> Vec Outgoing
  check_step thread message =
    | (steps.get (&thread)).cloned! is Some step =
      here  = it.top_place message
      again = here.as_ref!.is_some_and (p -> *p == step.origin) or here.is_none! and it.in_mapped_file message
      | again and step.count < STEP_LIMIT =
        | steps.get_mut (&thread) is Some live =
          live.count += 1
        arguments = object $ vec ("threadId", Value.from thread)
        vec $ it.request (&step.command) arguments Pending.Swallow
      | _                                 =
        steps.remove (&thread)
        (step.held.into_iter!.map Outgoing.ToClient).collect!
    | _                                               = Vec.new!

  event : &mut Self -> Value -> Vec Outgoing
  event message =
    name   = text_of (&message) "event"
    thread = (message.pointer "/body/threadId").and_then Value.as_i64
    | name == "stopped" and thread.is_some_and (t -> steps.contains_key (&t))                           = it.stopped (thread.unwrap_or 0) message
    | name == "continued" and thread.is_some_and (t -> (steps.get (&t)).is_some_and (s -> s.count > 0)) = Vec.new!
    | _                                                                                                      =
      | name == "exited" or name == "terminated" = steps.clear!
      mut translated = message
      | name == "breakpoint" and translated.pointer_mut "/body/breakpoint" is Some breakpoint = it.breakpoint_back breakpoint
      vec $ Outgoing.ToClient translated

  stopped : &mut Self -> i64 -> Value -> Vec Outgoing
  stopped thread message =
    reason = ((message.pointer "/body/reason").and_then Value.as_str).unwrap_or ""
    | reason != "step" =
      steps.remove (&thread)
      vec $ Outgoing.ToClient message
    | _                =
      | steps.get_mut (&thread) is Some live =
        live.held = Some message
      arguments = object $ vec ("threadId", Value.from thread) ("startFrame", Value.from 0) ("levels", Value.from 1)
      vec $ it.request "stackTrace" arguments (Pending.StepCheck thread)

  top_place : &mut Self -> &Value -> Option Place
  top_place message =
    frame  = (message.pointer "/body/stackFrames/0")?
    path   = PathBuf.from $ ((frame.pointer "/source/path").and_then Value.as_str)?
    line   = as_usize ((frame.get "line").and_then Value.as_u64)?
    name   = (((frame.get "name").and_then Value.as_str).unwrap_or "").to_string!
    mapped = maps.for_generated (&path)
    shown  = mapped.line_of line
    Some (Place path: mapped.source line: shown name: name)

  in_mapped_file : &mut Self -> &Value -> bool
  in_mapped_file message =
    | (message.pointer "/body/stackFrames/0/source/path").and_then Value.as_str is Some path = (maps.for_generated (Path.new path)).is_some!
    | _                                                                                      = false

  frames : &mut Self -> &mut Value -> ()
  frames message =
    | (message.pointer_mut "/body/stackFrames").and_then Value.as_array_mut is Some listed =
      each = listed.iter_mut!
      loop
        Some frame = each.next! else break
        it.locate frame
      ()
    | _                                                                                    = ()

  locate : &mut Self -> &mut Value -> ()
  locate frame =
    | (frame.pointer "/source/path").and_then Value.as_str is Some path =
      | maps.for_generated (Path.new path) is Some mapped =
        line = as_usize $ ((frame.get "line").and_then Value.as_u64).unwrap_or 0
        | mapped.line_of line is Some shown =
          | frame.as_object_mut! is Some fields =
            fields.insert "line".to_string! (Value.from shown)
            fields.insert "column".to_string! (Value.from 1)
            fields.remove "endLine"
            fields.remove "endColumn"
            fields.insert "source".to_string! (source_object $ &mapped.source)
            ()
          | _                                   = ()
          ()
        | _                                 = ()
        ()
      | _                                                      = ()
      ()
    | _                                                                 = ()

  breakpoint_back : &mut Self -> &mut Value -> ()
  breakpoint_back breakpoint =
    | (breakpoint.pointer "/source/path").and_then Value.as_str is Some path =
      | maps.for_generated (Path.new path) is Some mapped =
        line = as_usize $ ((breakpoint.get "line").and_then Value.as_u64).unwrap_or 0
        | breakpoint.as_object_mut! is Some fields =
          | mapped.line_of line is Some shown = fields.insert "line".to_string! (Value.from shown)
          fields.remove "column"
          fields.insert "source".to_string! (source_object $ &mapped.source)
          ()
        | _                                        = ()
        ()
      | _                                                      = ()
      ()
    | _                                                                      = ()

  variables : &mut Self -> &mut Value -> ()
  variables message =
    | (message.pointer_mut "/body/variables").and_then Value.as_array_mut is Some listed =
      | not show_generated =
        listed.retain (v -> not is_generated v)
        ()
      | _                       =
        each = listed.iter_mut!
        loop
          Some one = each.next! else break
          | is_generated one and one.as_object_mut! is Some fields = fields.insert "presentationHint".to_string! (object $ vec ("kind", Value.from "virtual"))
        ()
      ()
    | _                                                                                  = ()
```

The free functions below are the parts with no state. `refusal` writes a diagnostic
line with its code, for the messages an editor shows. `placement` and `merged` are the
two halves of a breakpoint answer. The rest read one field out of a message or build
a small JSON object.

```voltaic
pub Proxy.new : Self
Proxy.new = Proxy.default!

pub refusal : Code -> String -> String
refusal code message =
  shown = code.text!
  format "error[{shown}]: {message}"

placement : &Mapped -> usize -> &str -> Placement
placement found line shown =
  | found.placed line is Some _ = Placement.Placed line
  | _                           = Placement.Refused $ refusal Code.DebugLineUnmapped $ format "line {line} of `{shown}` has no generated code, and neither has any line after it"

merged : &Value -> Vec Placement -> &[Value] -> Option (&Mapped) -> Value
merged original placements returned mapped =
  out : Vec Value = Vec.new!
  answers         = returned.iter!
  each = placements.into_iter!
  loop
    Some placement = each.next! else break
    | placement is Placement.Refused message =
      out.push (object $ vec ("verified", Value.Bool false) ("message", Value.from message) ("source", original.clone!))
      ()
    | placement is Placement.Placed line     =
      asked      = mapped.and_then (m -> m.placed line)
      planned    = (asked.map (a -> a.1)).unwrap_or line
      unanswered = object $ vec ("verified", Value.Bool false)
      mut one    = answers.next!.cloned!.unwrap_or unanswered
      reached    = ((one.get "line").and_then Value.as_u64).map as_usize
      shown =
        | reached.is_some! and mapped.is_some! = (mapped.and_then (m -> m.line_of (reached.unwrap_or 0))).unwrap_or planned
        | _                                    = planned
      | one.as_object_mut! is Some fields =
        fields.insert "line".to_string! (Value.from shown)
        fields.remove "column"
        fields.remove "endLine"
        fields.remove "endColumn"
        fields.insert "source".to_string! original.clone!
      out.push one
  object $ vec ("breakpoints", Value.Array out)

requested_lines : &Value -> Vec (usize, Value)
requested_lines message =
  | (message.pointer "/arguments/breakpoints").and_then Value.as_array is Some listed = (listed.iter!.map (b -> (as_usize $ ((b.get "line").and_then Value.as_u64).unwrap_or 0, b.clone!))).collect!
  | (message.pointer "/arguments/lines").and_then Value.as_array is Some listed       = (listed.iter!.map (l -> (as_usize $ l.as_u64!.unwrap_or 0, object $ vec ("line", l.clone!)))).collect!
  | _                                                                                 = Vec.new!

is_voltaic : &Value -> bool
is_voltaic message = (source_path message).ends_with ".vlt" or (source_path message).ends_with ".vlt.md"

by_instruction : &Value -> bool
by_instruction message = (message.pointer "/arguments/granularity").and_then Value.as_str == Some "instruction"

is_generated : &Value -> bool
is_generated variable = ((variable.get "name").and_then Value.as_str).is_some_and (n -> n.starts_with GENERATED)

source_path : &Value -> String
source_path message = (((message.pointer "/arguments/source/path").and_then Value.as_str).unwrap_or "").to_string!

source_object : &Path -> Value
source_object path =
  name = (path.file_name!.map (n -> n.to_string_lossy!.to_string!)).unwrap_or_default!
  object $ vec ("name", Value.from name) ("path", Value.from $ path.display!.to_string!)

text_of : &Value -> &str -> String
text_of message key = (((message.get key).and_then Value.as_str).unwrap_or "").to_string!

as_usize : u64 -> usize
as_usize n = (usize.try_from n).unwrap_or usize.MAX

pub(crate) object : Vec (&str, Value) -> Value
object fields =
  mut map = Map.new!
  each = fields.into_iter!
  loop
    Some pair = each.next! else break
    map.insert pair.0.to_string! pair.1
  Value.Object map
```
