# What each tool does

Every tool is a function from a request to `Result Response String`. The `Err` side
is for a request that cannot be answered, such as a path that cannot be read. A
source that fails to compile is an `Ok` response whose `ok` is false and whose
`diagnostics` say why. Each function is followed by its request and response types,
which are also the JSON schemas the client sees. A response that carries diagnostics
also carries `schema`, the version of the diagnostic format.

Every tool that takes a source reads it through `voltaic_driver::voltaic_text`, so a
literate `.vlt.md` and a plain `.vlt` are accepted alike.

```voltaic
@!voltaic::propagate

import voltaic_driver::diagnose

import crate::diagnostic::diagnostic_from_voltaic
```

`build` transpiles one file and writes the `.vrs` beside it with its `.vrs.map`
sidecar. A parse failure, or an analysis that leaves something open, answers `ok:
false` with the diagnostics and writes nothing. Otherwise it lints, emits with a
source map, writes both files, and answers their paths with the lint's diagnostics.

```voltaic
pub build : &BuildRequest -> Result BuildResponse String
build request =
  path   = std::path::Path::new $ &request.path
  shown  = request.path.clone ()
  raw    = (std::fs::read_to_string path).map_err (\e -> format! \-> "cannot read {shown}: {e}")
  source = voltaic_driver::voltaic_text path raw

  mut program =
    | (voltaic_parser::parse_source $ &source) is Ok parsed   = parsed
    | (voltaic_parser::parse_source $ &source) is Err failure =
      return Ok (BuildResponse {
        schema = voltaic_diag::WIRE_SCHEMA,
        ok = false,
        output = None,
        map = None,
        diagnostics = ((diagnose path (&source) (&failure)).iter ().map diagnostic_from_voltaic).collect (),
      })

  analysis = voltaic_driver::analyse_at (&mut program) (std::path::Path::new $ &request.path)
  open = analysis.open
  | !open.is_empty () =
    return Ok (BuildResponse {
      schema = voltaic_diag::WIRE_SCHEMA,
      ok = false,
      output = None,
      map = None,
      diagnostics = ((voltaic_driver::refusals path (&source) (open.as_slice ())).iter ().map diagnostic_from_voltaic).collect (),
    })

  diagnostics = voltaic_driver::lint path (&source) (Some $ &program)
  scope   = voltaic_emit::MethodScope::enter $ voltaic_emit::MethodTable::from_spans $ analysis.methods.as_slice ()
  emitted = voltaic_emit::emit_with_map (&program) (&source) (&request.path)
  drop scope
  generated = emitted.0
  map       = emitted.1

  output = voltaic_driver::replace_suffix path "vrs"
  out_shown = output.display ().to_string ()
  ((std::fs::write (&output) (&generated)).map_err (\e -> format! \-> "cannot write {out_shown}: {e}"))?

  mut map_name = (output.file_name ().expect "a name").to_os_string ()
  map_name.push ".map"
  map_path  = output.with_file_name map_name
  map_shown = map_path.display ().to_string ()
  ((std::fs::write (&map_path) (voltaic_diag::render_map $ &map)).map_err (\e -> format! \-> "cannot write {map_shown}: {e}"))?

  Ok (BuildResponse {
    schema = voltaic_diag::WIRE_SCHEMA,
    ok = true,
    output = Some out_shown,
    map = Some map_shown,
    diagnostics = (diagnostics.iter ().map diagnostic_from_voltaic).collect (),
  })

@derive Debug Clone serde::Deserialize schemars::JsonSchema
pub data BuildRequest
  pub path String

@derive Debug Clone serde::Serialize schemars::JsonSchema
pub data BuildResponse
  pub schema u64
  pub ok     bool
  @serde skip_serializing_if "Option::is_none"
  pub output (Option String)
  @serde skip_serializing_if "Option::is_none"
  pub map (Option String)
  pub diagnostics (Vec Diagnostic)
```

`check` is `voltaic_driver::check`: transpile, compile the generated Rust with rustc,
and report rustc's diagnostics against the Voltaic source. `ok` is whether the check
passed.

```voltaic
pub check : &CheckRequest -> Result CheckResponse String
check request =
  path   = std::path::Path::new $ &request.path
  shown  = request.path.clone ()
  raw    = (std::fs::read_to_string path).map_err (\e -> format! \-> "cannot read {shown}: {e}")
  source = voltaic_driver::voltaic_text path raw

  outcome = voltaic_driver::check path (&source)
  Ok (CheckResponse {
    schema = voltaic_diag::WIRE_SCHEMA,
    ok = !outcome.failed,
    diagnostics = (outcome.diagnostics.iter ().map diagnostic_from_voltaic).collect (),
  })

@derive Debug Clone serde::Deserialize schemars::JsonSchema
pub data CheckRequest
  pub path String

@derive Debug Clone serde::Serialize schemars::JsonSchema
pub data CheckResponse
  pub schema      u64
  pub ok          bool
  pub diagnostics (Vec Diagnostic)
```

`format` answers the canonical formatting of a file as text, with `changed` saying
whether it differs from what is on disk. It never writes. A file that does not parse
answers `ok: false` with the parse diagnostics.

```voltaic
pub format : &FormatRequest -> Result FormatResponse String
format request =
  path   = std::path::Path::new $ &request.path
  shown  = request.path.clone ()
  raw    = (std::fs::read_to_string path).map_err (\e -> format! \-> "cannot read {shown}: {e}")
  source = voltaic_driver::voltaic_text path raw

  program =
    | (voltaic_parser::parse_source $ &source) is Ok parsed   = parsed
    | (voltaic_parser::parse_source $ &source) is Err failure =
      return Ok (FormatResponse {
        schema = voltaic_diag::WIRE_SCHEMA,
        ok = false,
        formatted = None,
        changed = false,
        diagnostics = ((diagnose path (&source) (&failure)).iter ().map diagnostic_from_voltaic).collect (),
      })

  formatted = voltaic_fmt::format (&program) (&source)
  Ok (FormatResponse {
    schema = voltaic_diag::WIRE_SCHEMA,
    ok = true,
    changed = formatted != source,
    formatted = Some formatted,
    diagnostics = Vec::new (),
  })

@derive Debug Clone serde::Deserialize schemars::JsonSchema
pub data FormatRequest
  pub path String

@derive Debug Clone serde::Serialize schemars::JsonSchema
pub data FormatResponse
  pub schema u64
  pub ok     bool
  @serde skip_serializing_if "Option::is_none"
  pub formatted (Option String)
  pub changed     bool
  pub diagnostics (Vec Diagnostic)
```

`SECTIONS` is the language reference, one Markdown file of `reference/` per section,
compiled into the binary under the name a request asks for
([doc 102](<../../../docs/102 - 104 - The Reference Docs Rewrite.md>)). `reference`
answers the section named, or `index` when none is, and an unknown name is an error
that lists the names there are.

```voltaic
pub const SECTIONS : &[(&str, &str)] = &[("index", include_str! \-> "../reference/index.md"), ("lexical-structure", include_str! \-> "../reference/lexical-structure.md"), ("items", include_str! \-> "../reference/items.md"), ("types", include_str! \-> "../reference/types.md"), ("expressions", include_str! \-> "../reference/expressions.md"), ("patterns", include_str! \-> "../reference/patterns.md"), ("statements-and-control-flow", include_str! \-> "../reference/statements-and-control-flow.md"), ("beyond-the-grammar", include_str! \-> "../reference/beyond-the-grammar.md"), ("diagnostic-codes", include_str! \-> "../reference/diagnostic-codes.md")]

pub reference : &ReferenceRequest -> Result ReferenceResponse String
reference request =
  name = request.section.as_deref ().unwrap_or "index"
  | SECTIONS.iter ().find (\entry -> entry.0 == name) is Some entry = Ok (ReferenceResponse {
    section = name.to_string (),
    reference = entry.1.to_string (),
  })
  | _                                                               =
    names = (((SECTIONS.iter ().map (\entry -> entry.0.to_string ())).collect () : Vec String)).join ", "
    Err $ format! \-> "no reference section `{name}`; the sections are {names}"

@derive Debug Clone serde::Deserialize schemars::JsonSchema
pub data ReferenceRequest
  @serde default
  pub section (Option String)

@derive Debug Clone serde::Serialize schemars::JsonSchema
pub data ReferenceResponse
  pub section   String
  pub reference String
```

`source_map` answers which source position is behind a line of generated Rust. The
path may name the `.vrs` or its `.vrs.map`; the map is read and parsed, and the line
and column, the column defaulting to 1, are resolved through it. A position with no
source behind it answers a `reason` in place of a position: `out-of-range` when the
`.vrs` has no such line, `synthetic` when the compiler wrote the line itself.

```voltaic
pub source_map : &SourceMapRequest -> Result SourceMapResponse String
source_map request =
  vrs    = std::path::Path::new $ &request.path
  shown  = request.path.clone ()
  is_map = vrs.extension ().is_some_and (\e -> e == "map")
  map_path =
    | is_map = vrs.to_path_buf ()
    | _      =
      named    = ~vrs.file_name ().ok_or_else (\-> format! \-> "{shown} names no file")
      mut name = named? .to_os_string ()
      name.push ".map"
      vrs.with_file_name name

  map_shown = map_path.display ().to_string ()
  source_text = ~(std::fs::read_to_string $ &map_path).map_err (\e -> format! \-> "cannot read {map_shown}: {e}. `voltaic_build` writes it beside the .vrs")
  map         = (voltaic_diag::parse_map $ &source_text?).map_err (\e -> format! \-> "{map_shown} is not a source map: {e}")

  column = request.column.unwrap_or 1
  | map.resolve request.line column is Some at = Ok (SourceMapResponse {
    source = Some $ map.source_path.clone (),
    line = Some at.0,
    column = Some at.1,
    reason = None,
  })
  | map.resolve request.line column is None    =
    reason =
      | request.line == 0 || request.line > map.len () = "out-of-range: the .vrs has no such line"
      | _                                              = "synthetic: Voltaic emitted this line and no .vlt line is behind it"
    Ok (SourceMapResponse {
      source = Some $ map.source_path.clone (),
      line = None,
      column = None,
      reason = Some $ reason.to_string (),
    })

@derive Debug Clone serde::Deserialize schemars::JsonSchema
pub data SourceMapRequest
  pub path String
  pub line usize
  @serde default
  pub column (Option usize)

@derive Debug Clone serde::Serialize schemars::JsonSchema
pub data SourceMapResponse
  @serde skip_serializing_if "Option::is_none"
  pub source (Option String)
  @serde skip_serializing_if "Option::is_none"
  pub line (Option usize)
  @serde skip_serializing_if "Option::is_none"
  pub column (Option usize)
  @serde skip_serializing_if "Option::is_none"
  pub reason (Option String)
```

`skeleton` answers a function's skeleton
([doc 120](<../../../docs/120 - 122 - Program Skeleton.md>)) by running
`voltaic explain --json` and passing its `functions` through, with the format's
version. With no `name` it asks for every function. The command's standard error is
the error when it fails.

`voltaic_binary` finds the `voltaic` to run: the file the `VOLTAIC` environment
variable names, then one beside this server or one directory up from it, then the
first on `PATH`.

```voltaic
pub skeleton : &SkeletonRequest -> Result SkeletonResponse String
skeleton request =
  voltaic     = (voltaic_binary ()).ok_or_else (\-> "no `voltaic` binary found beside this server, in VOLTAIC or on PATH; the skeleton is `voltaic explain --json`'s".to_string ())
  mut command = std::process::Command::new $ &voltaic
  command.arg "explain"
  | request.name.as_deref () is Some name = command.arg name
  | _                                     = command.arg "--all"
  command.arg (&request.path)
  command.arg "--json"
  shown = voltaic.display ().to_string ()
  out   = command.output ().map_err (\e -> format! \-> "cannot run {shown}: {e}")
  | !out.status.success () =
    said = String::from_utf8_lossy $ &out.stderr
    return Err $ said.trim_end ().to_string ()
  text = String::from_utf8_lossy $ &out.stdout
  document : serde_json::Value = (serde_json::from_str $ &text).map_err (\e -> format! \-> "`voltaic explain --json` printed something other than JSON: {e}")
  version = ((document.get "skeleton").and_then (\v -> v.as_u64 ())).unwrap_or 0
  functions = ((document.get "functions").and_then (\f -> f.as_array ())).cloned ().unwrap_or_default ()
  Ok (SkeletonResponse {
    skeleton = version,
    functions,
  })

pub voltaic_binary : Option PathBuf
voltaic_binary =
  | std::env::var_os "VOLTAIC" is Some named && (Path::new $ &named).is_file () =
    return Some $ PathBuf::from named
  here   = (std::env::current_exe ()).unwrap_or_default ()
  beside = ~(here.parent ().into_iter ().flat_map (\dir -> [dir.join "voltaic", dir.join "../voltaic"])).find (\p -> p.is_file ())
  | beside is Some found =
    return Some found
  ~(std::env::var_os "PATH").and_then (\paths -> ((std::env::split_paths $ &paths).map (\dir -> dir.join "voltaic")).find (\p -> p.is_file ()))

@derive Debug Clone serde::Deserialize schemars::JsonSchema
pub data SkeletonRequest
  pub path String
  @serde default
  pub name (Option String)

@derive Debug Clone serde::Serialize schemars::JsonSchema
pub data SkeletonResponse
  pub skeleton  u64
  pub functions (Vec serde_json::Value)
```
