# `voltaic check` and `voltaic fmt`

Two commands share this file. `check` transpiles a file and runs rustc on the result,
reporting rustc's diagnostics against the `.vlt`. `fmt` rewrites files in the canonical
layout, or with `--check` lists those that are not, and keeps each file's `.vlt.sig`
current.

```voltaic
@!voltaic::propagate

import voltaic_driver::diagnose

import crate::build_command::parse_build_args
import crate::run::usage
```

`check_command` takes `build`'s flags, refuses the two that only `build` means, and
hands `--watch` to [`check_watch`](check_watch.vlt.md). Otherwise it runs the driver's
check once and reports, as a JSON document with `--json`. rustc is skipped when nothing it
reads has changed since its last clean run on the file (#538): `--no-skip` always runs it,
`--verify-skip` runs it on a hit too and fails if it disagrees, and `--explain-skip` says
on stderr whether it ran. `report` prints the diagnostics, and fails when any is fatal.

```voltaic
pub(crate) const SKIP_FLAGS : &[&str] = &["--watch", "--no-skip", "--verify-skip", "--explain-skip"]

pub(crate) check_command : &[String] -> Result () String
check_command args =
  watching          = args.iter ().any (== "--watch")
  explain           = args.iter ().any (== "--explain-skip")
  skip              = skip_of args
  rest : Vec String = (args.iter ().filter (\a -> !SKIP_FLAGS.contains (&a.as_str ()))).cloned ().collect ()
  parsed            = parse_build_args $ &rest
  | parsed.verifiable =
    return Err $ String::from "error: `--verifiable` is a `build` flag; `check` compiles the default lowering"

  | parsed.kani =
    return Err $ String::from "error: `--kani` is a `build` flag; `check` compiles the default output"

  | watching =
    return crate::check_watch::check_watch (&parsed.input) parsed.plain skip

  | crate::migrate_command::sdx_note (&parsed.input) is Some note = return Err note
  shown  = parsed.input.display ().to_string ()
  raw    = (std::fs::read_to_string $ &parsed.input).map_err (\e -> format! \-> "error: cannot read {shown}: {e}")
  source = voltaic_driver::voltaic_text (&parsed.input) raw

  checked = (voltaic_driver::check_skipping (&parsed.input) (&source) skip)?
  outcome = checked.0
  | explain && checked.1  = eprintln! \-> "rustc: skipped, nothing it reads has changed since its last clean run"
  | explain && !checked.1 = eprintln! \-> "rustc: ran"
  | parsed.json =
    crate::diagnostics_json::show $ &crate::diagnostics_json::document (&outcome.diagnostics)
    | outcome.failed = return Err $ String::new ()
    return Ok ()
  ~report (&outcome) parsed.plain

pub(crate) skip_of : &[String] -> voltaic_driver::Skip
skip_of args =
  | args.iter ().any (== "--no-skip")     = voltaic_driver::Skip::Never
  | args.iter ().any (== "--verify-skip") = voltaic_driver::Skip::Verified
  | _                                     = voltaic_driver::Skip::from_env ()

pub(crate) report : &CheckOutcome -> bool -> Result () String
report outcome plain =
  | outcome.diagnostics.is_empty () =
    return Ok ()
  rendered = voltaic_diag::render (&outcome.diagnostics) plain
  | outcome.failed =
    return Err rendered
  eprintln! \-> "{rendered}"
  Ok ()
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
  mut unformatted : Vec String = Vec::new ()
  mut stale : Vec voltaic_diag::Diagnostic = Vec::new ()

  mut it = (&parsed.inputs).into_iter ()
  loop
    Some path = it.next () else break
    shown  = path.display ().to_string ()
    source = (std::fs::read_to_string path).map_err (\e -> format! \-> "error: cannot read {shown}: {e}")
    text   = voltaic_driver::voltaic_text path (source.clone ())

    program = (voltaic_parser::parse_source $ &text).map_err (\failure -> crate::diagnostics_json::refuse (&diagnose path (&text) (&failure)) parsed.plain parsed.json)
    mut read = program.clone ()
    _        = voltaic_driver::reassign $ &mut read
    shadows  = voltaic_driver::field_shadows $ &mut read
    | !shadows.is_empty () =
      return Err $ crate::diagnostics_json::refuse (&voltaic_driver::refusals path (&text) (shadows.as_slice ())) parsed.plain parsed.json

    formatted =
      | voltaic_driver::is_literate path = format_literate $ &source
      | _                                = voltaic_fmt::format (&program) (&text)
    | parsed.check                                                           =
      | (crate::sig_command::sidecar_disagreement path (&text))? is Some found = stale.push found
    | !parsed.sidecars && !(crate::sig_command::sidecar_path path).exists () = ()
    | _                                                                      = crate::sig_command::write_sidecar path
    | formatted == source =
      continue

    | parsed.check = unformatted.push shown
    | _            = (std::fs::write path (&formatted)).map_err (\e -> format! \-> "error: cannot write {shown}: {e}")

  | parsed.json =
    crate::diagnostics_json::show $ &crate::diagnostics_json::document_with (&stale) "unformatted" (unformatted.clone ())
    | unformatted.is_empty () && stale.is_empty () = return Ok ()
    return Err $ String::new ()

  | unformatted.is_empty () && stale.is_empty () =
    return Ok ()

  | unformatted.is_empty () =
    return Err $ voltaic_diag::render (&stale) parsed.plain

  | !stale.is_empty () = eprintln! \-> "{(voltaic_diag::render (&stale) parsed.plain)}"
  indented : Vec String = (unformatted.iter ().map (\p -> format! \-> "  {p}")).collect ()
  listed = indented.join "\n"
  Err $ format! \-> "error: not formatted:\n{listed}\nrun `voltaic fmt` on them\n"
```

A literate page is formatted block by block: `format_literate` keeps the prose as
written and replaces each code block with `format_block`'s output, which leaves a block
that does not parse alone.

```voltaic
pub(crate) format_literate : &str -> String
format_literate source =
  lines : Vec (&str) = (source.split '\n').collect ()
  mut out : Vec String = Vec::new ()
  mut at = 0
  mut it = (voltaic_driver::code_blocks source).into_iter ()
  loop
    Some block = it.next () else break
    out.extend (lines[at..block.0].iter ().map (\l -> l.to_string ()))
    code      = lines[block.0..block.1].join "\n"
    formatted = format_block $ &code
    out.extend ((formatted.split '\n').map (\l -> l.to_string ()))
    at := block.1
  out.extend (lines[at..lines.len ()].iter ().map (\l -> l.to_string ()))
  out.join "\n"

format_block : &str -> String
format_block code =
  | code.trim ().is_empty () =
    return code.to_string ()
  source = format! \-> "{code}\n"
  Ok program = voltaic_parser::parse_source $ &source else return code.to_string ()
  formatted = voltaic_fmt::format (&program) (&source)
  (formatted.trim_end_matches '\n').to_string ()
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
  mut inputs   = Vec::new ()
  mut check    = false
  mut plain    = false
  mut sidecars = false
  mut json     = false

  mut it = args.into_iter ()
  loop
    Some arg = it.next () else break
    | arg.as_str () is "--check"                    =
      check := true
    | arg.as_str () is "--plain"                    =
      plain := true
    | arg.as_str () is "--sidecars"                 =
      sidecars := true
    | arg.as_str () is "--existing-sidecars"        = ()
    | arg.as_str () is "--json"                     =
      json := true
    | arg.as_str () is flag && flag.starts_with '-' =
      help = usage ()
      return Err $ format! \-> "error: unknown flag `{flag}`\n\n{help}"
    | arg.as_str () is path                         = inputs.push (PathBuf::from path)

  | inputs.is_empty () =
    help = usage ()
    return Err $ format! \-> "error: fmt needs at least one .vlt\n\n{help}"

  Ok (FmtArgs {
    inputs,
    check,
    plain,
    sidecars,
    json,
  })
```
