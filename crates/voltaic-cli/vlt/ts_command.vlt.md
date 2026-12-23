# `voltaic ts`

`ts_command` prints the TypeScript types and guards of a `.vlt` with the
[TypeScript backend](<../../../docs/TYPESCRIPT.md>), to standard output or to the file
`--out` names. A parse failure is refused with its diagnostics. Afterwards it reports
what was printed and every declaration that was not, with the reason, on standard error,
or as a JSON document with `--json`.

```voltaic
@!voltaic::propagate

import serde_json::Value
import voltaic_driver::diagnose

import crate::run::usage

pub(crate) ts_command : &[String] -> Result () String
ts_command args =
  parsed = parse_ts_args args
  Some path = &parsed.input else
    help = usage ()
    return Err $ format! \-> "error: ts needs a .vlt\n\n{help}"
  shown   = path.display ().to_string ()
  raw     = (std::fs::read_to_string path).map_err (\e -> format! \-> "error: cannot read {shown}: {e}")
  source  = voltaic_driver::voltaic_text path raw
  program = (voltaic_parser::parse_source $ &source).map_err (\failure -> crate::diagnostics_json::refuse (&diagnose path (&source) (&failure)) parsed.plain parsed.json)
  result  = voltaic_ts::print $ &program
  | &parsed.out is Some target =
    written = target.display ().to_string ()
    (std::fs::write target (&result.text)).map_err (\e -> format! \-> "error: cannot write {written}: {e}")
  | parsed.json                = ()
  | _                          = print! \-> "{result.text}"

  | parsed.json =
    skipped : Vec Value = (result.outcomes.iter ().filter_map (\o -> o.reason.as_ref ().map (\reason -> crate::diagnostics_json::skipped o.kind (&o.name) reason))).collect ()
    crate::diagnostics_json::show $ &crate::diagnostics_json::answer (Vec::new ()) (vec! \-> crate::diagnostics_json::output (&parsed.out) (&result.text) \-> ("printed", Value::from $ result.printed ()) \-> ("not_printed", Value::Array skipped))
    return Ok ()
  eprintln! \-> "{(ts_summary (&result))}"
  Ok ()
```

`ts_summary` is that report.

```voltaic
pub(crate) ts_summary : &voltaic_ts::Printed -> String
ts_summary result =
  mut out = format! \-> "ts: {(.printed result)} printed, {(.skipped result)} not printed"
  mut it = (&result.outcomes).into_iter ()
  loop
    Some outcome = it.next () else break
    | &outcome.reason is Some reason = out.push_str (&format! \-> "\n  not printed: {outcome.kind} {outcome.name}: {reason}")
    | &outcome.reason is None        = ()
  out
```

`TsArgs` is the parsed command line: the input, the output, `--plain` and `--json`.
`parse_ts_args` reads it and refuses an unknown flag or an `--out` with no path.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data TsArgs
  pub(crate) input (Option PathBuf)
  pub(crate) out   (Option PathBuf)
  pub(crate) plain bool
  pub(crate) json  bool

pub(crate) parse_ts_args : &[String] -> Result TsArgs String
parse_ts_args args =
  mut input : Option PathBuf = None
  mut out : Option PathBuf = None
  mut plain = false
  mut json = false
  mut wants_out = false

  mut it = args.into_iter ()
  loop
    Some arg = it.next () else break
    | wants_out =
      out := Some $ PathBuf::from arg
      wants_out := false
      continue

    | arg.as_str () is "--out"                      =
      wants_out := true
    | arg.as_str () is "--plain"                    =
      plain := true
    | arg.as_str () is "--json"                     =
      json := true
    | arg.as_str () is flag && flag.starts_with '-' =
      help = usage ()
      return Err $ format! \-> "error: unknown flag `{flag}`\n\n{help}"
    | arg.as_str () is path                         =
      input := Some $ PathBuf::from path

  | wants_out =
    return Err $ String::from "error: --out needs a path"

  Ok (TsArgs {
    input,
    out,
    plain,
    json,
  })

test "reads an input and an output"
  parsed = .expect "should parse" $ parse_ts_args $ &[String::from "a.vlt", String::from "--out", String::from "a.ts"]
  assert_eq! \-> parsed.input \-> Some $ PathBuf::from "a.vlt"
  assert_eq! \-> parsed.out \-> Some $ PathBuf::from "a.ts"

test "refuses an unknown flag"
  err = .expect_err "should fail" $ parse_ts_args $ &[String::from "a.vlt", String::from "--prelude"]
  assert! \-> err.contains "unknown flag `--prelude`" \-> "{err}"
```
