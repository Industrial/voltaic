# Signatures of the crates a program depends on

Lattice can infer through a call into a dependency when it knows the callee's type.
Those types are kept as signature sidecars under `target/voltaic/sigs`, one per locked
package, and this module finds and reads the ones a program imports from.
[doc 112, Dependency Signatures](<../../../docs/112 - 114 - Dependency Signatures.md>) is the design.

`Locked` is one package of `Cargo.lock`: whether the workspace depends on it directly,
and whether it is a local path. `Package` is the same entry while the lock is read.

```voltaic
@!voltaic::propagate

import std::path::Path

pub const RUSTDOC_FORMAT : u32 = 61

@derive Debug Clone PartialEq Eq
pub data Locked
  pub name    String
  pub version String
  pub direct  bool
  pub local   bool

@derive Debug Clone Default
data Package
  name         String
  version      String
  sourced      bool
  dependencies (Vec String)
```

`lock_root` climbs from a source to the directory holding `Cargo.lock`. `target_dir`,
`sigs_dir` and `sig_file` name where a package's sidecar is; the file name includes the
rustdoc format the sidecar was made from.

```voltaic
pub lock_root : &Path -> Option PathBuf
lock_root from =
  | from.as_os_str ().is_empty () =
    return None
  mut here    = from.canonicalize ().unwrap_or_else (\_ -> from.to_path_buf ())
  mut climbed = 0
  loop
    | !(climbed < 16) =
      break

    | (here.join "Cargo.lock").is_file () =
      return Some here
    here := here.parent ()? .to_path_buf ()
    climbed += 1
  None

pub target_dir : &Path -> PathBuf
target_dir root =
  | std::env::var "CARGO_TARGET_DIR" is Ok chosen && !chosen.is_empty () =
    return root.join chosen
  root.join "target"

pub sigs_dir : &Path -> PathBuf
sigs_dir root = ((target_dir root).join "voltaic").join "sigs"

pub sig_file : &str -> &str -> String
sig_file name version = format! \-> "{(name.replace "-" "_")}-{version}-{RUSTDOC_FORMAT}.vlt.sig"
```

`locked_packages` parses the lock file.

```voltaic
pub locked_packages : &str -> Vec Locked
locked_packages text =
  mut packages : Vec Package = Vec::new ()
  mut listing = false
  mut it = text.lines ()
  loop
    Some raw = it.next () else break
    line = raw.trim ()
    | line == "[[package]]" =
      packages.push (Package::default ())
      listing := false
      continue
    Some last = packages.last_mut () else continue
    | listing && line.starts_with ']' =
      listing := false
    | listing                         =
      word = line.trim_matches (\c -> c == '"' || c == ',')
      | word.split_whitespace ().next () is Some named = last.dependencies.push (named.to_string ())
    | line == "dependencies = ["      =
      listing := true
    | line.starts_with "name = "      =
      last.name := unquoted line
    | line.starts_with "version = "   =
      last.version := unquoted line
    | line.starts_with "source = "    =
      last.sourced := true
  mut direct : Vec String = Vec::new ()
  mut it = packages.iter ()
  loop
    Some local = it.next () else break
    | !local.sourced = direct.extend (local.dependencies.iter ().cloned ())
  mut found = Vec::new ()
  mut it = packages.iter ()
  loop
    Some package = it.next () else break
    | package.name.is_empty () =
      continue
    found.push (Locked {
      name = package.name.clone (),
      version = package.version.clone (),
      direct = direct.contains (&package.name),
      local = !package.sourced,
    })
  found

unquoted : &str -> String
unquoted line =
  value = (line.split_once '=').map_or "" (\pair -> pair.1)
  (value.trim ().trim_matches '"').to_string ()
```

`direct_dependencies` names the crates a source may reach by name, the direct
dependencies in the `Cargo.lock` above it and the workspace's own packages (a binary reaches
its library by name), spelled as Rust spells them (`-` read as `_`).
[`dotted`](dotted.vlt.md) reads them as modules at the head of a dotted path; only the
name is needed, never the dependency's signatures.

```voltaic
pub direct_dependencies : &Path -> Vec String
direct_dependencies from =
  Some root = lock_root from else return Vec::new ()
  Ok text = std::fs::read_to_string $ root.join "Cargo.lock" else return Vec::new ()
  locked = locked_packages $ &text
  ((locked.iter ().filter (\l -> l.direct || l.local)).map (\l -> l.name.replace "-" "_")).collect ()
```

`dependency_signatures` builds the declarations for one program. For each crate the
program imports from that matches exactly one locked package, it reads that sidecar and
absorbs it. The standard library's sidecar is large, so only the entries whose names
appear in the program's text are taken from it.

```voltaic
pub dependency_signatures : &Program -> &Path -> Declarations
dependency_signatures program from =
  mut known = Declarations::empty ()
  Some root = lock_root from else return known
  Ok lock = std::fs::read_to_string $ root.join "Cargo.lock" else return known
  packages = locked_packages $ &lock
  imports = imported_paths program
  mut heads : Vec String = Vec::new ()
  mut it = imports.iter ()
  loop
    Some pair = it.next () else break
    head = (pair.0.split "::").next ().unwrap_or ""
    | !head.is_empty () && !crate::resolve::FOREIGN.contains (&head) && !heads.contains (&head.to_string ()) = heads.push (head.to_string ())
  dir = sigs_dir $ &root
  mut it = heads.iter ()
  loop
    Some head = it.next () else break
    matching : Vec (&Locked) = (packages.iter ().filter (\p -> p.name.replace "-" "_" == *head)).collect ()
    | matching.len () != 1 =
      continue
    Ok text = std::fs::read_to_string $ dir.join (sig_file (&matching[0].name) $ &matching[0].version) else continue
    absorb (&mut known) head (&voltaic_lattice::read_sidecar (&text)) $ imports.as_slice ()
    known.conversions.extend (conversions_of (&text) head $ imports.as_slice ())
    listed = implements_of (&text) head
    known.implements.extend (localised (listed.as_slice ()) $ imports.as_slice ())
    known.dependencies.push (head.clone ())
  standard = std_sig_files $ &dir
  | !STD_HIDDEN.get () && standard.len () == 1 && std::fs::read_to_string (&standard[0]) is Ok text =
    whole = std_sidecar (&standard[0]) $ &text
    words = words_of $ &format! \-> "{program | ?}"
    absorb (&mut known) "" (&relevant (&whole.0) (&words)) $ imports.as_slice ()
    named : Vec (String, String) = (whole.1.iter ().filter (\row -> words.contains (crate::implemented::last_of $ &row.1))).cloned ().collect ()
    known.implements.extend (localised (named.as_slice ()) $ imports.as_slice ())
  known
```

`StdHidden` reads as if the sigs directory held no standard-library sidecar, for as long
as it is held. `bootstrap.sh` regenerates the compiler with no `target/voltaic/sigs` at all,
and `seed/SEED.md`'s R6 paragraph requires the compiler's own generated Rust to be
byte-identical with and without that input, so the migrator's `mut` rewrite keeps a `mut`
that only the standard library's signatures could infer
([#697](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>)).
It is ambient and thread-local for the reason [`ShadowReading`](scope.vlt.md) is: the
inference reaches this module through `fold`, `annotate` and `borrow`, none of which can
be handed a flag, and the suite's parallel tests must not see each other's.

```voltaic
@derive Debug
pub data StdHidden
  previous bool

pub StdHidden::enter : Self
StdHidden::enter = StdHidden {
  previous = STD_HIDDEN.replace true,
}

instance Drop StdHidden
  drop : &mut Self -> ()
  drop it =
    STD_HIDDEN.set it.previous
    ()

rust """
  thread_local! {{
      /// Whether the standard library's sidecar is read as absent.
      static STD_HIDDEN: std::cell::Cell<bool> = const {{ std::cell::Cell::new(false) }};
  }}
"""
```

`implements_of` reads which traits each type of a sidecar implements, and
`conversions_of` its `From` instances.

```voltaic
pub implements_of : &str -> &str -> Vec (String, String)
implements_of text head =
  mut found = Vec::new ()
  mut it = text.lines ()
  loop
    Some line = it.next () else break
    Some halves = line.trim ().split_once " implements " else continue
    | halves.0.contains ' ' || halves.0.starts_with '#' =
      continue
    found.push (qualified head halves.0, halves.1.trim ().to_string ())
  found

localised : &[(String, String)] -> &[(String, String)] -> Vec (String, String)
localised rows imports = (rows.iter ().map (\row -> (local_text (&row.0) imports, row.1.clone ()))).collect ()
```

`relevant` and `wanted` filter a sidecar down to the words a program uses.

```voltaic
relevant : &voltaic_lattice::Sidecar -> &std::collections::BTreeSet String -> voltaic_lattice::Sidecar
relevant whole words =
  mut kept = voltaic_lattice::Sidecar::new ()
  kept.published := (whole.published.iter ().filter (\row -> wanted (&row.name) words)).cloned ().collect ()
  kept.members := (whole.members.iter ().filter (\m -> words.contains (&m.name))).cloned ().collect ()
  kept

wanted : &str -> &std::collections::BTreeSet String -> bool
wanted name words =
  | name.split_once '.' is Some field =
    return words.contains field.1
  mut parts = name.rsplit "::"
  last      = parts.next ().unwrap_or name
  | !words.contains last =
    return false
  parts.next ().is_none_or (\before -> words.contains before)

words_of : &str -> std::collections::BTreeSet String
words_of text = (((text.split (\c -> !is_word_char c)).filter (\w -> !w.is_empty ())).map String::from).collect ()

is_word_char : char -> bool
is_word_char c = c.is_alphanumeric () || c == '_'
```

`std_sidecar` reads the standard library's sidecar once and holds it, keyed by the
file's path, size and modification time.

```voltaic
pub std_sig_files : &Path -> Vec PathBuf
std_sig_files dir =
  Ok entries = std::fs::read_dir dir else return Vec::new ()
  suffix = format! \-> "-{RUSTDOC_FORMAT}.vlt.sig"
  mut found : Vec PathBuf = (((entries.filter_map Result::ok).map (\e -> e.path ())).filter (\p -> is_std_sig p $ &suffix)).collect ()
  found.sort ()
  found

is_std_sig : &Path -> &str -> bool
is_std_sig path suffix = (path.file_name ().and_then (\n -> n.to_str ())).is_some_and (\n -> n.starts_with "std-" && n.ends_with suffix)

std_sidecar : &Path -> &str -> (voltaic_lattice::Sidecar, Vec (String, String))
std_sidecar path text =
  stamp    = (std::fs::metadata path).ok ().and_then (\m -> m.modified ().ok ())
  key      = (path.to_path_buf (), text.len (), stamp)
  mut held = STD_SIDECAR.lock ().unwrap_or_else std::sync::PoisonError::into_inner
  | &*held is Some cached && cached.0 == key =
    return cached.1.clone ()
  read = (voltaic_lattice::read_sidecar text, implements_of text "")
  *held := Some (key, read.clone ())
  read

type StdHeld = Option ((PathBuf, usize, Option std::time::SystemTime), (voltaic_lattice::Sidecar, Vec (String, String)))

static STD_SIDECAR : std::sync::Mutex StdHeld = std::sync::Mutex::new None

qualified : &str -> &str -> String
qualified head name =
  | head.is_empty () = name.to_string ()
  | _                = format! \-> "{head}::{name}"

pub conversions_of : &str -> &str -> &[(String, String)] -> Vec (String, String)
conversions_of text head imports =
  mut found = Vec::new ()
  mut it = text.lines ()
  loop
    Some line = it.next () else break
    Some halves = line.trim ().split_once " from " else continue
    | halves.0.contains ' ' || halves.0.contains '.' || halves.0.starts_with '#' =
      continue
    target = local_text (&format! \-> "{head}::{halves.0}") imports
    source =
      | halves.1.trim () == "*" = "*".to_string ()
      | _                       = local_text (halves.1.trim ()) imports
    found.push (target, source)
  found
```

`absorb` adds a sidecar's entries to the declarations under the names the program
imported them as.

```voltaic
absorb : &mut Declarations -> &str -> &voltaic_lattice::Sidecar -> &[(String, String)] -> ()
absorb known head sidecar imports =
  mut it = sidecar.published.iter ()
  loop
    Some row = it.next () else break
    judged    = voltaic_lattice::Judgement::read $ &row.judgement
    typed     = local_text (&judged.ty) imports
    variables = type_variables_of $ &typed
    ty        = voltaic_lattice::from_text $ &typed
    | row.name.split_once '.' is Some field =
      kind =
        | sidecar.member field.0 field.1 is Some listed && !listed.is_field = voltaic_lattice::MemberKind::Method
        | _                                                                 = voltaic_lattice::MemberKind::Field
      held = voltaic_lattice::Member {
        owner = local_text (&qualified head field.0) imports,
        name = field.1.to_string (),
        ty,
        kind,
      }
      | kind == voltaic_lattice::MemberKind::Method = known.foreign.push held
      | _                                           = known.members.push held
      continue
    full  = qualified head $ &row.name
    shape = crate::unpublished::written_shape $ (typed.rsplit " -> ").next ().unwrap_or ""
    known.external.push (full.clone (), ty.clone (), variables.clone ())
    | !head.is_empty () && shape != 0 = known.fallible.push (called $ &full, shape)
    mut it1 = imports.iter ()
    loop
      Some pair = it1.next () else break
      | full == pair.0                                             =
        known.external.push (pair.1.clone (), ty.clone (), variables.clone ())
        | !head.is_empty () && shape != 0 = known.fallible.push (called $ &pair.1, shape)
      | full.strip_prefix (&format! \-> "{pair.0}::") is Some rest =
        known.external.push (format! \-> "{pair.1}::{rest}", ty.clone (), variables.clone ())
        | !head.is_empty () && shape != 0 = known.fallible.push (called $ &format! \-> "{pair.1}::{rest}", shape)
  ()

called : &str -> String
called name =
  | name.contains "::" = format! \-> "@{name}"
  | _                  = name.to_string ()
```

`imported_paths` lists each imported name with its full path. `local_text` rewrites a
type's text from full paths to the local names, and `type_variables_of` lists the type
variables in a signature.

```voltaic
pub imported_paths : &Program -> Vec (String, String)
imported_paths program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Import decl = item else continue
    path = decl.path.as_str ()
    | path.find '{' is Some open =
      prefix = path[0..open].trim_end_matches "::"
      inner  = path[open + 1..path.len ()].trim_end_matches '}'
      mut it1 = inner.split ','
      loop
        Some piece = it1.next () else break
        found.extend (one_import (&format! \-> "{prefix}::{(piece.trim ())}") None)
      continue
    found.extend (one_import path $ decl.alias.as_ref ().map (\a -> a.text.as_str ()))
  found

one_import : &str -> Option (&str) -> Option (String, String)
one_import written alias =
  pair  = (written.split_once " as ").unwrap_or (written, "")
  named = pair.0.trim ()
  | named.ends_with "::" || named.ends_with '*' =
    return None
  last = (named.rsplit "::").next ().unwrap_or named
  local =
    | alias is Some spelled       = spelled.to_string ()
    | !pair.1.trim ().is_empty () = pair.1.trim ().to_string ()
    | _                           = last.to_string ()
  Some (named.to_string (), local)

pub local_text : &str -> &[(String, String)] -> String
local_text text imports =
  mut out  = String::new ()
  mut word = String::new ()
  mut it = text.chars ()
  loop
    Some c = it.next () else break
    | path_char c =
      word.push c
      continue
    out.push_str (&local_name (&word) imports)
    word.clear ()
    out.push c
  out.push_str (&local_name (&word) imports)
  out

local_name : &str -> &[(String, String)] -> String
local_name word imports =
  | !word.contains "::" =
    return word.to_string ()

  | imports.iter ().find (\pair -> pair.0 == word) is Some pair =
    return pair.1.clone ()
  last = (word.rsplit "::").next ().unwrap_or word
  head = (word.split "::").next ().unwrap_or word
  | imports.iter ().find (\pair -> pair.1 == last && pair.0.starts_with (&format! \-> "{head}::")) is Some pair = pair.1.clone ()
  | _                                                                                                           = word.to_string ()

path_char : char -> bool
path_char c = c.is_alphanumeric () || c == '_' || c == ':'

pub type_variables_of : &str -> Vec String
type_variables_of text =
  mut found : Vec String = Vec::new ()
  mut it = text.split (\c -> !path_char c)
  loop
    Some word = it.next () else break
    | is_variable word && !found.contains (&word.to_string ()) = found.push (word.to_string ())
  found

is_variable : &str -> bool
is_variable word = word.len () == 1 && word.chars ().all (\c -> c.is_ascii_lowercase ())

test "a lock file's direct dependencies are the ones a local package names"
  text  = "version = 4\n\n[[package]]\nname = \"app\"\nversion = \"0.1.0\"\ndependencies = [\n \"probe\",\n]\n\n[[package]]\nname = \"probe\"\nversion = \"0.2.0\"\nsource = \"registry+https://github.com/rust-lang/crates.io-index\"\ndependencies = [\n \"deep 1.0.0\",\n]\n\n[[package]]\nname = \"deep\"\nversion = \"1.0.0\"\nsource = \"registry+https://github.com/rust-lang/crates.io-index\"\n"
  found = locked_packages text
  assert_eq! \-> found.len () \-> 3
  assert_eq! \-> found[1].name \-> "probe"
  assert_eq! \-> found[1].version \-> "0.2.0"
  assert! \-> found[1].direct
  assert! \-> !found[2].direct \-> "a dependency of a dependency is not imported"
  assert! \-> !found[0].direct \-> "a local package nothing depends on is not a dependency"
  assert! \-> found[0].local && !found[1].local

test "a path dependency is a local package another local package names"
  text  = "version = 4\n\n[[package]]\nname = \"app\"\nversion = \"0.1.0\"\ndependencies = [\n \"kin\",\n]\n\n[[package]]\nname = \"kin\"\nversion = \"0.3.0\"\n"
  found = locked_packages text
  assert_eq! \-> found.len () \-> 2
  assert! \-> found[1].direct && found[1].local \-> "it has no source, and it is imported all the same"
  assert! \-> !found[0].direct

test "the cache file names the crate, its version and the format"
  assert_eq! \-> sig_file "probe" "0.2.0" \-> "probe-0.2.0-61.vlt.sig"
  assert_eq! \-> sig_file "lsp-server" "0.10.0" \-> "lsp_server-0.10.0-61.vlt.sig" \-> "the crate's name as rustdoc and an import spell it"

test "a qualified type is spelled the way the program imported it"
  imports = vec! \-> ("probe::Point".to_string (), "Point".to_string ())
  assert_eq! \-> local_text "f64 -> f64 -> probe::Point" $ imports.as_slice () \-> "f64 -> f64 -> Point"
  assert_eq! \-> local_text "Option<probe::Line>" $ imports.as_slice () \-> "Option<probe::Line>" \-> "a type the program did not import keeps its path"

test "type variables are single lowercase letters, and primitives are not"
  assert_eq! \-> type_variables_of "a -> Vec<(a, b)> -> &mut u8" \-> vec! \-> "a".to_string () \-> "b".to_string ()

test "a grouped import names each member under its own name or alias"
  program = (voltaic_parser::parse_source "import probe::{{Point, parse as read}}\n\nf : u8\nf = 1\n").expect "should parse"
  found   = imported_paths $ &program
  assert_eq! \-> found \-> vec! \-> ("probe::Point".to_string (), "Point".to_string ()) \-> ("probe::parse".to_string (), "read".to_string ())
```
