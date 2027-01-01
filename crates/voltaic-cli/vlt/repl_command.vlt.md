# `voltaic repl`

`voltaic repl` reads inputs one at a time and answers each through a
[`Session`](session.vlt.md), as [`voltaic eval`](eval_command.vlt.md) answers one. An
input is a definition, which the session keeps, a value bound to a bare name, an
expression, or a command starting with `:`.

```voltaic
import std.io.{BufRead as _, IsTerminal as _, Write as _}

import crate.eval_command.print_answer
import crate.run.usage
import crate.session.{Options, Session}
```

`Input` is those four kinds, and `classify` tells them apart: a colon makes a command,
`name = …` a prompt value, text that parses as items a definition, and anything else an
expression. `bound_name` reads the name of a prompt value and declines an equation with
parameters or a comparison.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Input
  = Definition String
  | Value
    name String
    text String
  | Expression String
  | Command String

pub(crate) classify : &str -> Input
classify text =
  trimmed = text.trim!
  | trimmed.starts_with ':'                                                        = Input.Command $ trimmed.to_string!
  | bound_name text is Some name                                                   = Input.Value name: name text: text.to_string!
  | voltaic_parser.parse_source text is Ok program and not program.items.is_empty! = Input.Definition $ text.to_string!
  | _                                                                              = Input.Expression $ text.to_string!

pub(crate) bound_name : &str -> Option String
bound_name text =
  first = text.lines!.next!
  split = first.split_once '='
  name  = split.0.trim!
  rest  = split.1
  | rest.starts_with '=' or rest.starts_with '>' or name.is_empty! = None
  | _                                                              =
    mut chars = name.chars!
    | chars.next! is Some head and (head.is_ascii_lowercase! or head == '_') and chars.all (c -> c.is_ascii_alphanumeric! or c == '_') = Some $ name.to_string!
    | _                                                                                                                                = None

test "a bare name bound to a value is a prompt value"
  assert_eq (bound_name "x = 1 + 2") (Some $ "x".to_string!)
  assert_eq (bound_name "total=3") (Some $ "total".to_string!)

test "an equation with parameters is not a prompt value"
  assert_eq (bound_name "double x = x * 2") None

test "a comparison is not a binding"
  assert_eq (bound_name "x == 2") None
  assert_eq (bound_name "a => b") None

test "a command starts with a colon"
  assert_eq (classify ":quit") (Input.Command $ ":quit".to_string!)
```

`opens_block` is true for a line that continues on the next ones: one ending in `=`,
`->` or ` of`, the head of a `data`, `class` or `instance`, or a signature. The repl then
reads until an empty line.

```voltaic
pub(crate) opens_block : &str -> bool
opens_block line =
  trimmed   = line.trim_end!
  ends_open = trimmed.ends_with '=' or trimmed.ends_with "->" or trimmed.ends_with " of"
  heads     = trimmed.starts_with "data " or trimmed.starts_with "class " or trimmed.starts_with "instance " or trimmed.starts_with '@' or trimmed == "rust"
  ends_open or heads or is_signature trimmed

pub(crate) is_signature : &str -> bool
is_signature line =
  | line.split_once " : " is Some split =
    name = split.0.trim!
    not name.is_empty! and not line.contains " = " and name.chars!.all (c -> c.is_alphanumeric! or c == '_' or c == ':')
  | _                                   = false

test "a signature opens a block"
  assert $ opens_block "double : i32 -> i32"
  assert $ opens_block "f x ="
  assert $ opens_block "data Point"
  assert $ not opens_block "double 21"
  assert $ not opens_block "x = 3"
```

`parse_repl_args` takes the session's flags and nothing else.

```voltaic
pub(crate) parse_repl_args : &[String] -> Result Options String
parse_repl_args args =
  mut options = Options.new!
  (repl_args_from args $ &mut options)?
  Ok options

repl_args_from : &[String] -> &mut Options -> Result () String
repl_args_from args options =
  | args is [arg, rest @ ..] =
    taken = options.take args 0
    | taken == 0                             =
      help = usage!
      Err $ format "error: repl takes no argument `{arg}`\n\n{help}"
    | taken == 2 and rest is [_, after @ ..] = repl_args_from after options
    | _                                      = repl_args_from rest options
  | _                        = Ok ()

test "repl takes its flags and nothing else"
  args   = ["--load".to_string!, "a.vlt".to_string!]
  parsed = .expect "should parse" $ parse_repl_args $ &args
  assert_eq parsed.loads.len! 1
  stray = ["1 + 2".to_string!]
  err   = .expect_err "should fail" $ parse_repl_args $ &stray
  assert (err.contains "no argument") "{err}"
```

`repl_command` opens the session, prints a banner when standard input is a terminal,
and reads inputs until end of input or `:quit`. `handle` reports an input's error and
carries on, and `prompt` prints a prompt only to a terminal.

```voltaic
pub(crate) repl_command : &[String] -> Result () String
repl_command args =
  parsed      = parse_repl_args args
  session     = parsed.open!
  interactive = std.io.stdin!.is_terminal!
  | interactive = eprintln "voltaic repl: every input is compiled through rustc. :quit leaves, :reset forgets."
  stdin     = std.io.stdin!
  mut lines = stdin.lock!.lines!
  loop
    prompt interactive "vlt> "
    Some read = lines.next! else break
    Ok first = read else break
    | first.trim!.is_empty! = ()
    | _                     =
      mut text = first.clone!
      | opens_block $ &first =
        loop
          prompt interactive "...> "
          Some more = lines.next! else break
          Ok line = more else break
          | line.trim!.is_empty! =
            break
          text.push '\n'
          text.push_str (&line)
      quit = handle (&mut session) $ &text
      | quit =
        break
  Ok ()

handle : &mut Session -> &str -> bool
handle session text =
  | step session text is Ok quit     = quit
  | step session text is Err message =
    eprintln "{message}"
    false

prompt : bool -> &str -> ()
prompt interactive text =
  | interactive =
    std.print "{text}"
    _flushed = std.io.stdout!.flush!.ok!
```

`step` answers one input: `:quit` and `:reset`, a definition by printing its judged
signatures, and a value or an expression by printing its answer.

```voltaic
pub(crate) step : &mut Session -> &str -> Result bool String
step session text =
  | classify text is Input.Command command       =
    | command == ":quit" or command == ":q" = Ok true
    | command == ":reset"                   =
      session.definitions.clear!
      session.values.clear!
      Ok false
    | _                                     = Err $ format "error: unknown command `{command}`; the commands are :quit and :reset"
  | classify text is Input.Definition definition =
    judged = (session.define $ &definition)?
    it = judged.iter!
    loop
      Some line = it.next! else break
      print "{line}"
    Ok false
  | classify text is Input.Value { name, text }  =
    answer = session.bind (&name) (&text)
    print_answer (&name) (&answer)
    Ok false
  | classify text is Input.Expression expression =
    answer = (session.evaluate $ &expression)?
    print_answer "-" (&answer)
    Ok false
```
