# A build script in one call

Every crate written in Voltaic has the same `build.rs`: compile `src/` into
`OUT_DIR`, perhaps a test directory beside it, print the rerun directives, and on
a failure render the diagnostics and exit before rustc reports a missing
`include!`. Forty-nine copies of it were counted across one owner's crates, and
the outliers added the same three things by hand: a directory that may be absent,
a generated list of a directory's modules, and the git revision for `--version`.
This module is that file, so a build script is a call:

```rust,ignore
fn main() {
    voltaic_driver::build::compile_dirs(&[("src", ""), ("tests/vlt", "tests")]);
}
```

`compile_dirs` also writes `OUT_DIR/voltaic.rs`, which defines the `voltaic!`
macro the crate's own Rust includes its modules with (see `INCLUDE_MACRO` below).
`compile_dir` and the rest of the library API are unchanged; this module only
calls them.

```voltaic
import std::path::{Path, PathBuf}
import std::process::Command

import voltaic_diag::Diagnostic

import crate::compile_dir::{Compiled, compile_dir, vlt_in}
import crate::literate::source_stem
```

`out_dir` is the directory cargo gives a build script. It panics outside one,
where there is nothing sensible to write to.

```voltaic
pub out_dir : PathBuf
out_dir = PathBuf::from $ .expect "cargo sets OUT_DIR for a build script" $ std::env::var "OUT_DIR"
```

`compile_dirs_in` compiles each `(source, into)` pair: the Voltaic sources of the
directory `source` into `out.join(into)`, so `("src", "")` writes beside
`voltaic.rs` and `("tests/vlt", "tests")` into `OUT_DIR/tests`. The output
directory is created first, because a test target's `include!` names it whether
or not it has anything in it. A source directory that does not exist is skipped
and names no input: cargo reruns a build script on every build while one of its
rerun paths is missing, so create the directory and touch `build.rs` when it
appears. Every pair is compiled before it returns, so one run reports every
file's diagnostics. The result's `inputs` also name each source directory, whose
rerun directive is what notices a file added or removed.

```voltaic
pub compile_dirs_in : &Path -> &[(&str, &str)] -> Result Compiled (Vec Diagnostic)
compile_dirs_in out dirs =
  mut compiled = Compiled::default ()
  mut diagnostics : Vec Diagnostic = Vec::new ()
  mut it = dirs.iter ()
  loop
    Some pair = it.next () else break
    source = Path::new pair.0
    into   = out.join pair.1
    | (std::fs::create_dir_all $ &into) is Err e =
      shown = into.display ()
      diagnostics.push $ crate::check::io_diagnostic pair.0 (format! \-> "cannot create {shown}: {e}")
      continue
    | !source.is_dir ()                          = continue
    result = compile_dir source $ &into
    | result is Ok done   =
      compiled.inputs.extend done.inputs
      compiled.outputs.extend done.outputs
      compiled.inputs.push $ source.to_path_buf ()
    | result is Err found = diagnostics.extend found
  | diagnostics.is_empty () = Ok compiled
  | _                       = Err diagnostics
```

`compile_dirs` is the build-script edge over it: it compiles into `OUT_DIR`,
writes `OUT_DIR/voltaic.rs`, prints every rerun directive, and on a failure
prints the diagnostics plainly (cargo's output is not a terminal) and exits 1.

```voltaic
pub compile_dirs : &[(&str, &str)] -> Compiled
compile_dirs dirs =
  out = out_dir ()
  write_include_macro $ &out
  result = compile_dirs_in (&out) dirs
  | result is Ok compiled     =
    mut it = compiled.rerun_directives ().into_iter ()
    loop
      Some directive = it.next () else break
      println! \-> "{directive}"
    compiled
  | result is Err diagnostics =
    rendered = voltaic_diag::render (&diagnostics) true
    eprint! \-> "{rendered}"
    std::process::exit 1
```

`INCLUDE_MACRO` is the text of `OUT_DIR/voltaic.rs`. Each crate used to define
the same macro by hand; a crate now includes this file once, where its Rust
starts, and calls the macro:

```rust,ignore
include!(concat!(env!("OUT_DIR"), "/voltaic.rs"));

voltaic!(
    /// The command line.
    pub cli
);
voltaic!(report, store);               // private modules
voltaic!("tests" => golden, run);      // from OUT_DIR/tests
voltaic!(pub features in "features");  // OUT_DIR/features/mod.rs, a `listed` module list
voltaic!(include app);                 // app.rs's items here, in no module
```

A module's documentation and attributes go before its name. The file is
`include!`d rather than exported from this crate because this crate is a build
dependency, which a crate's own code cannot name.

```voltaic
pub const INCLUDE_MACRO : &str = """
  /// Include Voltaic-generated modules from `OUT_DIR` (written by `voltaic_driver::build`).
  #[allow(unused_macros)]
  macro_rules! voltaic {{
      (include $name:ident) => {{
          include!(concat!(env!("OUT_DIR"), "/", stringify!($name), ".rs"));
      }};
      ($(#[$meta:meta])* $vis:vis $name:ident in $dir:literal) => {{
          $(#[$meta])*
          $vis mod $name {{
              include!(concat!(env!("OUT_DIR"), "/", $dir, "/mod.rs"));
          }}
      }};
      ($dir:literal => $($(#[$meta:meta])* $vis:vis $name:ident),+ $(,)?) => {{
          $(
              $(#[$meta])*
              $vis mod $name {{
                  include!(concat!(env!("OUT_DIR"), "/", $dir, "/", stringify!($name), ".rs"));
              }}
          )+
      }};
      ($($(#[$meta:meta])* $vis:vis $name:ident),+ $(,)?) => {{
          $(
              $(#[$meta])*
              $vis mod $name {{
                  include!(concat!(env!("OUT_DIR"), "/", stringify!($name), ".rs"));
              }}
          )+
      }};
  }}
  """

pub write_include_macro : &Path -> ()
write_include_macro out =
  target   = out.join "voltaic.rs"
  _written = .expect "OUT_DIR is writable" $ crate::compile_tree::write_changed (&target) (&format! \-> "{INCLUDE_MACRO}\n")
  ()
```

`listed` writes `OUT_DIR/into/mod.rs`, the module list of the Voltaic sources in
`source`, so a directory whose files are cases, areas or changes needs no list
kept by hand. Each `source/NAME.vlt` (or `NAME.vlt.md`) becomes
`pub mod PREFIXNAME { include!(".../NAME.rs"); }`, with a dash in a name written
as an underscore, in name order. With `each = Some (function, element)` it also
writes `pub fn all() -> Vec<element>`, calling every module's `function()` in
that order. The crate includes the list with `voltaic!(pub name in "into")`.

```voltaic
pub listed : &str -> &str -> &str -> Option (&str, &str) -> PathBuf
listed source into prefix each =
  dir = (out_dir ()).join into
  .expect "OUT_DIR is writable" $ std::fs::create_dir_all $ &dir
  names  = module_names $ Path::new source
  target = dir.join "mod.rs"
  .expect "OUT_DIR is writable" $ crate::compile_tree::write_changed (&target) (&listing (names.as_slice ()) (&dir) prefix each)
  println! \-> "cargo::rerun-if-changed={source}"
  target
```

`module_names` are the stems of a directory's Voltaic sources, sorted; a missing
directory has none. `listing` is the text `listed` writes.

```voltaic
pub module_names : &Path -> Vec String
module_names source =
  mut names : Vec String = ((vlt_in source).iter ().filter_map (\p -> source_stem p)).collect ()
  names.sort ()
  names.dedup ()
  names

pub listing : &[String] -> &Path -> &str -> Option (&str, &str) -> String
listing names dir prefix each =
  mut text = String::new ()
  mut it = names.iter ()
  loop
    Some name = it.next () else break
    shown = module_name prefix name
    path  = (dir.join (format! \-> "{name}.rs")).display ().to_string ()
    text.push_str (&format! \-> "pub mod {shown} {{\n    include!({path:?});\n}}\n")
  | each is Some (function, element) =
    calls : Vec String = (names.iter ().map (\n ->
      shown = module_name prefix n
      format! \-> "{shown}::{function}()")).collect ()
    text.push_str (&format! \-> "pub fn all() -> Vec<{element}> {{\n    vec![{(calls.join ", ")}]\n}}\n")
  text

module_name : &str -> &str -> String
module_name prefix name =
  snake = name.replace '-' "_"
  format! \-> "{prefix}{snake}"
```

`git_rev` is the revision a program's `--version` prints, baked in at build time
as the compile-time variable `variable` (read it with `option_env!`). The
builder's own value wins when it sets one, as a Nix build does: the source is not
a git checkout there. Otherwise it is the short revision of `HEAD`, but only when
the crate is the top of its git work tree, so a crate downloaded from crates.io
into another repository's tree does not report that repository's revision. It
prints the rerun directives that keep the value current: the variable, `HEAD`,
and the branch `HEAD` names.

```voltaic
pub git_rev : &str -> Option String
git_rev variable =
  println! \-> "cargo::rerun-if-env-changed={variable}"
  found = revision variable
  | &found is Some rev = println! \-> "cargo::rustc-env={variable}={rev}"
  found

revision : &str -> Option String
revision variable =
  | std::env::var variable is Ok value =
    return (Some value).filter (\g -> !g.is_empty ())
  Ok dir = std::env::var "CARGO_MANIFEST_DIR" else return None
  manifest = PathBuf::from dir
  top      = (git (&manifest) $ &["rev-parse", "--show-toplevel"])?
  | !same_path (Path::new $ &top) (&manifest) = return None
  watch (&manifest) $ &["rev-parse", "--git-path", "HEAD"]
  | git (&manifest) (&["symbolic-ref", "-q", "HEAD"]) is Some branch = watch (&manifest) $ &["rev-parse", "--git-path", branch.as_str ()]
  git (&manifest) $ &["rev-parse", "--short=12", "HEAD"]

watch : &Path -> &[&str] -> ()
watch dir args =
  Some found = git dir args else return ()
  path = dir.join found
  | path.exists () =
    shown = path.display ()
    println! \-> "cargo::rerun-if-changed={shown}"
  ()

same_path : &Path -> &Path -> bool
same_path a b =
  | a.canonicalize () is Ok x && b.canonicalize () is Ok y = x == y
  | _                                                      = false

git : &Path -> &[&str] -> Option String
git dir args =
  Ok ran = (((Command::new "git").args args).current_dir dir).output () else return None
  | !ran.status.success () = return None
  text = (String::from_utf8_lossy $ &ran.stdout).trim ().to_string ()
  | text.is_empty () = None
  | _                = Some text
```

The tests use a directory of their own under the system's temporary directory.

```voltaic
@cfg test
static NEXT : std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new 0

@cfg test
data Scratch PathBuf

@cfg test
instance Scratch
  fresh : &str -> Self
  fresh tag =
    n     = NEXT.fetch_add 1 std::sync::atomic::Ordering::Relaxed
    pid   = std::process::id ()
    dir   = (std::env::temp_dir ()).join (format! \-> "voltaic-build-{tag}-{pid}-{n}")
    _gone = (std::fs::remove_dir_all $ &dir).ok ()
    .expect "should create" $ std::fs::create_dir_all $ &dir
    Scratch dir

  file : &Self -> &str -> &str -> ()
  file it name text =
    path = it.0.join name
    .expect "should create" $ std::fs::create_dir_all $ .expect "a parent" $ path.parent ()
    .expect "should write" $ std::fs::write path text
    ()

@cfg test
instance Drop Scratch
  drop : &mut Self -> ()
  drop it =
    _dropped = (std::fs::remove_dir_all $ &it.0).ok ()
    ()

test "lists modules in name order, a dash as an underscore"
  names = vec! \-> "a".to_string () \-> "b-c".to_string ()
  text  = listing (names.as_slice ()) (Path::new "/out/x") "" None
  assert_eq! \-> text \-> "pub mod a {{\n    include!(\"/out/x/a.rs\");\n}}\npub mod b_c {{\n    include!(\"/out/x/b-c.rs\");\n}}\n"

test "a prefix and an each function add the collecting function"
  names = vec! \-> "one".to_string () \-> "two".to_string ()
  text  = listing (names.as_slice ()) (Path::new "/o") "c_" (Some ("change", "crate::Change"))
  assert! \-> text.contains "pub mod c_one {{" \-> "{text}"
  assert! \-> text.ends_with "pub fn all() -> Vec<crate::Change> {{\n    vec![c_one::change(), c_two::change()]\n}}\n" \-> "{text}"

test "module names come from plain and literate sources, sorted"
  dir = Scratch::fresh "names"
  dir.file "b.vlt" "main : ()\n"
  dir.file "a.vlt.md" "# a\n"
  dir.file "notes.md" "# not a source\n"
  assert_eq! \-> module_names $ &dir.0 \-> vec! \-> "a".to_string () \-> "b".to_string ()
  assert! \-> (module_names $ Path::new "/nonexistent/voltaic-build").is_empty ()

test "compiles every pair, skips a missing directory and names each source directory"
  root = Scratch::fresh "dirs"
  root.file "src/greet.vlt" "pub greet : String\ngreet = \"hi\".to_string ()\n"
  root.file "tests/vlt/case.vlt" "pub case : u8\ncase = 1\n"
  out      = root.0.join "out"
  src      = (root.0.join "src").display ().to_string ()
  tests    = (root.0.join "tests/vlt").display ().to_string ()
  missing  = (root.0.join "spec").display ().to_string ()
  compiled = .expect "should compile" $ compile_dirs_in (&out) (&[(src.as_str (), ""), (tests.as_str (), "tests"), (missing.as_str (), "spec")])
  assert! \-> (out.join "greet.rs").is_file ()
  assert! \-> ((out.join "tests").join "case.rs").is_file ()
  assert! \-> (out.join "spec").is_dir ()
  assert! \-> compiled.inputs.contains (&(PathBuf::from $ &src))
  assert! \-> !compiled.inputs.contains (&(PathBuf::from $ &missing))
  assert_eq! \-> compiled.outputs.len () \-> 2

test "reports every failing directory"
  root = Scratch::fresh "failing"
  root.file "a/bad.vlt" "pub bad : u8\nbad = (\n"
  root.file "b/worse.vlt" "pub worse : u8\nworse = (\n"
  out = root.0.join "out"
  a   = (root.0.join "a").display ().to_string ()
  b   = (root.0.join "b").display ().to_string ()
  | compile_dirs_in (&out) (&[(a.as_str (), "a"), (b.as_str (), "b")]) is Err found = assert! \-> found.len () >= 2 \-> "{found:?}"
  | _                                                                               = panic! \-> "a syntax error should fail the build"

test "the macro file holds the voltaic macro"
  root = Scratch::fresh "macro"
  write_include_macro $ &root.0
  text = .expect "should read" $ std::fs::read_to_string $ root.0.join "voltaic.rs"
  assert! \-> text.contains "macro_rules! voltaic {{"
  assert! \-> text.contains "(include $name:ident)"

test "a revision the builder gives wins"
  expected = (std::env::var "PATH").ok ()
  assert_eq! \-> revision "PATH" \-> expected

test "a crate that is not the top of its work tree has no revision"
  assert_eq! \-> revision "VOLTAIC_BUILD_TEST_NEVER_SET" \-> None
```
