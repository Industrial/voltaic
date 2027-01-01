# `voltaic cargo-check`

`voltaic cargo-check` runs `cargo check` on a project whose Rust Voltaic generated, and
reports rustc's diagnostics against the `.vlt` lines that produced them. Each diagnostic
is read from cargo's JSON messages and mapped through the `.vrs.map` beside the
generated file; a diagnostic that cannot be mapped is reported at its place in the
Rust. The Cargo integration is [doc 14](<../../../docs/14 - 09 - Cargo Integration.md>).

```voltaic
import std.process.Command

import serde_json.Value
import voltaic_driver.map_beside
```

`CargoCheckArgs` is the command line: everything but `--plain` and `--json` is passed to
cargo. A `Reported` message is either located at a span or loose text with no span.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data CargoCheckArgs
  pub(crate) forwarded (Vec String)
  pub(crate) plain     bool
  pub(crate) json      bool

@derive Debug Clone
pub(crate) data Reported
  = Located Diagnostic
  | Loose String

pub(crate) parse_cargo_check_args : &[String] -> CargoCheckArgs
parse_cargo_check_args args =
  plain = args.iter!.any (a -> a == "--plain")
  json = args.iter!.any (a -> a == "--json")
  forwarded : Vec String = (args.iter!.filter (a -> a.as_str! != "--plain" and a.as_str! != "--json")).cloned!.collect!
  CargoCheckArgs forwarded: forwarded plain: plain json: json
```

`cargo_check_command` runs cargo, collects the messages, and prints them, or writes them
as a JSON document with the loose ones under `other`. Cargo's own progress lines are
kept, and the process exits with cargo's status.

```voltaic
pub(crate) cargo_check_command : &[String] -> Result () String
cargo_check_command args =
  parsed      = parse_cargo_check_args args
  cargo       = (cargo_path!).ok_or_else (-> "error: no cargo found. `voltaic cargo-check` runs `cargo check`, so it needs the Rust toolchain on PATH.".to_string!)
  here        = std.env.current_dir!.map_err (e -> format "error: cannot read the current directory: {e}")
  shown_cargo = cargo.display!.to_string!
  invoked     = (((Command.new $ &cargo).args (["check", "--message-format=json"])).args (&parsed.forwarded)).output!
  out         = invoked.map_err (e -> format "error: cannot run {shown_cargo}: {e}")

  stdout = String.from_utf8_lossy $ &out.stdout
  diagnostics : Vec Diagnostic = Vec.new!
  loose : Vec String           = Vec.new!
  it = stdout.lines!
  loop
    Some line = it.next! else break
    | compiler_message line (&here) is Some (Reported.Located found) = diagnostics.push found
    | compiler_message line (&here) is Some (Reported.Loose text)    = loose.push text
    | compiler_message line (&here) is None                          = ()

  | parsed.json =
    crate.diagnostics_json.show $ &crate.diagnostics_json.document_with (&diagnostics) "other" loose
    | out.status.success! = Ok ()
    | _                   = std.process.exit $ out.status.code!.unwrap_or 1
  | _           =
    | not diagnostics.is_empty! =
      rendered = voltaic_diag.render (&diagnostics) parsed.plain
      eprintln "{rendered}"
    each = (&loose).into_iter!
    loop
      Some text = each.next! else break
      eprint "{text}"

    stderr = String.from_utf8_lossy $ &out.stderr
    | diagnostics.is_empty! and loose.is_empty! = eprint "{stderr}"
    | _                                         =
      mut it = stderr.lines!
      loop
        Some line = it.next! else break
        | not line.starts_with ' ' = eprintln "{line}"

    | out.status.success! = Ok ()
    | _                   = std.process.exit $ out.status.code!.unwrap_or 1
```

`compiler_message` reads one line of cargo's output. Only an error or warning from the
compiler counts, and a message with no primary span is loose unless it is rustc's closing
summary. A located message is mapped back to the `.vlt` when its file has a map;
otherwise it stays on the Rust, with a note when the line is one Voltaic generated and
has no source line.

```voltaic
pub(crate) compiler_message : &str -> &Path -> Option Reported
compiler_message line here =
  value : Value = (serde_json.from_str line).ok!
  | (~text_at value "reason").as_deref! != Some "compiler-message" = None
  | _                                                              =
    message = value.get "message"
    level   = text_at message "level"
    | level != "error" and level != "warning" = None
    | _                                       =
      primary = ((message.get "spans").and_then (s -> s.as_array!)).and_then (spans -> spans.iter!.find (s -> is_primary s))
      | primary is Some span =

        file = text_at span "file_name"
        manifest  = ~text_at value "manifest_path"
        generated = resolve_rust (&file) (manifest.as_deref!.map Path.new) here
        code      = (message.get "code").and_then (c -> text_at c "code")
        rustc = RustcMessage
          path: generated.display!.to_string!
          line: number_at span "line_start"
          col: number_at span "column_start"
          level: level.clone!
          code: code
          message: (text_at message "message").unwrap_or_default!
        help = ~help_of message

        | mapped (&rustc) generated here is Some found =
          located = found
          located.help = help
          Some $ Reported.Located located
        | _                                            =
          start = number_at span "byte_start"
          end   = (number_at span "byte_end").max (start + 1)
          note =
            | (map_beside $ &generated).is_file! = Some $ "this is on a line Voltaic generated, so it has no place in your source".to_string!
            | _                                  = help
          severity =
            | level == "warning" = voltaic_diag.Severity.Warning
            | _                  = voltaic_diag.Severity.Error
          source = (std.fs.read_to_string $ &generated).unwrap_or_default!
          Some $ Reported.Located (Diagnostic
            code: DiagnosticCode.Foreign $ rustc.code.clone!.unwrap_or_else (-> level.clone!)
            severity: severity
            message: rustc.message
            span: (start, end)
            related: Vec.new!
            notes: Vec.new!
            help: note
            path: shown generated here
            source: source)
      | _                    =
        said = (text_at message "message").unwrap_or_default!
        | said.starts_with "aborting due to" or said.ends_with "emitted" = None
        | _                                                              =
          rendered = (text_at message "rendered").unwrap_or_else (-> format "{level}: {said}\n")
          Some $ Reported.Loose rendered
```

The helpers read fields of cargo's JSON: a string, a number, whether a span is primary,
and the first help child.

```voltaic
text_at : &Value -> &str -> Option String
text_at value key = ((value.get key).and_then (x -> x.as_str!)).map String.from

number_at : &Value -> &str -> usize
number_at value key = .unwrap_or 0 $ .and_then (n -> (usize.try_from n).ok!) $ .and_then (x -> x.as_u64!) $ value.get key

is_primary : &Value -> bool
is_primary span = (span.get "is_primary").and_then (x -> x.as_bool!) == Some true

help_of : &Value -> Option String
help_of message =
  children = ((message.get "children").and_then (c -> c.as_array!))?
  found    = children.iter!.find (c -> (text_at c "level").as_deref! == Some "help")
  ~text_at found "message"
```

`resolve_rust` finds the file a span names: as given when absolute, otherwise under the
manifest's directories or the current one. `mapped` reads the map and the source it
records and remaps the message; `source_of` finds that source beside the generated file
or under the current directory, and `shown` prints a path relative to it.

```voltaic
pub(crate) resolve_rust : &str -> Option (&Path) -> &Path -> PathBuf
resolve_rust file manifest here =
  named = Path.new file
  | named.is_absolute!                                                                                                           = named.to_path_buf!
  | manifest is Some at and (at.ancestors!.map (dir -> dir.join named)).find (candidate -> candidate.is_file!) is Some candidate = candidate
  | _                                                                                                                            = here.join named

mapped : &RustcMessage -> &Path -> &Path -> Option Diagnostic
mapped message generated here =
  text       = (std.fs.read_to_string $ map_beside generated).ok!
  map        = (voltaic_diag.parse_map $ &text).ok!
  vlt        = source_of (&map.source_path) generated here
  vlt_source = (std.fs.read_to_string $ &vlt).ok!
  ~voltaic_driver.remap_file message (&map) (&shown (&vlt) here) (&vlt_source)

pub(crate) source_of : &str -> &Path -> &Path -> Option PathBuf
source_of recorded generated here =
  named = Path.new recorded
  | ((generated.ancestors!.skip 1).map (dir -> dir.join named)).find (candidate -> candidate.is_file!) is Some candidate = Some candidate
  | _                                                                                                                    =
    candidate = here.join named
    | candidate.is_file! = Some candidate
    | _                  = None

shown : &Path -> &Path -> String
shown path here =
  | path.strip_prefix here is Ok rel = rel.display!.to_string!
  | _                                = path.display!.to_string!
```

`cargo_path` finds cargo from `CARGO`, beside the verified rustc, or on `PATH`, keeping
the first candidate that answers `--version` like cargo.

```voltaic
pub(crate) cargo_path : Option PathBuf
cargo_path =
  from_env = ((std.env.var_os "CARGO").map PathBuf.from).into_iter!
  sibling  = (voltaic_driver.rustc_path!.and_then (r -> r.parent!.map (d -> d.join "cargo"))).into_iter!
  from_path = (std.env.var_os "PATH").into_iter!.flat_map (paths ->
    dirs : Vec PathBuf = ((std.env.split_paths $ &paths).map (dir -> dir.join "cargo")).collect!
    dirs)
  ~((from_env.chain sibling).chain from_path).find (candidate -> is_real_cargo candidate)

pub(crate) is_real_cargo : &Path -> bool
is_real_cargo candidate =
  | not candidate.is_file! = false
  | _                      =
    probed = ((Command.new candidate).arg "--version").output!
    probed.is_ok_and (o -> o.status.success! and (String.from_utf8_lossy $ &o.stdout).starts_with "cargo ")

test "the plain flag is voltaic's and is not forwarded"
  args   = vec "-p".to_string! "beta".to_string! "--plain".to_string!
  parsed = parse_cargo_check_args $ args.as_slice!
  assert parsed.plain
  assert_eq parsed.forwarded (vec "-p".to_string! "beta".to_string!)

test "everything else is forwarded in order"
  args   = vec "--workspace".to_string! "--all-targets".to_string!
  parsed = parse_cargo_check_args $ args.as_slice!
  assert $ not parsed.plain
  assert_eq parsed.forwarded args

test "a line that is not a compiler message is skipped"
  here = Path.new "/"
  assert $ (compiler_message "{{\"reason\":\"build-finished\",\"success\":false}}" here).is_none!
  assert $ (compiler_message "not json" here).is_none!

test "an absolute rust path is kept"
  assert_eq (resolve_rust "/x/y.rs" None $ Path.new "/") (PathBuf.from "/x/y.rs")

test "a relative rust path with nothing found falls back to the current directory"
  assert_eq (resolve_rust "nowhere/y.rs" None $ Path.new "/base") (PathBuf.from "/base/nowhere/y.rs")

test "rejects a program that is not cargo"
  assert $ not is_real_cargo (Path.new "/bin/sh")
  assert $ not is_real_cargo (Path.new "/nonexistent/cargo")
```
