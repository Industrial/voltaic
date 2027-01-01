# `voltaic lift`

`voltaic lift` turns a Rust file into a `.vlt` with `voltaic_lift`. By default the result
is built back to Rust in process and compared with the input, and `--unverified` skips
that round trip; `--idiomatic` asks for the more idiomatic spelling, which needs it. The
crate and its limits are [doc 129](<../../../docs/129 - 131 - Voltaic Lift.md>).

```voltaic
import serde_json.Value

import crate.run.usage
```

`lift_command` reads the input, lifts it to the file `--out` names or to standard
output, and reports what was lifted. With `--check` a lift that does not build back to
the same Rust is an error. `lift_json` writes the same outcome as a JSON document: each
construct kept in a `rust` block is a `LiftKept` warning, and an unverified result a
`LiftUnverified` diagnostic.

```voltaic
pub(crate) lift_command : &[String] -> Result () String
lift_command args =
  parsed = parse_lift_args args
  | &parsed.input is Some path =
    shown  = path.display!.to_string!
    source = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
    target =
      | &parsed.out is Some file = file.clone!
      | _                        = path.with_extension "vlt"
    lifted = ~voltaic_lift.lift_as (&source) (&target) (not parsed.unverified) parsed.idiomatic
    | parsed.json = lift_json parsed (&shown) lifted
    | _           =
      result = lifted.map_err (e -> format "error[{(code_text voltaic_diag.Code.LiftInput)}]: {shown}: {e}")
      | &parsed.out is Some file =
        written = file.display!.to_string!
        (std.fs.write file (&result.text)).map_err (e -> format "error: cannot write {written}: {e}")
      | _                        = std.print "{result.text}"
      eprintln "{(report (&shown) (&result))}"
      | parsed.check and not result.verified = Err $ format "error[{(code_text voltaic_diag.Code.LiftUnverified)}]: {shown}: the lifted file does not build to the same Rust"
      | _                                    = Ok ()
  | _                          =
    help = usage!
    Err $ format "error: lift needs a .rs file\n\n{help}"

lift_json : &LiftArgs -> &str -> Result voltaic_lift.Lifted String -> Result () String
lift_json parsed shown lifted =
  | lifted is Err reason =
    crate.diagnostics_json.show $ &crate.diagnostics_json.answer (vec $ crate.diagnostics_json.located (code_text voltaic_diag.Code.LiftInput) "error" reason shown 1 1) Vec.new!
    Err $ String.new!
  | lifted is Ok result  =
    | &parsed.out is Some file =
      written = file.display!.to_string!
      (std.fs.write file (&result.text)).map_err (e -> format "error: cannot write {written}: {e}")
    failed = parsed.check and not result.verified
    severity =
      | failed = "error"
      | _      = "warning"
    found : Vec Value = (result.hatches.iter!.map (h -> crate.diagnostics_json.located (code_text voltaic_diag.Code.LiftKept) "warning" (format "kept {h.what} in a `rust` block: {h.reason}") shown h.line h.column)).collect!
    | result.verified           = ()
    | &result.note is Some note = found.push (crate.diagnostics_json.located (code_text voltaic_diag.Code.LiftUnverified) severity (format "the round trip does not hold: {note}") shown 1 1)
    | _                         = found.push (crate.diagnostics_json.located (code_text voltaic_diag.Code.LiftUnverified) severity "the round trip does not hold".to_string! shown 1 1)
    crate.diagnostics_json.show $ &crate.diagnostics_json.answer found (vec (crate.diagnostics_json.output (&parsed.out) (&result.text)) ("items", Value.from result.items) ("kept", Value.from result.kept) ("verified", Value.Bool result.verified))
    | failed = Err $ String.new!
    | _      = Ok ()
```

`report` is the human summary: items lifted, items kept whole in `rust` blocks, each
construct kept inline with its position, and whether the round trip held.

```voltaic
pub(crate) report : &str -> &voltaic_lift.Lifted -> String
report shown result =
  out = format "lift: {result.items} item(s), {result.kept} kept whole in `rust` blocks, {(result.hatches.len!)} kept in all"
  it = result.hatches.iter!
  loop
    Some hatch = it.next! else break
    out.push_str (&format "\nwarning[{(code_text voltaic_diag.Code.LiftKept)}]: {shown}:{hatch.line}:{hatch.column}: kept {hatch.what} in a `rust` block: {hatch.reason}")
  | result.verified           = out.push_str "\nlift: the lifted file builds to the same Rust"
  | &result.note is Some note = out.push_str (&format "\nwarning[{(code_text voltaic_diag.Code.LiftUnverified)}]: {shown}: the round trip does not hold: {note}")
  | _                         = out.push_str (&format "\nwarning[{(code_text voltaic_diag.Code.LiftUnverified)}]: {shown}: the round trip does not hold")
  out
```

`LiftArgs` is the parsed command line, and `parse_lift_args` reads it. `--idiomatic`
with `--unverified` is refused.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data LiftArgs
  pub(crate) input      (Option PathBuf)
  pub(crate) out        (Option PathBuf)
  pub(crate) check      bool
  pub(crate) unverified bool
  pub(crate) idiomatic  bool
  pub(crate) json       bool

pub(crate) parse_lift_args : &[String] -> Result LiftArgs String
parse_lift_args args =
  mut parsed = LiftArgs input: None out: None check: false unverified: false idiomatic: false json: false
  wants_out  = (args.iter!.try_fold false (wants arg -> lift_arg arg wants $ &mut parsed))?
  | parsed.idiomatic and parsed.unverified = Err $ String.from "error: --idiomatic needs the round trip, so it cannot be combined with --unverified"
  | wants_out                              = Err $ String.from "error: --out needs a path"
  | _                                      = Ok parsed

lift_arg : &String -> bool -> &mut LiftArgs -> Result bool String
lift_arg arg wants_out parsed =
  | wants_out                                    =
    parsed.out = Some $ PathBuf.from arg
    Ok false
  | arg.as_str! is "--out" or "-o"               = Ok true
  | arg.as_str! is "--unverified"                =
    parsed.unverified = true
    Ok false
  | arg.as_str! is "--idiomatic"                 =
    parsed.idiomatic = true
    Ok false
  | arg.as_str! is "--check"                     =
    parsed.check = true
    Ok false
  | arg.as_str! is "--json"                      =
    parsed.json = true
    Ok false
  | arg.as_str! is flag and flag.starts_with '-' =
    help = usage!
    Err $ format "error: unknown flag `{flag}`\n\n{help}"
  | _                                            =
    parsed.input = Some $ PathBuf.from arg
    Ok false

test "reads an input, an output and the check flag"
  parsed = .expect "should parse" $ parse_lift_args $ &[String.from "a.rs", String.from "--out", String.from "a.vlt", String.from "--check"]
  assert_eq parsed.input (Some $ PathBuf.from "a.rs")
  assert_eq parsed.out (Some $ PathBuf.from "a.vlt")
  assert parsed.check

test "refuses an output flag with no path"
  err = .expect_err "should fail" $ parse_lift_args $ &[String.from "a.rs", String.from "--out"]
  assert (err.contains "--out needs a path") "{err}"

code_text : voltaic_diag.Code -> String
code_text code = code.text!
```
