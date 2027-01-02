# `voltaic eval`

`voltaic eval` answers one expression with its type and, when the type has `Debug`, its
value. The work is a [`Session`](session.vlt.md), which compiles the expression with the
loaded definitions and runs it
([doc 86 §8.10](<../../../docs/86 - Voltaic 2.md#810-an-expression-is-answered-by-compiling-it>)).
Inline evaluation in the language server calls this command.

```voltaic
import std.io.Read as _

import serde_json.Value

import crate.run.usage
import crate.session.{Answer, Options, Session}
```

`EvalArgs` is the parsed command line: the expression, the session's options and
`--json`. `parse_eval_args` lets the session's options take their flags first, and
then takes one expression; a lone `-` means the expression is read from standard input.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data EvalArgs
  pub(crate) expression String
  pub(crate) options    Options
  pub(crate) json       bool

pub(crate) parse_eval_args : &[String] -> Result EvalArgs String
parse_eval_args args =
  parsed     = EvalArgs expression: String.new! options: Options.new! json: false
  expression = eval_args_from args None $ &mut parsed
  | expression is Some written = Ok (EvalArgs expression: written ...parsed)
  | _                          =
    help = usage!
    Err $ format "error: eval needs an expression\n\n{help}"

eval_args_from : &[String] -> Option String -> &mut EvalArgs -> Result (Option String) String
eval_args_from args expression parsed =
  | args is [arg, rest @ ..] =
    taken = parsed.options.take args 0
    | taken == 2 and rest is [_, after @ ..] = eval_args_from after expression parsed
    | taken > 0                              = eval_args_from rest expression parsed
    | _                                      =
      flag = arg.as_str!
      | flag == "--json"                     =
        parsed.json = true
        eval_args_from rest expression parsed
      | flag.starts_with '-' and flag != "-" =
        help = usage!
        Err $ format "error: unknown flag `{flag}`\n\n{help}"
      | expression.is_some!                  = Err $ "error: eval takes one expression; quote it".to_string!
      | _                                    = eval_args_from rest (Some $ flag.to_string!) parsed
  | _                        = Ok expression

test "takes one expression"
  args   = ["1 + 2".to_string!]
  parsed = .expect "should parse" $ parse_eval_args $ &args
  assert_eq parsed.expression "1 + 2"
  assert $ parsed.options.loads.is_empty!
  assert_eq parsed.options.session None

test "loads definitions and keeps a session"
  args   = ["--load".to_string!, "defs.vlt".to_string!, "--session".to_string!, "s".to_string!, "double 2".to_string!]
  parsed = .expect "should parse" $ parse_eval_args $ &args
  assert_eq parsed.options.loads.len! 1
  assert $ parsed.options.session.is_some!
  assert_eq parsed.expression "double 2"

test "a lone dash is the expression read from stdin"
  args   = ["-".to_string!]
  parsed = .expect "should parse" $ parse_eval_args $ &args
  assert_eq parsed.expression "-"

test "takes the json flag"
  args   = ["--json".to_string!, "1".to_string!]
  parsed = .expect "should parse" $ parse_eval_args $ &args
  assert parsed.json
  assert_eq parsed.expression "1"

test "refuses a second expression"
  args = ["1".to_string!, "2".to_string!]
  err  = .expect_err "should fail" $ parse_eval_args $ &args
  assert (err.contains "one expression") "{err}"

test "refuses no expression"
  empty : Vec String = Vec.new!
  err = .expect_err "should fail" $ parse_eval_args $ &empty
  assert (err.contains "needs an expression") "{err}"
```

`eval_command` reads the expression, opens the session and prints the answer.
`eval_json` writes it as a JSON document with `type` and `value`, or the diagnostics of
a failure. `print_answer` prints the judgement line, `- : type`, and the value under it.

```voltaic
pub(crate) eval_command : &[String] -> Result () String
eval_command args =
  parsed = parse_eval_args args
  expression =
    | parsed.expression == "-" =
      text = String.new!
      ((std.io.stdin!.read_to_string $ &mut text).map_err (e -> format "error: cannot read the expression from stdin: {e}"))?
      text
    | _                        = parsed.expression.clone!
  session = parsed.options.open!
  | parsed.json = ~eval_json (&session) (&expression)
  | _           =
    answer = (session.evaluate $ &expression)?
    print_answer "-" $ &answer
    Ok ()

eval_json : &Session -> &str -> Result () String
eval_json session expression =
  | session.evaluate expression is Ok answer =
    value = answer.debug.clone!.map_or Value.Null Value.String
    crate.diagnostics_json.show $ &crate.diagnostics_json.answer Vec.new! (vec ("type", Value.String $ answer.ty.clone!) ("row", Value.String $ answer.row.clone!) ("value", value))
    Ok ()
  | session.evaluate expression is Err text  =
    found = session.found.replace $ Vec.new!
    entries : Vec Value = (found.iter!.map crate.diagnostics_json.diagnostic_json).collect!
    extra =
      | entries.is_empty! = vec ("error", Value.String text)
      | _                 = Vec.new!
    crate.diagnostics_json.show $ &crate.diagnostics_json.answer entries extra
    Err $ String.new!

pub(crate) print_answer : &str -> &Answer -> ()
print_answer name answer =
  print "{(answer.judgement name)}"
  | &answer.debug is Some shown = print "{shown}"
```
