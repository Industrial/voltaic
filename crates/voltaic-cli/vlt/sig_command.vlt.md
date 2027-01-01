# `voltaic sig`

`voltaic sig` prints the judgement Lattice infers for every definition: its type, its
effect row and its parameters' modes. Its other modes work on the same analysis: `--emit`
writes the file's `.vlt.sig` interface file, `--check` fails when one disagrees with its source, `--verify` compares written signatures with what
is inferred, `--require-signatures` fails on a published definition with no written
signature, `--semver` compares the file against an older sidecar, `--deny` fails on a
definition that carries a refused effect, `--why` explains one definition, and `--json`
lists everything as a document. `--import` is [`sig_import`](sig_import.vlt.md), and
`--deny --closure` over the dependencies is [`sig_closure`](sig_closure.vlt.md). The
sidecar is [doc 98](<../../../docs/98 - 100 - The Signature Sidecar.md>).

```voltaic
import serde_json.{Map, Value}
import voltaic_driver.voltaic_text
import voltaic_parser.parse_source

import crate.run.usage
```

`SigArgs` is the parsed command line, and `DENIABLE` the effects `--deny` accepts. An
`Agreement` tallies `--verify`: signatures checked, agreed, and the rows that differ.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data SigArgs
  pub(crate) inputs  (Vec PathBuf)
  pub(crate) why     (Option String)
  pub(crate) verify  bool
  pub(crate) emit    bool
  pub(crate) check   bool
  pub(crate) require bool
  pub(crate) against (Option PathBuf)
  pub(crate) json    bool
  pub(crate) deny    (Vec String)

pub(crate) DENIABLE : &[&str] = &["fail", "none", "async", "io", "mut", "panic", "diverge"]

@derive Debug Clone Default
pub(crate) data Agreement
  pub(crate) checked  usize
  pub(crate) agreed   usize
  pub(crate) differed (Vec (String, String, String))

  pub(crate) absorb : &Agreement -> ()
  absorb other =
    checked += other.checked
    agreed += other.agreed
    each = other.differed.iter!
    loop
      Some row = each.next! else break
      differed.push row.clone!

pub(crate) Agreement.new : Self
Agreement.new = Agreement checked: 0 agreed: 0 differed: Vec.new!
```

`parse_sig_args` reads the command line, and refuses a mode combined with another, a
`--why` with no name, and an effect outside `DENIABLE`.

```voltaic
pub(crate) parse_sig_args : &[String] -> Result SigArgs String
parse_sig_args args =
  refused : Option String = None
  inputs = Vec.new!
  why = None
  verify = false
  emit = false
  check = false
  require = false
  against = None
  json = false
  deny = Vec.new!
  index = 0
  loop
    | not (index < args.len!) =
      break
    arg = &args[index]
    | arg == "--json"               =
      json = true
      index += 1
      ()
    | arg == "--deny"               =
      | index + 1 >= args.len!                                                                                                =
        refused = Some $ "error: `--deny` needs the effects to refuse, such as `io` or `io,panic`".to_string!
        break
      | ((args[index + 1].split ',').map (named -> named.trim!)).find (effect -> not DENIABLE.contains effect) is Some effect =
        refused = Some $ format "error: `{effect}` is not an effect; `--deny` takes {(.join ", " DENIABLE)}"
        break
      | _                                                                                                                     =
        it = args[index + 1].split ','
        loop
          Some named = it.next! else break
          effect = named.trim!
          | not deny.contains (&effect.to_string!) = deny.push effect.to_string!
        index += 2
        ()
    | arg == "--require-signatures" =
      require = true
      index += 1
    | arg == "--emit"               =
      emit = true
      index += 1
    | arg == "--check"              =
      check = true
      index += 1
    | arg == "--semver"             =
      | index + 1 >= args.len! =
        refused = Some $ "error: `--semver` needs the sidecar to compare against".to_string!
        break
      | _                      =
        against = Some $ PathBuf.from $ &args[index + 1]
        index += 2
    | arg == "--verify"             =
      verify = true
      index += 1
    | arg == "--why"                =
      | index + 1 >= args.len! =
        refused = Some $ "error: `--why` needs the name of a definition".to_string!
        break
      | _                      =
        why = Some $ args[index + 1].clone!
        index += 2
    | arg.starts_with '-'           =
      help    = usage!
      refused = Some $ format "error: unknown flag `{arg}`\n\n{help}"
      break
    | _                             =
      inputs.push (PathBuf.from arg)
      index += 1
  | refused is Some message                                                                        = Err message
  | json and (why.is_some! or verify or emit or require or against.is_some!)                       = Err $ "error: `--json` lists the judgements only, and does not combine with `--why`, `--verify`, `--emit`, `--semver` or `--require-signatures`".to_string!
  | not deny.is_empty! and (json or why.is_some! or verify or emit or require or against.is_some!) = Err $ "error: `--deny` is a gate of its own, and does not combine with `--json`, `--why`, `--verify`, `--emit`, `--semver` or `--require-signatures`".to_string!
  | inputs.is_empty!                                                                               =
    help = usage!
    Err $ format "error: sig needs at least one .vlt\n\n{help}"
  | _                                                                                              = Ok (SigArgs
    inputs: inputs
    why: why
    verify: verify
    emit: emit
    check: check
    require: require
    against: against
    json: json
    deny: deny)
```

`sig_command` runs the chosen mode over its inputs.

```voltaic
pub(crate) sig_command : &[String] -> Result () String
sig_command args =
  | args.first!.is_some_and (a -> a == "--import") = ~crate.sig_import.sig_import (&args[1..args.len!])
  | _                                              =
    split  = crate.sig_closure.closure_args args
    parsed = parse_sig_args split.1.as_slice!
    | parsed.against is Some older =
      | parsed.inputs.len! != 1 = Err $ "error: `--semver` compares one .vlt against one sidecar".to_string!
      | _                       = ~semver (&parsed.inputs[0]) (&older)
    | _                            =
      | not parsed.deny.is_empty! = ~crate.sig_closure.closure_gate (~deny_gate (&parsed.inputs) (&parsed.deny)) (&parsed.deny) (&split.0)
      | parsed.require            =
        missing = 0
        it = parsed.inputs.iter!
        loop
          Some input = it.next! else break
          missing += require_one input
        | missing == 0 =
          print "every published definition carries a written signature"
          Ok ()
        | _            = Err $ format "error: {missing} published definition(s) have no written signature"
      | parsed.emit               =
        it = parsed.inputs.iter!
        loop
          Some input = it.next! else break
          emit_one input
        Ok ()
      | parsed.check              =
        stale = 0
        it = parsed.inputs.iter!
        loop
          Some input = it.next! else break
          raw = (std.fs.read_to_string input).map_err (e -> format "error: cannot read {(.display input)}: {e}")
          | (sidecar_disagreement input $ &voltaic_text input raw)? is Some found =
            eprintln "{found.message}"
            stale += 1
        | stale == 0 = Ok ()
        | _          = Err $ format "error: {stale} interface file(s) disagree with their source; run `voltaic sig --emit` on each source"
      | parsed.verify             =
        mut total = Agreement.new!
        it = parsed.inputs.iter!
        loop
          Some input = it.next! else break
          found = verify_one input
          total.absorb (&found)
        it = total.differed.iter!
        loop
          Some row = it.next! else break
          print "differs: {row.0}\n  written  {row.1}\n  inferred {row.2}"
        print "verified {total.agreed}/{total.checked} written signatures"
        Ok ()
      | parsed.json               = ~listing $ &parsed.inputs
      | _                         =
        it = parsed.inputs.iter!
        loop
          Some input = it.next! else break
          report input $ parsed.why.as_deref!
        Ok ()
```

`sidecar_path` is a source's sidecar, `<file>.sig`. `built` and the functions after it
parse a source and build its sidecar from Lattice's analysis, with the dependencies'
signatures in view, and solve again as the build does when the first solve meets a
conflict or leaves a written `_` open
([doc 92 §15](<../../../docs/92 - 94 - The Lattice Crate.md#15-requirement-types-declared-in-another-file-industrialvoltaic624-2026-12-22>)).
`write_sidecar` writes it, and `sidecar_disagreement` is the
`VLT0901` diagnostic `fmt --check` reports when a committed sidecar no longer matches its
source. `publishes` is true for a source under a `vlt/` directory, whose sidecar other
crates read.

```voltaic
pub(crate) sidecar_path : &Path -> PathBuf
sidecar_path input =
  mut shown = input.as_os_str!.to_os_string!
  shown.push ".sig"
  PathBuf.from shown

pub(crate) built : &PathBuf -> Result voltaic_lattice.Sidecar String
built input =
  shown  = input.display!.to_string!
  raw    = (std.fs.read_to_string input).map_err (e -> format "error: cannot read {shown}: {e}")
  source = voltaic_text input raw
  ~built_at input (&shown) (&source)

pub(crate) built_from : &str -> &str -> Result voltaic_lattice.Sidecar String
built_from shown source = ~built_with true (Path.new "") shown source

built_at : &Path -> &str -> &str -> Result voltaic_lattice.Sidecar String
built_at at shown source = ~built_with false at shown source

built_with : bool -> &Path -> &str -> &str -> Result voltaic_lattice.Sidecar String
built_with accepting at shown source =
  program =
    | accepting = (voltaic_parser.parse_source_accepting_self source).map_err (e -> format "error: {shown} does not parse: {e | ?}")
    | _         = (voltaic_driver.parse_at_accepting at source).map_err (e -> format "error: {shown} does not parse: {e | ?}")
  voltaic_driver.settle_members_at (&mut program) at
  found   = analysed (&program) at
  outcome = voltaic_lattice.solve_with (&found.store) (&found.known)
  settled = voltaic_driver.resettled (&program) at found outcome
  sidecar = voltaic_lattice.of_report (&settled.0) (&settled.1)
  statics = (voltaic_driver.laziness $ &program).statics
  sidecar.lazies = (statics.into_iter!.filter (name -> (sidecar.find name).is_some!)).collect!
  sidecar.exports = voltaic_driver.exported_names $ &program
  voltaic_driver.complete_interface (&mut sidecar) (&program) at
  Ok sidecar

pub(crate) analysed : &voltaic_ast.Program -> &Path -> voltaic_lattice.Report
analysed program at = voltaic_driver.sidecar_report program at

pub(crate) write_sidecar : &PathBuf -> Result () String
write_sidecar input =
  sidecar = built input
  target  = sidecar_path input
  text    = voltaic_driver.interface_text (&sidecar) input
  ((std.fs.write (&target) text).map_err (e -> format "error: cannot write {(.display target)}: {e}"))?
  Ok ()

pub(crate) sidecar_disagreement : &PathBuf -> &str -> Result (Option voltaic_diag.Diagnostic) String
sidecar_disagreement input source =
  target = sidecar_path input
  shown  = target.display!.to_string!
  | (std.fs.read_to_string $ &target) is Ok recorded =
    expected = voltaic_driver.interface_text (&built input) input
    | recorded == expected = Ok None
    | _                    = Ok $ Some $ stale_sidecar input source $ format "{shown} disagrees with its source"
  | (std.fs.read_to_string $ &target) is Err _       =
    | not publishes input = Ok None
    | _                   = Ok $ Some $ stale_sidecar input source $ format "{shown} is missing"

pub(crate) publishes : &Path -> bool
publishes input = input.parent!.is_some_and (dir -> dir.components!.any (part -> part.as_os_str! == "vlt"))

stale_sidecar : &Path -> &str -> String -> voltaic_diag.Diagnostic
stale_sidecar input source message = voltaic_diag.Diagnostic
  code: voltaic_diag.DiagnosticCode.from voltaic_diag.Code.StaleSidecar
  severity: voltaic_diag.Severity.Error
  message: message
  span: (0, 0)
  related: Vec.new!
  notes: Vec.new!
  help: Some $ "run `voltaic fmt` on this file to regenerate its sidecar".to_string!
  path: input.display!.to_string!
  source: source.to_string!
```

`emit_one` writes one sidecar. `require_one` lists each published definition with no
written signature, with the signature to write when there is one.

```voltaic
emit_one : &PathBuf -> Result () String
emit_one input =
  sidecar = built input
  (write_sidecar input)?
  target = sidecar_path input
  print "{(.display target)}: {(.len sidecar)} published"
  Ok ()

require_one : &PathBuf -> Result usize String
require_one input =
  shown   = input.display!.to_string!
  raw     = (std.fs.read_to_string input).map_err (e -> format "error: cannot read {shown}: {e}")
  source  = voltaic_text input raw
  program = (parse_source $ &source).map_err (e -> format "error: {shown} does not parse: {e | ?}")
  voltaic_driver.settle_members $ &mut program
  first   = analysed (&program) input
  solved  = voltaic_lattice.solve_with (&first.store) (&first.known)
  settled = voltaic_driver.resettled (&program) input first solved
  found   = settled.0
  outcome = settled.1
  missing = voltaic_lattice.unwritten (&found) (&outcome)
  it = missing.iter!
  loop
    Some one = it.next! else break
    at = voltaic_diag.line_col (&source) one.span.0
    eprintln "{shown}:{at.0}:{at.1}: `{one.name}` is published with no written signature"
    | &one.signature is Some written = eprintln "  write  {one.name} : {written}"
    | _                              =
      eprintln "  inferred  {one.name} : {one.inferred}"
      eprintln "  no signature to suggest: the type still has holes, which have no Rust spelling"
  Ok $ missing.len!
```

`deny_gate` gathers the sources and counts the definitions that carry a denied effect;
`deny_one` checks one file and `why_diverges` explains where a `diverge` comes from.

```voltaic
deny_gate : &[PathBuf] -> &[String] -> Result () String
deny_gate inputs denied =
  files = Vec.new!
  it = inputs.iter!
  loop
    Some input = it.next! else break
    gather input $ &mut files
  files.sort!
  shown_denied = denied.join ", "
  offending    = 0
  it = files.iter!
  loop
    Some file = it.next! else break
    offending += deny_one file denied
  | offending == 0 =
    print "{(.len files)} file(s): no definition carries {shown_denied}"
    Ok ()
  | _              = Err $ format "error: {offending} definition(s) carry an effect `--deny {shown_denied}` refuses"

gather : &PathBuf -> &mut Vec PathBuf -> ()
gather input found =
  | not input.is_dir! =
    found.push input.clone!
    ()
  | _                 =
    | std.fs.read_dir input is Ok entries =
      it = entries.flatten!
      loop
        Some entry = it.next! else break
        path = entry.path!
        | path.is_dir! or voltaic_driver.is_voltaic (&path) = gather (&path) found
      ()
    | _                                   = ()
    ()

deny_one : &PathBuf -> &[String] -> Result usize String
deny_one input denied =
  shown   = input.display!.to_string!
  raw     = (std.fs.read_to_string input).map_err (e -> format "error: cannot read {shown}: {e}")
  source  = voltaic_text input raw
  program = (parse_source $ &source).map_err (e -> format "error: {shown} does not parse: {e | ?}")
  voltaic_driver.settle_members $ &mut program
  found     = analysed (&program) input
  unfounded = voltaic_lattice.witnesses_with (&program) $ found.receivers!.as_slice!
  offending = 0
  it = found.definitions.iter!
  loop
    Some definition = it.next! else break
    held  = definition.row.effects!
    named = ((held.iter!.filter (e -> denied.contains (&e.label!.to_string!))).map (e -> e.to_string!)).collect! : Vec String
    | named.is_empty! = ()
    | _               =
      offending += 1
      at = voltaic_diag.line_col (&source) definition.span.0
      eprintln "{shown}:{at.0}:{at.1}: `{definition.name}` has {(.join " + " (.as_slice named))}, which `--deny` refuses"
      eprintln "  row  {definition.name} ! {definition.row}"
      | named.contains (&"diverge".to_string!) = why_diverges (&source) unfounded.as_slice! $ &definition.name
  Ok offending

why_diverges : &str -> &[voltaic_lattice.Witness] -> &str -> ()
why_diverges source unfounded name =
  told = 0
  it = unfounded.iter!
  loop
    Some witness = it.next! else break
    | witness.function != name = ()
    | _                        =
      at     = voltaic_diag.line_col source witness.span.0
      spoken = ((source.get (witness.span.0..witness.span.1)).unwrap_or "").lines!.next!.unwrap_or ""
      reason = witness.explained spoken.trim!
      eprintln "  {at.0}:{at.1}: {reason}"
      told += 1
  | told == 0 = eprintln "  it calls a definition whose row has diverge"
```

`semver` is the one-file form of [`voltaic semver`](semver_command.vlt.md): it compares the
source's interface with a recorded one by the same rule table, and fails on a change that
needs a major release.
`self_free` writes a member's signature with its owner in place of `Self`, so
`verify_one` can compare a written signature with the inferred one.

```voltaic
semver : &PathBuf -> &PathBuf -> Result () String
semver input older =
  eprintln "note: `sig --semver` is the one-file form of `voltaic semver`, kept until 5.0; `voltaic semver --base <rev> <dir>` compares a whole crate"
  ~crate.semver_command.one_file input older

self_free : &voltaic_lattice.Ty -> &voltaic_lattice.Inferred -> voltaic_lattice.Ty
self_free written definition =
  | definition.owner.as_deref! is Some target = voltaic_lattice.with_owner written target
  | _                                         = written.clone!

verify_one : &PathBuf -> Result Agreement String
verify_one input =
  shown   = input.display!.to_string!
  raw     = (std.fs.read_to_string input).map_err (e -> format "error: cannot read {shown}: {e}")
  source  = voltaic_text input raw
  program = (parse_source $ &source).map_err (e -> format "error: {shown} does not parse: {e | ?}")
  voltaic_driver.settle_members $ &mut program
  first   = analysed (&program) input
  solved  = voltaic_lattice.solve_with (&first.store) (&first.known)
  settled = voltaic_driver.resettled (&program) input first solved
  found   = settled.0
  outcome = settled.1
  tally   = Agreement.new!
  it = found.definitions.iter!
  loop
    Some definition = it.next! else break
    | definition.written.as_ref! is Some written =
      tally.checked += 1
      inferred = definition.judged (&outcome)
      expanded = found.known.expand (&self_free written definition)
      | voltaic_lattice.congruent (&inferred) (&expanded) =
        tally.agreed += 1
      | _                                                 = tally.differed.push (format "{shown}: {definition.name}", expanded.to_string!, inferred.to_string!)
  Ok tally
```

`report` prints the judgements of a file, or with `--why` the reasoning behind one.

```voltaic
report : &PathBuf -> Option (&str) -> Result () String
report input why =
  shown    = input.display!.to_string!
  raw      = (std.fs.read_to_string input).map_err (e -> format "error: cannot read {shown}: {e}")
  source   = voltaic_text input raw
  program  = (parse_source $ &source).map_err (e -> format "error: {shown} does not parse: {e | ?}")
  provided = voltaic_driver.provide (&mut program) input.as_path!
  | not provided.is_empty! = Err $ voltaic_diag.render (&voltaic_driver.refusals input.as_path! (&source) provided.as_slice!) true
  | _                      =
    voltaic_driver.settle_members $ &mut program
    first   = analysed (&program) input
    solved  = voltaic_lattice.solve_with (&first.store) (&first.known)
    settled = voltaic_driver.resettled (&program) input first solved
    found   = settled.0
    outcome = settled.1
    lazy    = (voltaic_driver.laziness $ &program).statics
    open    = voltaic_lattice.Undecided.of (&found.store) (&outcome)

    blanks = 0
    it = found.definitions.iter!
    loop
      Some definition = it.next! else break
      marker =
        | lazy.contains (&definition.name) and definition.owner.is_none! = "@lazy "
        | _                                                              = ""
      typed = open.judgement definition (&outcome)
      blanks += voltaic_lattice.blanks $ &typed
      print "{definition.name} : {marker}{(voltaic_lattice.judgement_as definition (&typed))}"
    members = (voltaic_driver.module_listing $ &program).into_iter!
    loop
      Some member = members.next! else break
      print "{member.0}::{member.1} : {member.2}"
    unread = (voltaic_driver.unread_listing (&program) input.as_path! (&source)).into_iter!
    loop
      Some line = unread.next! else break
      print "note: {line}"

    | why is Some name and (found.find name).is_none! = Err $ format "error: {shown} has no definition called `{name}`"
    | _                                               =
      | why is Some name and found.find name is Some definition =
        print "---"
        print "why {definition.name} : {(open.judgement definition (&outcome))}"
        mut it = (touching definition $ &found.store).into_iter!
        loop
          Some at = it.next! else break
          std.print "{(voltaic_lattice.rendered at (&found.store) (&source))}"

      | blanks > 0 = eprintln "note: `_` marks {blanks} position(s) Lattice left undecided, where an obligation was not discharged; it is not an inferred type"

      conflicting = outcome.contradictions (&found.store)
      each = conflicting.iter!
      loop
        Some failure = each.next! else break
        held = (found.store.at failure.at).unwrap!
        eprintln "error: {shown}: {(voltaic_lattice.contradicted (&held.obligation) (&failure.mismatch))}"
        | why.is_none! = eprint "{(voltaic_lattice.rendered failure.at (&found.store) (&source))}"
      undischarged = outcome.failures.len! - conflicting.len!
      | undischarged > 0 = eprintln "note: {undischarged} obligation(s) Lattice could not discharge; none is a conflict it can show to be {shown}'s own, so each is a gap in Lattice or a question for rustc"

      | conflicting.is_empty! = Ok ()
      | _                     = Err $ format "error: {shown}: {(.len conflicting)} contradiction(s)"
```

`listing` and `listed_one` write the `--json` document: per file, each definition's
judgement, refinements, parameter modes and the constraints that touch it, and the
members it publishes. `member_value`, `judgement`, `refinement`, `parameter_mode` and
`touching` write the parts.

```voltaic
listing : &[PathBuf] -> Result () String
listing inputs =
  mut files      = Vec.new!
  contradictions = 0
  it = inputs.iter!
  loop
    Some input = it.next! else break
    listed = listed_one input
    files.push listed.0
    contradictions += listed.1
  mut document = Map.new!
  document.insert "format".to_string! (Value.String $ "voltaic-sig/1".to_string!)
  document.insert "files".to_string! (Value.Array files)
  text = (serde_json.to_string_pretty $ &Value.Object document).map_err (e -> format "error: cannot write the JSON: {e}")
  print "{text}"
  | contradictions == 0 = Ok ()
  | _                   = Err $ format "error: {contradictions} contradiction(s)"

listed_one : &PathBuf -> Result (Value, usize) String
listed_one input =
  shown    = input.display!.to_string!
  raw      = (std.fs.read_to_string input).map_err (e -> format "error: cannot read {shown}: {e}")
  source   = voltaic_text input raw
  program  = (parse_source $ &source).map_err (e -> format "error: {shown} does not parse: {e | ?}")
  provided = voltaic_driver.provide (&mut program) input.as_path!
  | not provided.is_empty! = Err $ voltaic_diag.render (&voltaic_driver.refusals input.as_path! (&source) provided.as_slice!) true
  | _                      =
    voltaic_driver.settle_members $ &mut program
    first       = analysed (&program) input
    solved      = voltaic_lattice.solve_with (&first.store) (&first.known)
    settled     = voltaic_driver.resettled (&program) input first solved
    found       = settled.0
    outcome     = settled.1
    open        = voltaic_lattice.Undecided.of (&found.store) (&outcome)
    definitions = (found.definitions.iter!.map (d -> judgement d (&outcome) $ &open)).collect! : Vec Value
    conflicting = outcome.contradictions (&found.store)
    it = conflicting.iter!
    loop
      Some failure = it.next! else break
      held = (found.store.at failure.at).unwrap!
      eprintln "error: {shown}: {(voltaic_lattice.contradicted (&held.obligation) (&failure.mismatch))}"
    mut file = Map.new!
    file.insert "file".to_string! (Value.String shown)
    file.insert "definitions".to_string! (Value.Array definitions)
    refinements = (found.known.refinements.iter!.map refinement).collect! : Vec Value
    | not refinements.is_empty! = file.insert "refinements".to_string! (Value.Array refinements)
    members = ((voltaic_driver.module_listing $ &program).iter!.map member_value).collect! : Vec Value
    | not members.is_empty! = file.insert "members".to_string! (Value.Array members)
    entry = Value.Object file
    Ok (entry, conflicting.len!)

member_value : &(String, String, String) -> Value
member_value member =
  mut held = Map.new!
  held.insert "module".to_string! (Value.String $ member.0.clone!)
  held.insert "name".to_string! (Value.String $ member.1.clone!)
  held.insert "declared".to_string! (Value.String $ member.2.clone!)
  Value.Object held

judgement : &voltaic_lattice.Inferred -> &voltaic_lattice.Outcome -> &voltaic_lattice.Undecided -> Value
judgement definition outcome open =
  typed     = open.judgement definition outcome
  blanks    = voltaic_lattice.blanks $ &typed
  row       = (definition.row.labels!.into_iter!.map Value.String).collect! : Vec Value
  modes     = (definition.shown_modes!.iter!.map (m -> parameter_mode (voltaic_lattice.shown_binder $ &m.0) $ &m.1)).collect! : Vec Value
  mut entry = Map.new!
  entry.insert "name".to_string! (Value.String $ definition.name.clone!)
  entry.insert "type".to_string! (Value.String $ voltaic_lattice.annotated (&typed) (&definition.row) (&definition.name))
  | blanks > 0 =
    _ = entry.insert "undecided".to_string! (Value.from blanks)

  entry.insert "row".to_string! (Value.Array row)
  entry.insert "modes".to_string! (Value.Array modes)
  | not definition.needs.is_empty! =
    _ = entry.insert "needs".to_string! (Value.Array $ (definition.needs.iter!.map (n -> Value.String $ n.clone!)).collect!)
  Value.Object entry

refinement : &voltaic_lattice.Checked -> Value
refinement checked =
  schema     = voltaic_lattice.schema_of (&checked.predicate) voltaic_lattice.SUBJECT
  mut bounds = Map.new!
  it = schema.keywords.iter!
  loop
    Some pair = it.next! else break
    bounds.insert pair.0.clone! (Value.from pair.1)
  unmapped  = (schema.unmapped.iter!.map (u -> Value.String $ u.clone!)).collect! : Vec Value
  mut entry = Map.new!
  entry.insert "type".to_string! (Value.String $ checked.type_name.clone!)
  entry.insert "check".to_string! (Value.String $ checked.check.clone!)
  entry.insert "predicate".to_string! (Value.String $ checked.predicate.to_string!)
  entry.insert "schema".to_string! (Value.Object bounds)
  entry.insert "unmapped".to_string! (Value.Array unmapped)
  Value.Object entry

parameter_mode : &str -> &voltaic_lattice.Mode -> Value
parameter_mode parameter mode =
  mut entry = Map.new!
  entry.insert "parameter".to_string! (Value.String $ parameter.to_string!)
  entry.insert "mode".to_string! (Value.String $ mode.to_string!)
  Value.Object entry

touching : &voltaic_lattice.Inferred -> &voltaic_lattice.Store -> Vec usize
touching definition store =
  wanted = definition.ty.holes!
  hits   = Vec.new!
  it = store.all!.iter!.enumerate!
  loop
    Some constraint = it.next! else break
    it1 = constraint.1.holes!.into_iter!
    loop
      Some hole = it1.next! else break
      | wanted.contains (&hole) and not hits.contains (&constraint.0) = hits.push constraint.0
  hits

test "sig refuses an empty argument list"
  parsed = parse_sig_args $ &Vec.new!
  assert $ parsed.is_err!
  assert $ parsed.unwrap_err!.contains "at least one"

test "sig takes one or more paths"
  args   = vec "a.vlt".to_string! "b.vlt".to_string!
  parsed = (parse_sig_args $ args.as_slice!).expect "should parse"
  assert_eq parsed.inputs.len! 2
  assert_eq parsed.why None

test "why takes the name after it"
  args   = vec "a.vlt".to_string! "--why".to_string! "peek".to_string!
  parsed = (parse_sig_args $ args.as_slice!).expect "should parse"
  assert_eq parsed.why (Some $ "peek".to_string!)
  assert_eq parsed.inputs.len! 1

test "why without a name is an error rather than a silent no-op"
  args   = vec "a.vlt".to_string! "--why".to_string!
  parsed = parse_sig_args $ args.as_slice!
  assert $ parsed.is_err!
  assert $ parsed.unwrap_err!.contains "needs the name"

test "json is a flag on the plain listing"
  args   = vec "a.vlt".to_string! "--json".to_string!
  parsed = (parse_sig_args $ args.as_slice!).expect "should parse"
  assert parsed.json
  assert_eq parsed.inputs.len! 1

test "json with another mode is refused rather than ignored"
  args   = vec "a.vlt".to_string! "--json".to_string! "--why".to_string! "peek".to_string!
  parsed = parse_sig_args $ args.as_slice!
  assert $ parsed.is_err!
  assert $ parsed.unwrap_err!.contains "does not combine"

test "deny takes a comma-separated list of effects"
  args   = vec "--deny".to_string! "io,panic".to_string! "a.vlt".to_string!
  parsed = (parse_sig_args $ args.as_slice!).expect "should parse"
  assert_eq parsed.deny (vec "io".to_string! "panic".to_string!)
  assert_eq parsed.inputs.len! 1

test "deny refuses a name outside the alphabet"
  args   = vec "--deny".to_string! "network".to_string! "a.vlt".to_string!
  parsed = parse_sig_args $ args.as_slice!
  assert $ parsed.is_err!
  assert $ parsed.unwrap_err!.contains "is not an effect"

test "every effect in the alphabet can be denied"
  assert_eq DENIABLE.len! voltaic_lattice.ALPHABET

test "deny with another mode is refused rather than ignored"
  args   = vec "--deny".to_string! "io".to_string! "--verify".to_string! "a.vlt".to_string!
  parsed = parse_sig_args $ args.as_slice!
  assert $ parsed.is_err!
  assert $ parsed.unwrap_err!.contains "gate of its own"

test "an unknown flag is refused rather than taken as a path"
  args   = vec $ "--nope".to_string!
  parsed = parse_sig_args $ args.as_slice!
  assert parsed.is_err!
  assert $ parsed.unwrap_err!.contains "unknown flag"
```
