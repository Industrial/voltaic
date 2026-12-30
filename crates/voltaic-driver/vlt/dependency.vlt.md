# Signatures of the crates a program depends on

Lattice can infer through a call into a dependency when it knows the callee's type.
Those types are kept as signature sidecars under `target/voltaic/sigs`, one per locked
package, and this module finds and reads the ones a program imports from.
[doc 112, Dependency Signatures](<../../../docs/112 - 114 - Dependency Signatures.md>) is the design.

`Locked` is one package of `Cargo.lock`: whether the workspace depends on it directly,
and whether it is a local path. `Package` is the same entry while the lock is read.

```voltaic
import std.path.Path

pub RUSTDOC_FORMAT : u32 = 61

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
lock_root from = 'done
  | from.as_os_str!.is_empty! = None
  | _                         =
    here    = from.canonicalize!.unwrap_or_else (_ -> from.to_path_buf!)
    climbed = 0
    loop
      | not (climbed < 16) =
        break

      | (here.join "Cargo.lock").is_file! =
        break 'done Some here
      here = here.parent!? .to_path_buf!
      climbed += 1
    None

pub target_dir : &Path -> PathBuf
target_dir root =
  | std.env.var "CARGO_TARGET_DIR" is Ok chosen and not chosen.is_empty! = root.join chosen
  | _                                                                    = root.join "target"

pub sigs_dir : &Path -> PathBuf
sigs_dir root = ((target_dir root).join "voltaic").join "sigs"

pub sig_file : &str -> &str -> String
sig_file name version = format "{(name.replace "-" "_")}-{version}-{RUSTDOC_FORMAT}.vlt.sig"
```

`locked_packages` parses the lock file.

```voltaic
pub locked_packages : &str -> Vec Locked
locked_packages text =
  packages : Vec Package = Vec.new!
  listing = false
  it = text.lines!
  loop
    Some raw = it.next! else break
    line = raw.trim!
    | line == "[[package]]"           =
      packages.push Package.default!
      listing = false
    | packages.last_mut! is Some last =
      | listing and line.starts_with ']' =
        listing = false
      | listing                          =
        word = line.trim_matches (c -> c == '"' or c == ',')
        | word.split_whitespace!.next! is Some named = last.dependencies.push named.to_string!
      | line == "dependencies = ["       =
        listing = true
      | line.starts_with "name = "       =
        last.name = unquoted line
      | line.starts_with "version = "    =
        last.version = unquoted line
      | line.starts_with "source = "     =
        last.sourced = true
  direct : Vec String = Vec.new!
  it = packages.iter!
  loop
    Some local = it.next! else break
    | not local.sourced = direct.extend (local.dependencies.iter!.cloned!)
  found = Vec.new!
  it = packages.iter!
  loop
    Some package = it.next! else break
    | package.name.is_empty! = ()
    | _                      = found.push (Locked
      name: package.name.clone!
      version: package.version.clone!
      direct: direct.contains (&package.name)
      local: not package.sourced)
  found

unquoted : &str -> String
unquoted line =
  value = (line.split_once '=').map_or "" (pair -> pair.1)
  (value.trim!.trim_matches '"').to_string!
```

`direct_dependencies` names the crates a source may reach by name, the direct
dependencies in the `Cargo.lock` above it and the workspace's own packages (a binary reaches
its library by name), spelled as Rust spells them (`-` read as `_`).
[`dotted`](dotted.vlt.md) reads them as modules at the head of a dotted path; only the
name is needed, never the dependency's signatures.

A workspace that has never been built has no `Cargo.lock`, and a 4.0 file in it could not
name a sibling crate or a dependency at all, so the manifests are read as well
(`manifest_dependencies`): every `Cargo.toml` from the source up to the first that declares
a `[workspace]`, each giving its dependency tables' keys, and the workspace its members'
package names.

`NamedCrates` adds crates the caller names, for as long as it is held, ambient and
thread-local for the reason `StdHidden` below is. `voltaic migrate --crates` holds it: a
test crate's manifest is stored as `crate.toml` and its lock as `app.lock` so cargo does
not see a nested package, and the harness copies them into place, so the respelled paths of
a fixture name crates no manifest beside it declares (#799).

```voltaic
@derive Debug
pub data NamedCrates
  previous (Vec String)

  Drop
    drop : &mut Self -> ()
    drop = NAMED_CRATES.set $ std.mem.take $ &mut it.previous

pub NamedCrates.enter : Vec String -> Self
NamedCrates.enter names = NamedCrates
  previous: NAMED_CRATES.replace names

rust """
  thread_local! {{
      /// The crates `voltaic migrate --crates` names, read as direct dependencies.
      static NAMED_CRATES: std::cell::RefCell<Vec<String>> = const {{ std::cell::RefCell::new(Vec::new()) }};
  }}
"""
```

```voltaic
pub direct_dependencies : &Path -> Vec String
direct_dependencies from =
  found = manifest_dependencies from
  found.extend (NAMED_CRATES.with_borrow (names -> names.clone!))
  | lock_root from is Some root =
    | (std.fs.read_to_string $ root.join "Cargo.lock") is Ok text =
      locked = locked_packages $ &text
      found.extend ((locked.iter!.filter (l -> l.direct or l.local)).map (l -> l.name.replace "-" "_"))
      found
    | _                                                           = found
  | _                           = found
```

`manifest_dependencies` climbs as `lock_root` does. `manifest_names` reads one manifest: a
key under a dependency table (`[dependencies]`, `[dev-dependencies]`,
`[build-dependencies]`, `[workspace.dependencies]` or a target's), a `[dependencies.name]`
table, and a workspace's `members`, a trailing `/*` read as every directory beneath.
`member_name` is a member's `[package]` name, or its directory's when it has no manifest.

```voltaic
pub manifest_dependencies : &Path -> Vec String
manifest_dependencies from =
  found : Vec String = Vec.new!
  | from.as_os_str!.is_empty! = found
  | _                         =
    here    = from.canonicalize!.unwrap_or_else (_ -> from.to_path_buf!)
    climbed = 0
    loop
      | not (climbed < 16) =
        break
      manifest = here.join "Cargo.toml"
      | manifest.is_file! and std.fs.read_to_string (&manifest) is Ok text =
        found.extend (manifest_names (&here) $ &text)
        | text.lines!.any (line -> line.trim! == "[workspace]") =
          break
      Some parent = here.parent! else break
      here = parent.to_path_buf!
      climbed += 1
    found

manifest_names : &Path -> &str -> Vec String
manifest_names dir text =
  found : Vec String = Vec.new!
  section            = String.new!
  listing            = false
  it = text.lines!
  loop
    Some raw = it.next! else break
    line = raw.trim!
    | listing                                                                                  =
      found.extend (members_in dir line)
      | line.contains ']' =
        listing = false
    | line.starts_with '['                                                                     =
      section = (line.trim_matches (c -> c == '[' or c == ']')).trim!.to_string!
      | dependency_table section.as_str! is Some named = found.push (named.replace "-" "_")
    | section == "workspace" and line.starts_with "members"                                    =
      after = (line.split_once '=').map_or "" (pair -> pair.1)
      found.extend (members_in dir after)
      listing = not after.contains ']'
    | is_dependency_section section.as_str! and line.contains '=' and not line.starts_with '#' =
      key   = (line.split_once '=').map_or "" (pair -> pair.0)
      named = key.trim!.trim_matches '"'
      | not named.is_empty! and not named.contains '.' = found.push (named.replace "-" "_")
    | _                                                                                        = ()
  found

is_dependency_section : &str -> bool
is_dependency_section section = section == "dependencies" or section == "dev-dependencies" or section == "build-dependencies" or section == "workspace.dependencies" or section.starts_with "target." and (section.ends_with ".dependencies" or section.ends_with "-dependencies")

dependency_table : &str -> Option String
dependency_table section = 'done
  heads = ["dependencies.", "dev-dependencies.", "build-dependencies.", "workspace.dependencies."]
  it = heads.iter!
  loop
    Some head = it.next! else break
    | section.strip_prefix (*head) is Some named and not named.contains '.' =
      break 'done Some (named.trim_matches '"').to_string!
  None

members_in : &Path -> &str -> Vec String
members_in dir line =
  found : Vec String = Vec.new!
  mut it = line.split '"'
  _ = it.next!
  loop
    Some member = it.next! else break
    _ = it.next!
    | member.ends_with "/*" and std.fs.read_dir (dir.join (member.trim_end_matches "/*")) is Ok entries =
      it1 = entries.flatten!
      loop
        Some entry = it1.next! else break
        | entry.path!.is_dir! = found.push (member_name $ &entry.path!)
    | not member.is_empty! and not member.ends_with "/*"                                                = found.push (member_name $ &dir.join member)
    | _                                                                                                 = ()
  found

member_name : &Path -> String
member_name dir = 'done
  folder = (dir.file_name!.map (n -> n.to_string_lossy!.to_string!)).unwrap_or_default!
  | (std.fs.read_to_string $ dir.join "Cargo.toml") is Ok text =
    section = String.new!
    it = text.lines!
    loop
      Some raw = it.next! else break
      line = raw.trim!
      | line.starts_with '['                               =
        section = line.to_string!
      | section == "[package]" and line.starts_with "name" =
        value = (line.split_once '=').map_or "" (pair -> pair.1)
        break 'done (value.trim!.trim_matches '"').replace "-" "_"
      | _                                                  = ()
    folder.replace "-" "_"
  | _                                                          = folder.replace "-" "_"
```

`dependency_signatures` builds the declarations for one program. For each crate the
program imports from that matches exactly one locked package, it reads that sidecar and
absorbs it. The standard library's sidecar is large, so only the entries whose names
appear in the program's text are taken from it.

```voltaic
pub dependency_signatures : &Program -> &Path -> Declarations
dependency_signatures program from =
  mut known = Declarations.empty!
  | lock_root from is Some root =
    | (std.fs.read_to_string $ root.join "Cargo.lock") is Ok lock =
      packages           = locked_packages $ &lock
      imports            = imported_paths program
      heads : Vec String = Vec.new!
      it = imports.iter!
      loop
        Some pair = it.next! else break
        head = (pair.0.split "::").next!.unwrap_or ""
        | not head.is_empty! and not crate.resolve.FOREIGN.contains (&head) and not heads.contains (&head.to_string!) = heads.push head.to_string!
      dir = sigs_dir $ &root
      it = heads.iter!
      loop
        Some head = it.next! else break
        matching : Vec (&Locked) = (packages.iter!.filter (p -> p.name.replace "-" "_" == *head)).collect!
        | matching.len! != 1                                                                                  = ()
        | (std.fs.read_to_string $ dir.join (sig_file (&matching[0].name) $ &matching[0].version)) is Ok text =
          absorb known head (&voltaic_lattice.read_sidecar (&text)) $ imports.as_slice!
          known.conversions.extend (conversions_of (&text) head $ imports.as_slice!)
          listed = implements_of (&text) head
          known.implements.extend (localised listed.as_slice! $ imports.as_slice!)
          known.dependencies.push head.clone!
      standard = std_sig_files $ dir
      | not STD_HIDDEN.get! and standard.len! == 1 and std.fs.read_to_string (&standard[0]) is Ok text =
        whole = std_sidecar (&standard[0]) $ &text
        words = words_of $ &format "{program | ?}"
        absorb known "" (&relevant (&whole.0) words) $ imports.as_slice!
        named : Vec (String, String) = (whole.1.iter!.filter (row -> words.contains (crate.implemented.last_of $ &row.1))).cloned!.collect!
        known.implements.extend (localised named.as_slice! $ imports.as_slice!)
      known
    | _                                                           = known
  | _                           = known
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

  Drop
    drop : &mut Self -> ()
    drop = STD_HIDDEN.set it.previous

pub StdHidden.enter : Self
StdHidden.enter = StdHidden
  previous: STD_HIDDEN.replace true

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
  found = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.trim!.split_once " implements " is Some halves =
      | halves.0.contains ' ' or halves.0.starts_with '#' = ()
      | _                                                 = found.push (qualified head halves.0, halves.1.trim!.to_string!)
  found

localised : &[(String, String)] -> &[(String, String)] -> Vec (String, String)
localised rows imports = (rows.iter!.map (row -> (local_text (&row.0) imports, row.1.clone!))).collect!
```

`relevant` and `wanted` filter a sidecar down to the words a program uses.

```voltaic
relevant : &voltaic_lattice.Sidecar -> &std.collections.BTreeSet String -> voltaic_lattice.Sidecar
relevant whole words =
  kept = voltaic_lattice.Sidecar.new!
  kept.published = (whole.published.iter!.filter (row -> wanted (&row.name) words)).cloned!.collect!
  kept.members = (whole.members.iter!.filter (m -> words.contains (&m.name))).cloned!.collect!
  kept

wanted : &str -> &std.collections.BTreeSet String -> bool
wanted name words =
  | name.split_once '.' is Some field = words.contains field.1
  | _                                 =
    mut parts = name.rsplit "::"
    last      = parts.next!.unwrap_or name
    | not words.contains last = false
    | _                       = parts.next!.is_none_or (before -> words.contains before)

words_of : &str -> std.collections.BTreeSet String
words_of text = (((text.split (c -> not is_word_char c)).filter (w -> not w.is_empty!)).map String.from).collect!

is_word_char : char -> bool
is_word_char c = c.is_alphanumeric! or c == '_'
```

`std_sidecar` reads the standard library's sidecar once and holds it, keyed by the
file's path, size and modification time.

```voltaic
pub std_sig_files : &Path -> Vec PathBuf
std_sig_files dir =
  | std.fs.read_dir dir is Ok entries =
    suffix = format "-{RUSTDOC_FORMAT}.vlt.sig"
    found : Vec PathBuf = (((entries.filter_map Result.ok).map (e -> e.path!)).filter (p -> is_std_sig p $ suffix)).collect!
    found.sort!
    found
  | _                                 = Vec.new!

is_std_sig : &Path -> &str -> bool
is_std_sig path suffix = (path.file_name!.and_then (n -> n.to_str!)).is_some_and (n -> n.starts_with "std-" and n.ends_with suffix)

std_sidecar : &Path -> &str -> (voltaic_lattice.Sidecar, Vec (String, String))
std_sidecar path text =
  stamp    = (std.fs.metadata path).ok!.and_then (m -> m.modified!.ok!)
  key      = (path.to_path_buf!, text.len!, stamp)
  mut held = STD_SIDECAR.lock!.unwrap_or_else std.sync.PoisonError.into_inner
  | &*held is Some cached and cached.0 == key = cached.1.clone!
  | _                                         =
    read = (voltaic_lattice.read_sidecar text, implements_of text "")
    *held = Some (key, read.clone!)
    read

type StdHeld = Option ((PathBuf, usize, Option std::time::SystemTime), (voltaic_lattice::Sidecar, Vec (String, String)))

rust """
  static STD_SIDECAR: std::sync::Mutex<StdHeld> = std::sync::Mutex::new(None);
"""

qualified : &str -> &str -> String
qualified head name =
  | head.is_empty! = name.to_string!
  | _              = format "{head}::{name}"

pub conversions_of : &str -> &str -> &[(String, String)] -> Vec (String, String)
conversions_of text head imports =
  found = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.trim!.split_once " from " is Some halves =
      | halves.0.contains ' ' or halves.0.contains '.' or halves.0.starts_with '#' = ()
      | _                                                                          =
        target = local_text (&format "{head}::{halves.0}") imports
        source =
          | halves.1.trim! == "*" = "*".to_string!
          | _                     = local_text halves.1.trim! imports
        found.push (target, source)
  found
```

`absorb` adds a sidecar's entries to the declarations under the names the program
imported them as.

```voltaic
absorb : &mut Declarations -> &str -> &voltaic_lattice.Sidecar -> &[(String, String)] -> ()
absorb known head sidecar imports =
  it = sidecar.published.iter!
  loop
    Some row = it.next! else break
    judged    = voltaic_lattice.Judgement.read $ &row.judgement
    typed     = local_text (&judged.ty) imports
    variables = type_variables_of $ &typed
    ty        = voltaic_lattice.from_text $ &typed
    | row.name.split_once '.' is Some field =
      kind =
        | sidecar.member field.0 field.1 is Some listed and not listed.is_field = voltaic_lattice.MemberKind.Method
        | _                                                                     = voltaic_lattice.MemberKind.Field
      held = voltaic_lattice.Member
        owner: local_text (&qualified head field.0) imports
        name: field.1.to_string!
        ty: ty
        kind: kind
      | kind == voltaic_lattice.MemberKind.Method = known.foreign.push held
      | _                                         = known.members.push held
      ()
    | _                                     =
      full  = qualified head $ &row.name
      shape = crate.unpublished.written_shape $ (typed.rsplit " -> ").next!.unwrap_or ""
      known.external.push (full.clone!, ty.clone!, variables.clone!)
      | not head.is_empty! and shape != 0 = known.fallible.push (called $ &full, shape)
      it1 = imports.iter!
      loop
        Some pair = it1.next! else break
        | full == pair.0                                        =
          known.external.push (pair.1.clone!, ty.clone!, variables.clone!)
          | not head.is_empty! and shape != 0 = known.fallible.push (called $ &pair.1, shape)
        | full.strip_prefix (&format "{pair.0}::") is Some rest =
          known.external.push (format "{pair.1}::{rest}", ty.clone!, variables.clone!)
          | not head.is_empty! and shape != 0 = known.fallible.push (called $ &format "{pair.1}::{rest}", shape)

called : &str -> String
called name =
  | name.contains "::" = format "@{name}"
  | _                  = name.to_string!
```

`imported_paths` lists each imported name with its full path. `local_text` rewrites a
type's text from full paths to the local names, and `type_variables_of` lists the type
variables in a signature.

```voltaic
pub imported_paths : &Program -> Vec (String, String)
imported_paths program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl =
      path = decl.path.as_str!
      | path.find '{' is Some open =
        prefix = path[0..open].trim_end_matches "::"
        inner  = path[open + 1..path.len!].trim_end_matches '}'
        it1 = inner.split ','
        loop
          Some piece = it1.next! else break
          found.extend (one_import (&format "{prefix}::{(piece.trim!)}") None)
        ()
      | _                          = found.extend (one_import path $ decl.alias.as_ref!.map (a -> a.text.as_str!))
  found

one_import : &str -> Option (&str) -> Option (String, String)
one_import written alias =
  pair  = (written.split_once " as ").unwrap_or (written, "")
  named = pair.0.trim!
  | named.ends_with "::" or named.ends_with '*' = None
  | _                                           =
    last = (named.rsplit "::").next!.unwrap_or named
    local =
      | alias is Some spelled      = spelled.to_string!
      | not pair.1.trim!.is_empty! = pair.1.trim!.to_string!
      | _                          = last.to_string!
    Some (named.to_string!, local)

pub local_text : &str -> &[(String, String)] -> String
local_text text imports =
  out      = String.new!
  mut word = String.new!
  it = text.chars!
  loop
    Some c = it.next! else break
    | path_char c =
      word.push c
      ()
    | _           =
      out.push_str (&local_name (&word) imports)
      word.clear!
      out.push c
  out.push_str (&local_name (&word) imports)
  out

local_name : &str -> &[(String, String)] -> String
local_name word imports =
  | not word.contains "::" = word.to_string!
  | _                      =
    | imports.iter!.find (pair -> pair.0 == word) is Some pair = pair.1.clone!
    | _                                                        =
      last = (word.rsplit "::").next!.unwrap_or word
      head = (word.split "::").next!.unwrap_or word
      | imports.iter!.find (pair -> pair.1 == last and pair.0.starts_with (&format "{head}::")) is Some pair = pair.1.clone!
      | _                                                                                                    = word.to_string!

path_char : char -> bool
path_char c = c.is_alphanumeric! or c == '_' or c == ':'

pub type_variables_of : &str -> Vec String
type_variables_of text =
  found : Vec String = Vec.new!
  it = text.split (c -> not path_char c)
  loop
    Some word = it.next! else break
    | is_variable word and not found.contains (&word.to_string!) = found.push word.to_string!
  found

is_variable : &str -> bool
is_variable word = word.len! == 1 and word.chars!.all (c -> c.is_ascii_lowercase!)

test "a lock file's direct dependencies are the ones a local package names"
  text  = "version = 4\n\n[[package]]\nname = \"app\"\nversion = \"0.1.0\"\ndependencies = [\n \"probe\",\n]\n\n[[package]]\nname = \"probe\"\nversion = \"0.2.0\"\nsource = \"registry+https://github.com/rust-lang/crates.io-index\"\ndependencies = [\n \"deep 1.0.0\",\n]\n\n[[package]]\nname = \"deep\"\nversion = \"1.0.0\"\nsource = \"registry+https://github.com/rust-lang/crates.io-index\"\n"
  found = locked_packages text
  assert_eq found.len! 3
  assert_eq found[1].name "probe"
  assert_eq found[1].version "0.2.0"
  assert found[1].direct
  assert (not found[2].direct) "a dependency of a dependency is not imported"
  assert (not found[0].direct) "a local package nothing depends on is not a dependency"
  assert $ found[0].local and not found[1].local

test "a path dependency is a local package another local package names"
  text  = "version = 4\n\n[[package]]\nname = \"app\"\nversion = \"0.1.0\"\ndependencies = [\n \"kin\",\n]\n\n[[package]]\nname = \"kin\"\nversion = \"0.3.0\"\n"
  found = locked_packages text
  assert_eq found.len! 2
  assert (found[1].direct and found[1].local) "it has no source, and it is imported all the same"
  assert $ not found[0].direct

test "the cache file names the crate, its version and the format"
  assert_eq (sig_file "probe" "0.2.0") "probe-0.2.0-61.vlt.sig"
  assert_eq (sig_file "lsp-server" "0.10.0") "lsp_server-0.10.0-61.vlt.sig" "the crate's name as rustdoc and an import spell it"

test "a qualified type is spelled the way the program imported it"
  imports = vec ("probe::Point".to_string!, "Point".to_string!)
  assert_eq (local_text "f64 -> f64 -> probe::Point" $ imports.as_slice!) "f64 -> f64 -> Point"
  assert_eq (local_text "Option<probe::Line>" $ imports.as_slice!) "Option<probe::Line>" "a type the program did not import keeps its path"

test "type variables are single lowercase letters, and primitives are not"
  assert_eq (type_variables_of "a -> Vec<(a, b)> -> &mut u8") (vec "a".to_string! "b".to_string!)

test "a grouped import names each member under its own name or alias"
  program = (voltaic_parser.parse_source "import probe::{{Point, parse as read}}\n\nf : u8\nf = 1\n").expect "should parse"
  found   = imported_paths $ &program
  assert_eq found (vec ("probe::Point".to_string!, "Point".to_string!) ("probe::parse".to_string!, "read".to_string!))
```
