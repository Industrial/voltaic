# `voltaic check` and `voltaic fmt`

Two commands share this file. `check` transpiles a file and runs rustc on the result,
reporting rustc's diagnostics against the `.vlt`. `fmt` rewrites files in the canonical
layout, or with `--check` lists those that are not, and keeps each file's `.vlt.sig`
current.

```voltaic
import voltaic_driver.diagnose

import crate.build_command.parse_build_args
import crate.run.usage
```

`check_command` takes `build`'s flags, refuses the two that only `build` means, and
hands `--watch` to [`check_watch`](check_watch.vlt.md). Otherwise it runs the driver's
check once and reports, as a JSON document with `--json`. `--hints par` also reports
the `VLT1007` lint, which is `allow` by default: each list comprehension that could run
in parallel, the sites the language server offers `par` on
([doc 141 §8](<../../../docs/141 - Names, Records and Declarations.md>)). rustc is skipped
when nothing it reads has changed since its last clean run on the file (#538): `--no-skip`
always runs it, `--verify-skip` runs it on a hit too and fails if it disagrees, and
`--explain-skip` says on stderr whether it ran. `report` prints the diagnostics, and fails
when any is fatal.

```voltaic
pub(crate) SKIP_FLAGS : &[&str] = &["--watch", "--no-skip", "--verify-skip", "--explain-skip"]

pub(crate) check_command : &[String] -> Result () String
check_command args =
  watching = args.iter!.any (== "--watch")
  explain = args.iter!.any (== "--explain-skip")
  skip = skip_of args
  unskipped : Vec String = (args.iter!.filter (a -> not SKIP_FLAGS.contains (&a.as_str!))).cloned!.collect!
  hints = take_hints $ unskipped
  rest = hints.0
  hinting = hints.1
  parsed = parse_build_args $ &rest
  | parsed.verifiable    = Err $ String.from "error: `--verifiable` is a `build` flag; `check` compiles the default lowering"
  | parsed.kani          = Err $ String.from "error: `--kani` is a `build` flag; `check` compiles the default output"
  | watching and hinting = Err $ String.from "error: `--hints` is not read by `--watch`; run `voltaic check --hints par <path>` once"
  | watching             = crate.check_watch.check_watch (&parsed.input) parsed.plain skip
  | _                    =
    | crate.migrate_command.sdx_note (&parsed.input) is Some note = Err note
    | _                                                           =
      shown  = parsed.input.display!.to_string!
      raw    = (std.fs.read_to_string $ &parsed.input).map_err (e -> format "error: cannot read {shown}: {e}")
      source = voltaic_driver.voltaic_text (&parsed.input) raw

      checked = voltaic_driver.check_skipping (&parsed.input) (&source) skip
      | explain and checked.1     = eprintln "rustc: skipped, nothing it reads has changed since its last clean run"
      | explain and not checked.1 = eprintln "rustc: ran"
      mut outcome = checked.0
      | hinting = outcome.diagnostics.extend $ voltaic_driver.par_hint_diagnostics (&parsed.input) (&source)

      | parsed.json =
        crate.diagnostics_json.show $ &crate.diagnostics_json.document (&outcome.diagnostics)
        | outcome.failed = Err $ String.new!
        | _              = Ok ()
      | _           = ~report (&outcome) parsed.plain

pub(crate) skip_of : &[String] -> voltaic_driver.Skip
skip_of args =
  | args.iter!.any (== "--no-skip")     = voltaic_driver.Skip.Never
  | args.iter!.any (== "--verify-skip") = voltaic_driver.Skip.Verified
  | _                                   = voltaic_driver.Skip.from_env!

pub(crate) report : &CheckOutcome -> bool -> Result () String
report outcome plain =
  | outcome.diagnostics.is_empty! = Ok ()
  | _                             =
    rendered = voltaic_diag.render (&outcome.diagnostics) plain
    | outcome.failed = Err rendered
    | _              =
      eprintln "{rendered}"
      Ok ()
```

`take_hints` removes each `--hints <name>` from the arguments and answers whether `par`
was asked for. `par` is the one hint there is, so any other name is refused.

```voltaic
pub(crate) take_hints : &[String] -> Result (Vec String, bool) String
take_hints args =
  kept : Vec String = Vec.new!
  par = hints_from args false $ &mut kept
  Ok (kept, par)

hints_from : &[String] -> bool -> &mut Vec String -> Result bool String
hints_from args par kept =
  | args is [arg, rest @ ..] =
    | arg.as_str! == "--hints" =
      | rest is [name, after @ ..] =
        | name.as_str! != "par" = Err $ format "error: unknown hint `{name}`; the one hint is `par`"
        | _                     = hints_from after true kept
      | _                          = Err $ "error: --hints requires a name, as in `--hints par`".to_string!
    | _                        =
      kept.push arg.clone!
      hints_from rest par kept
  | _                        = Ok par

test "takes the par hint out of the arguments"
  args  = ["--hints".to_string!, "par".to_string!, "a.vlt".to_string!]
  taken = .expect "should parse" $ take_hints $ &args
  assert_eq taken (vec $ "a.vlt".to_string!, true)

test "refuses an unknown hint and a missing name"
  unknown = ["--hints".to_string!, "fast".to_string!]
  assert $ (take_hints $ &unknown).is_err!
  missing = ["--hints".to_string!]
  assert (take_hints $ &missing).is_err!
```

`fmt_command` parses each input, refusing one that does not parse, and formats it. It also
refuses a binder in a member that reuses a field's name or `it`, `VLT0302`, which is the
shape [#497](https://github.com/Industrial/voltaic/issues/497) formatted into the retired
`self`: the formatter never reads such a member, so it can never write one back. The check
reads the program as the build does, after `reassign` has turned each inner `=` over an
outer name into the assignment [#511](<../../../docs/140 - 141 - What Is Implicit.md#51-the-40-spelling-q11>)
reads it as, so a member that assigns its field, `count = count + 1`, is not refused; the
text is formatted from the program as parsed. With
`--check` it records a file that is not canonical and a sidecar that disagrees with its
source; otherwise it writes the formatted text and rewrites the sidecar when one exists
or `--sidecars` asks for it. Sidecars are
[doc 98](<../../../docs/98 - 100 - The Signature Sidecar.md>).

```voltaic
pub(crate) fmt_command : &[String] -> Result () String
fmt_command args =
  parsed = parse_fmt_args args
  unformatted : Vec String = Vec.new!
  stale : Vec voltaic_diag.Diagnostic = Vec.new!

  files = fmt_sources $ parsed.inputs.as_slice!
  (files.iter!.try_for_each (path -> fmt_one path (&parsed) (&mut stale) $ &mut unformatted))?
  | parsed.json                               =
    crate.diagnostics_json.show $ &crate.diagnostics_json.document_with (&stale) "unformatted" unformatted.clone!
    | unformatted.is_empty! and stale.is_empty! = Ok ()
    | _                                         = Err $ String.new!
  | unformatted.is_empty! and stale.is_empty! = Ok ()
  | unformatted.is_empty!                     = Err $ voltaic_diag.render (&stale) parsed.plain
  | _                                         =
    | not stale.is_empty! = eprintln "{(voltaic_diag.render (&stale) parsed.plain)}"
    indented : Vec String = (unformatted.iter!.map (p -> format "  {p}")).collect!
    listed = indented.join "\n"
    Err $ format "error: not formatted:\n{listed}\nrun `voltaic fmt` on them\n"
```

`fmt_one` formats one file, or records it under `--check`, and refuses a file whose members
shadow a field.

```voltaic
fmt_one : &PathBuf -> &FmtArgs -> &mut Vec voltaic_diag.Diagnostic -> &mut Vec String -> Result () String
fmt_one path parsed stale unformatted =
  shown  = path.display!.to_string!
  source = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
  text   = voltaic_driver.voltaic_text path source.clone!

  program = (voltaic_parser.parse_source $ &text).map_err (failure -> crate.diagnostics_json.refuse (&diagnose path (&text) (&failure)) parsed.plain parsed.json)
  mut read = program.clone!
  _        = voltaic_driver.reassign $ &mut read
  shadows  = voltaic_driver.field_shadows $ &mut read
  | not shadows.is_empty! = Err $ crate.diagnostics_json.refuse (&voltaic_driver.refusals path (&text) shadows.as_slice!) parsed.plain parsed.json
  | _                     =
    formatted =
      | voltaic_driver.is_literate path = format_literate $ &source
      | _                               = voltaic_fmt.format (&program) (&text)
    | parsed.check                                                              =
      | (crate.sig_command.sidecar_disagreement path (&text))? is Some found = stale.push found
    | not parsed.sidecars and not (crate.sig_command.sidecar_path path).exists! = ()
    | _                                                                         = crate.sig_command.write_sidecar path
    | formatted == source = Ok ()
    | parsed.check        =
      unformatted.push shown
      Ok ()
    | _                   = (std.fs.write path (&formatted)).map_err (e -> format "error: cannot write {shown}: {e}")
```

`fmt_sources` reads a directory among the inputs as every `.vlt` and `.vlt.md` file under
it, skipping hidden entries, as `voltaic migrate` gathers its own
([`sources`](migrate_command.vlt.md)), so `voltaic fmt src/` formats a tree
([`docs/MIGRATION.md`](<../../../docs/MIGRATION.md>)). A file named on the command line is
formatted whatever its extension.

```voltaic
fmt_sources : &[PathBuf] -> Result (Vec PathBuf) String
fmt_sources inputs =
  found = Vec.new!
  it = inputs.iter!
  loop
    Some input = it.next! else break
    | not input.is_dir! =
      found.push input.clone!
      ()
    | _                 =
      walked = crate.migrate_command.sources $ std.slice.from_ref input
      found.extend (walked.into_iter!.filter (p -> not p.extension!.is_some_and (e -> e == "sdx")))
      ()
  Ok found
```

A literate page is formatted block by block: `format_literate` keeps the prose as
written and replaces each code block with `format_block`'s output, which leaves a block
that does not parse alone.

```voltaic
pub(crate) format_literate : &str -> String
format_literate source =
  lines : Vec (&str) = (source.split '\n').collect!
  out : Vec String = Vec.new!
  at = 0
  it = (voltaic_driver.code_blocks source).into_iter!
  loop
    Some block = it.next! else break
    out.extend (lines[at..block.0].iter!.map (l -> l.to_string!))
    code      = lines[block.0..block.1].join "\n"
    formatted = format_block $ &code
    out.extend ((formatted.split '\n').map (l -> l.to_string!))
    at = block.1
  out.extend (lines[at..lines.len!].iter!.map (l -> l.to_string!))
  out.join "\n"

format_block : &str -> String
format_block code =
  | code.trim!.is_empty! = code.to_string!
  | _                    =
    source = format "{code}\n"
    | (voltaic_parser.parse_source $ &source) is Ok program =
      formatted = voltaic_fmt.format (&program) (&source)
      (formatted.trim_end_matches '\n').to_string!
    | _                                                     = code.to_string!
```

`FmtArgs` is the parsed command line. `parse_fmt_args` accepts `--existing-sidecars`,
which is the default, and needs at least one input.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data FmtArgs
  pub(crate) inputs   (Vec PathBuf)
  pub(crate) check    bool
  pub(crate) plain    bool
  pub(crate) sidecars bool
  pub(crate) json     bool

pub(crate) parse_fmt_args : &[String] -> Result FmtArgs String
parse_fmt_args args =
  mut parsed = FmtArgs inputs: Vec.new! check: false plain: false sidecars: false json: false
  (args.iter!.try_for_each (arg -> fmt_arg arg $ &mut parsed))?
  | parsed.inputs.is_empty! =
    help = usage!
    Err $ format "error: fmt needs at least one .vlt\n\n{help}"
  | _                       = Ok parsed

fmt_arg : &String -> &mut FmtArgs -> Result () String
fmt_arg arg parsed =
  | arg.as_str! is "--check"                     =
    parsed.check = true
    Ok ()
  | arg.as_str! is "--plain"                     =
    parsed.plain = true
    Ok ()
  | arg.as_str! is "--sidecars"                  =
    parsed.sidecars = true
    Ok ()
  | arg.as_str! is "--existing-sidecars"         = Ok ()
  | arg.as_str! is "--json"                      =
    parsed.json = true
    Ok ()
  | arg.as_str! is flag and flag.starts_with '-' =
    help = usage!
    Err $ format "error: unknown flag `{flag}`\n\n{help}"
  | arg.as_str! is path                          =
    parsed.inputs.push (PathBuf.from path)
    Ok ()
```
