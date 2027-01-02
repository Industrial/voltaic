# Running a session

This module is the process side of `voltaic dap`: it starts the debug adapter, reads
the editor and the adapter on two threads, and hands every message to the
[`Proxy`](proxy.vlt.md) from a single loop. The proxy decides what each message
becomes; nothing here looks inside one.

The picture of the three parties, and why one loop owns all the state, is
[doc 127 §3](<../../../docs/127 - 129 - Source Debugging.md#3-shape>).

```voltaic
import std.io.{BufReader, Read, Write}
import std.process.{Command, Stdio}
import std.sync.mpsc

import serde_json.Value
import voltaic_diag.Code

import crate.proxy.{Outgoing, Proxy, refusal}
import crate.wire.{read_message, write_message}
```

The adapter is `lldb-dap` unless `--adapter` or the `VOLTAIC_DAP_ADAPTER` variable
names another.

```voltaic
pub ADAPTER : &str = "lldb-dap"
pub ADAPTER_VARIABLE : &str = "VOLTAIC_DAP_ADAPTER"
```

An `Arrival` is what the two reading threads send to the loop: a message and which
side it came from, or the news that a side closed.

```voltaic
pub(crate) data Arrival
  = FromClient Value
  | FromBackend Value
  | Closed
```

`dap_command` is the subcommand's entry point. It reads the adapter's command line
from the arguments with `adapter_of`, then serves standard input and output.

```voltaic
pub dap_command : &[String] -> Result () String
dap_command args =
  adapter = adapter_of args
  input : Box (dyn Read + Send) = Box.new $ std.io.stdin!
  output = std.io.stdout!
  ~serve_with adapter.as_slice! input $ &mut output

pub(crate) adapter_of : &[String] -> Result (Vec String) String
adapter_of args =
  adapter : Vec String = Vec.new!
  gathered             = ~gather args $ &mut adapter
  | gathered is Err refused = Err refused
  | _                       =
    | adapter.is_empty! =
      chosen = (std.env.var ADAPTER_VARIABLE).unwrap_or_else (_ -> ADAPTER.to_string!)
      adapter.push chosen
    Ok adapter

gather : &[String] -> &mut Vec String -> Result () String
gather args adapter =
  | args.split_first! is Some (arg, rest) =
    | arg == "--adapter" =
      | rest.split_first! is Some (named, after) =
        adapter.push named.clone!
        ~gather after adapter
      | _                                        = Err $ "error: `--adapter` takes the program to run as the debug adapter".to_string!
    | arg == "--"        =
      adapter.extend (rest.iter!.cloned!)
      Ok ()
    | _                  = Err $ format "error: `voltaic dap` takes `--adapter <program>` and `-- <adapter arguments>`, not `{arg}`"
  | _                                     = Ok ()
```

`serve_with` takes the streams as arguments so a test can drive a session without a
terminal. It spawns the adapter with piped input and output, starts one `pump` thread
per side, and runs `relay` until either side closes. The adapter is killed and waited
for on the way out, whatever the outcome. An adapter that cannot be started is refused
with `VLT0193`, and the message says how to get one.

```voltaic
pub serve_with : &[String] -> Box (dyn Read + Send) -> &mut dyn Write -> Result () String
serve_with adapter input output =
  | adapter.is_empty! =
    unnamed = "no debug adapter was named".to_string!
    Err $ refusal Code.DebugAdapterMissing unnamed
  | _                 =
    program     = adapter[0].as_str!
    mut command = Command.new program
    command.args (adapter.iter!.skip 1)
    command.stdin Stdio.piped!
    command.stdout Stdio.piped!
    command.stderr Stdio.inherit!
    spawned = command.spawn!
    | spawned is Ok started =
      mut child = started
      | child.stdin.take! is Some taken =
        | child.stdout.take! is Some answers =
          backend = taken
          pair = mpsc.channel!
          arrivals = pair.1
          to_client = pair.0.clone!
          to_main = pair.0
          from_backend : Box (dyn Read + Send) = Box.new answers
          _client_pump = std.thread.spawn $ -> pump (input@owned) to_client true
          _backend_pump = std.thread.spawn $ -> pump (from_backend@owned) to_main false
          proxy = Proxy.new!
          | std.env.current_dir! is Ok cwd = proxy.add_root (&cwd)
          outcome = ~relay (&mut proxy) arrivals (&mut backend) output
          drop backend
          _killed = child.kill!
          _waited = child.wait!
          outcome
        | _                                  = Err $ "the debug adapter's output could not be opened".to_string!
      | _                               = Err $ "the debug adapter's input could not be opened".to_string!
    | spawned is Err e      =
      failed = format "cannot start the debug adapter `{program}`: {e}; install lldb, which ships `lldb-dap`, or name another adapter with `--adapter`"
      Err $ refusal Code.DebugAdapterMissing failed
```

`pump` is the body of a reading thread. It turns one stream into `Arrival`s and sends
`Closed` when the stream ends or a message cannot be read.

```voltaic
pub(crate) pump : Box (dyn Read + Send) -> mpsc.Sender Arrival -> bool -> ()
pump input sender from_client =
  reader = BufReader.new input
  loop
    got = read_message $ &mut reader
    Ok (Some message) = got else
      _sent = sender.send Arrival.Closed
      break
    arrival =
      | from_client = Arrival.FromClient message
      | _           = Arrival.FromBackend message
    | (sender.send arrival).is_err! =
      break
```

`relay` is the loop. It gives each arrival to the proxy and writes whatever the proxy
answers to the side each answer is addressed to. One arrival can produce several
messages, or none when the proxy is holding an event back.

```voltaic
pub(crate) relay : &mut Proxy -> mpsc.Receiver Arrival -> &mut dyn Write -> &mut dyn Write -> Result () String
relay proxy arrivals backend client =
  each = arrivals.into_iter!
  loop
    Some arrival = each.next! else break
    outgoing =
      | arrival is Arrival.FromClient message  = proxy.from_client message
      | arrival is Arrival.FromBackend message = proxy.from_backend message
      | _                                      =
        break
    sends = outgoing.into_iter!
    loop
      Some one = sends.next! else break
      | one is Outgoing.ToClient message  =
        sent = &message
        write_message client sent
      | one is Outgoing.ToBackend message =
        sent = &message
        write_message backend sent
  Ok ()
```
