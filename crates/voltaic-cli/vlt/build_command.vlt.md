# `voltaic build`

`build_command` transpiles one source to a `.vrs` and its `.vrs.map` source map. It
parses the source, runs the driver's analysis (inference, and refinements unless
`--no-refine`), refuses what the analysis left open, optionally lowers for Kani or for
a verifier, reports lint warnings, writes the program skeleton, and emits. The emitter
reads the method table the analysis produced, which is entered for the duration of the
emit.

```voltaic
import voltaic_driver.diagnose

import crate.run.usage

pub(crate) build_command : &[String] -> Result () String
build_command args =
  parsed = parse_build_args args
  | crate.migrate_command.sdx_note (&parsed.input) is Some note = Err note
  | _                                                           =
    shown = parsed.input.display!.to_string!
    (twin_clash (&parsed.input) $ &parsed.output)?
    raw    = (std.fs.read_to_string $ &parsed.input).map_err (e -> format "error: cannot read {shown}: {e}")
    source = voltaic_driver.voltaic_text (&parsed.input) raw

    program = (voltaic_driver.parse_at (&parsed.input) $ &source).map_err (failure -> crate.diagnostics_json.refuse (&diagnose (&parsed.input) (&source) (&failure)) parsed.plain parsed.json)
    written    = crate.skeleton.function_names $ &program
    analysis   = voltaic_driver.analyse_with (&mut program) (&parsed.input) parsed.refine
    propagated = voltaic_driver.propagation_refusals (&parsed.input) (&source) (&program)
    | not analysis.open.is_empty! = Err $ crate.diagnostics_json.refuse (&voltaic_driver.refusals (&parsed.input) (&source) analysis.open.as_slice!) parsed.plain parsed.json
    | not propagated.is_empty!    = Err $ crate.diagnostics_json.refuse (&propagated) parsed.plain parsed.json
    | _                           =
      exported =
        | parsed.kani = voltaic_driver.kani (&mut program) parsed.bound
        | _           = Vec.new!
      | not exported.is_empty! = Err $ crate.diagnostics_json.refuse (&voltaic_driver.refusals (&parsed.input) (&source) exported.as_slice!) parsed.plain parsed.json
      | _                      =
        warnings = voltaic_driver.lint (&parsed.input) (&source) (Some $ &program)
        | parsed.json or not warnings.is_empty! = crate.diagnostics_json.warn (&warnings) parsed.plain parsed.json

        (crate.explain_command.write_skeleton (&parsed.output) (&program) (&source) (&parsed.input) written.as_slice!)?
        | parsed.verifiable = voltaic_driver.verifiable $ &mut program

        scope = voltaic_emit.MethodScope.enter $ voltaic_emit.MethodTable.from_spans $ analysis.methods.as_slice!
        emitted = voltaic_emit.emit_with_map (&program) (&source) (&shown)
        drop scope

        out_shown = parsed.output.display!.to_string!
        ((std.fs.write (&parsed.output) (&emitted.0)).map_err (e -> format "error: cannot write {out_shown}: {e}"))?

        sidecar = map_path $ &parsed.output
        sidecar_shown = sidecar.display!.to_string!
        ((std.fs.write (&sidecar) (voltaic_diag.render_map $ &emitted.1)).map_err (e -> format "error: cannot write {sidecar_shown}: {e}"))?
        Ok ()
```

`BuildArgs` is the parsed command line. `twin_clash` refuses to build a `.vlt` to the
default output when a literate twin beside it would be built to the same file.
`default_output` is the source's name with `.vrs` in place of `.vlt`, `.vlt.md` or
`.sdx`, or `.vrs` appended to any other name.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data BuildArgs
  pub(crate) input      PathBuf
  pub(crate) output     PathBuf
  pub(crate) plain      bool
  pub(crate) verifiable bool
  pub(crate) refine     bool
  pub(crate) kani       bool
  pub(crate) json       bool
  pub(crate) bound      usize

pub(crate) twin_clash : &Path -> &Path -> Result () String
twin_clash input output =
  | output != default_output input = Ok ()
  | _                              =
    | voltaic_driver.literate_twin input is Some twin =
      shown      = input.display!
      twin_shown = twin.display!
      out_shown  = output.display!
      Err $ format "error: {shown} and {twin_shown} would both be built to {out_shown}; rename one of them, or pass -o"
    | _                                               = Ok ()

pub(crate) default_output : &Path -> PathBuf
default_output input =
  | voltaic_driver.is_literate input                             = voltaic_driver.replace_suffix input "vrs"
  | input.extension!.is_some_and (e -> e == "vlt" or e == "sdx") = input.with_extension "vrs"
  | _                                                            =
    mut name = input.as_os_str!.to_os_string!
    name.push ".vrs"
    PathBuf.from name

test "maps vlt to vrs"
  assert_eq (default_output $ Path.new "main.vlt") (PathBuf.from "main.vrs")
  assert_eq (default_output $ Path.new "a/b/main.vlt") (PathBuf.from "a/b/main.vrs")

test "maps a literate file to vrs, dropping both suffixes"
  assert_eq (default_output $ Path.new "notes/tour.vlt.md") (PathBuf.from "notes/tour.vrs")

test "a plain markdown file is not literate"
  assert_eq (default_output $ Path.new "README.md") (PathBuf.from "README.md.vrs")

test "appends to an unexpected extension rather than replacing it"
  assert_eq (default_output $ Path.new "notes.txt") (PathBuf.from "notes.txt.vrs")
```

`map_path` names the source map: the output's name with `.map` appended.

```voltaic
pub(crate) map_path : &Path -> PathBuf
map_path output =
  mut name = output.file_name!.map_or_else OsString.new OsString.from
  name.push ".map"
  output.with_file_name name

test "appends rather than replacing"
  assert_eq (map_path $ Path.new "main.vrs") (Path.new "main.vrs.map")

test "keeps the directory"
  assert_eq (map_path $ Path.new "/tmp/out/main.vrs") (Path.new "/tmp/out/main.vrs.map")

test "handles a name with no extension"
  assert_eq (map_path $ Path.new "out/main") (Path.new "out/main.map")
```

`parse_build_args` reads the input, `-o`, `--plain`, `--verifiable`, `--no-refine`,
`--kani`, `--kani-bound` (which implies `--kani` and needs a length of at least one) and
`--json`, and refuses an unknown flag or a second input.

```voltaic
pub(crate) parse_build_args : &[String] -> Result BuildArgs String
parse_build_args args =
  mut parsed = BuildArgs
    input: PathBuf.new!
    output: PathBuf.new!
    plain: false
    verifiable: false
    refine: true
    kani: false
    json: false
    bound: voltaic_driver.KANI_BOUND
  paths = build_args_from args None None $ &mut parsed
  | paths.0 is Some resolved =
    out = paths.1.unwrap_or_else (-> default_output $ &resolved)
    Ok (BuildArgs input: resolved output: out ...parsed)
  | _                        =
    help = usage!
    Err $ format "error: no input file\n\n{help}"

build_args_from : &[String] -> Option PathBuf -> Option PathBuf -> &mut BuildArgs -> Result (Option PathBuf, Option PathBuf) String
build_args_from args input output parsed =
  | args is [arg, rest @ ..] =
    | arg.as_str! == "-o" or arg.as_str! == "--output" =
      | rest is [path, after @ ..] = build_args_from after input (Some $ PathBuf.from path) parsed
      | _                          = Err $ "error: -o requires a path".to_string!
    | arg.as_str! == "--plain"                         =
      parsed.plain = true
      build_args_from rest input output parsed
    | arg.as_str! == "--verifiable"                    =
      parsed.verifiable = true
      build_args_from rest input output parsed
    | arg.as_str! == "--no-refine"                     =
      parsed.refine = false
      build_args_from rest input output parsed
    | arg.as_str! == "--kani"                          =
      parsed.kani = true
      build_args_from rest input output parsed
    | arg.as_str! == "--json"                          =
      parsed.json = true
      build_args_from rest input output parsed
    | arg.as_str! == "--kani-bound"                    =
      asked : Option usize = (rest.first!.and_then (n -> n.parse!.ok!)).filter (n -> *n > 0)
      | asked is Some length and rest is [_, after @ ..] =
        parsed.bound = length
        parsed.kani = true
        build_args_from after input output parsed
      | _                                                = Err $ String.from "error: --kani-bound requires a length of at least 1, as in `--kani-bound 8`"
    | arg.starts_with '-'                              =
      help = usage!
      Err $ format "error: unknown flag `{arg}`\n\n{help}"
    | input.is_some!                                   = Err $ format "error: unexpected second input `{arg}`"
    | _                                                = build_args_from rest (Some $ PathBuf.from arg) output parsed
  | _                        = Ok (input, output)

test "rejects an unknown flag"
  args = ["--nope".to_string!]
  err  = .expect_err "should fail" $ parse_build_args $ &args
  assert (err.contains "unknown flag") "{err}"

test "rejects a missing input"
  empty : Vec String = Vec.new!
  err = .expect_err "should fail" $ parse_build_args $ &empty
  assert (err.contains "no input file") "{err}"

test "rejects a second input"
  args = ["a.vlt".to_string!, "b.vlt".to_string!]
  err  = .expect_err "should fail" $ parse_build_args $ &args
  assert (err.contains "second input") "{err}"

test "rejects a dangling output flag"
  args = ["-o".to_string!]
  err  = .expect_err "should fail" $ parse_build_args $ &args
  assert (err.contains "requires a path") "{err}"

test "accepts the plain flag before or after the input"
  before = ["--plain".to_string!, "a.vlt".to_string!]
  after  = ["a.vlt".to_string!, "--plain".to_string!]
  it = [before, after].into_iter!
  loop
    Some args = it.next! else break
    parsed = .expect "should parse" $ parse_build_args $ &args
    assert parsed.plain
    assert_eq parsed.input.to_str! (Some "a.vlt")

test "the verifier lowering is opt-in"
  plain   = ["a.vlt".to_string!]
  flagged = ["a.vlt".to_string!, "--verifiable".to_string!]
  assert $ not (.expect "should parse" $ parse_build_args $ &plain).verifiable
  assert (.expect "should parse" $ parse_build_args $ &flagged).verifiable

test "the Kani export is opt-in"
  plain   = ["a.vlt".to_string!]
  flagged = ["a.vlt".to_string!, "--kani".to_string!]
  assert $ not (.expect "should parse" $ parse_build_args $ &plain).kani
  assert (.expect "should parse" $ parse_build_args $ &flagged).kani

test "refinements are checked unless the stage is skipped"
  plain   = ["a.vlt".to_string!]
  skipped = ["a.vlt".to_string!, "--no-refine".to_string!]
  assert (.expect "should parse" $ parse_build_args $ &plain).refine
  assert $ not (.expect "should parse" $ parse_build_args $ &skipped).refine

test "defaults to graphical rendering"
  args   = ["a.vlt".to_string!]
  parsed = .expect "should parse" $ parse_build_args $ &args
  assert $ not parsed.plain

test "a Kani bound turns the export on and must be a length"
  bounded = ["a.vlt".to_string!, "--kani-bound".to_string!, "8".to_string!]
  parsed  = .expect "should parse" $ parse_build_args $ &bounded
  assert parsed.kani
  assert_eq parsed.bound 8
  flagged = ["a.vlt".to_string!, "--kani".to_string!]
  assert_eq (.expect "should parse" $ parse_build_args $ &flagged).bound voltaic_driver.KANI_BOUND
  empty = ["a.vlt".to_string!, "--kani-bound".to_string!, "0".to_string!]
  assert (parse_build_args $ &empty).is_err!
```
