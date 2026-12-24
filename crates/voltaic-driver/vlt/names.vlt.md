# Names used without an import

A name that is not declared or imported in a file may still have one meaning in the
crate or its dependencies. `resolve_names` finds each such name and adds the import,
so the rest of the pipeline sees a program that imports everything it uses. A name
with more than one candidate is refused with the candidates listed. [doc 112, Content Hashes](<../../../docs/112 - 114 - Content Hashes.md>)
relies on this to spell every reference by its path.

`resolve_names` first refuses a binder in a member that reuses a field's name, which is
[`scope`](scope.vlt.md)'s `field_shadows`, then reads the file's text; `resolve_names_in`
does the work on text already in hand. It lexes the source, takes every bare use of a
capitalised name that the file does not already bind, and looks it up among the crate's
own declarations and those of its dependencies. The new imports are placed after the
file's last import.

```voltaic
import voltaic_diag::Span
import voltaic_lexer::{Trivia, TriviaKind}

const DECLARERS : &[&str] = &["data", "class", "type", "errors", "newtype", "union", "const", "static", "enum", "struct", "trait"]
const STD_NAMES : &[(&str, &str)] = &[("HashMap", "std::collections::HashMap"), ("HashSet", "std::collections::HashSet"), ("BTreeMap", "std::collections::BTreeMap"), ("BTreeSet", "std::collections::BTreeSet"), ("VecDeque", "std::collections::VecDeque"), ("BinaryHeap", "std::collections::BinaryHeap"), ("Path", "std::path::Path"), ("PathBuf", "std::path::PathBuf"), ("Rc", "std::rc::Rc"), ("Arc", "std::sync::Arc"), ("Mutex", "std::sync::Mutex"), ("RwLock", "std::sync::RwLock"), ("Cell", "std::cell::Cell"), ("RefCell", "std::cell::RefCell"), ("Duration", "std::time::Duration"), ("Instant", "std::time::Instant"), ("SystemTime", "std::time::SystemTime"), ("Cow", "std::borrow::Cow"), ("PhantomData", "std::marker::PhantomData"), ("OsString", "std::ffi::OsString")]

pub resolve_names : &mut Program -> &Path -> Vec Unresolved
resolve_names program from =
  mut open = crate::scope::field_shadows program
  | from.as_os_str ().is_empty () =
    return open
  Ok raw = std::fs::read_to_string from else return open
  source = crate::literate::voltaic_text from raw
  open.extend (resolve_names_in program from $ source.as_str ())
  open

pub(crate) resolve_names_in : &mut Program -> &Path -> &str -> Vec Unresolved
resolve_names_in program from source =
  mut open = Vec::new ()
  Ok tokens = voltaic_lexer::lex source else return open
  Some root = crate::resolve::workspace_above from else return open
  taken = taken_names program source
  mut inside : Vec (String, String, String) = Vec::new ()
  mut outside : Vec (String, String, String) = Vec::new ()
  mut loaded = false
  mut seen : Vec String = Vec::new ()
  mut fresh : Vec Item = Vec::new ()
  mut it = tokens.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    Some name = bare_use (tokens.as_slice ()) pair.0 else continue
    | taken.contains (&name) || seen.contains (&name) =
      continue
    seen.push (name.clone ())
    | !loaded =
      inside := crate_names from
      outside := dependency_names from $ &root
      loaded := true
    asked = name.clone ()
    hits  = hits_for asked (inside.as_slice ()) $ outside.as_slice ()
    | hits.len () > 1                                                  =
      open.push (ambiguity name pair.1.span hits)
      continue
    | hits.len () == 1 && import_of (hits[0].0.as_str ()) is Some item = fresh.push item
  mut at = 0
  mut it = program.items.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | pair.1 is Item::Import _ =
      at := pair.0 + 1
  | at == 0 && !fresh.is_empty () && !program.items.is_empty () =
    carried = inner_trivia $ crate::lowering::leading_mut $ &mut program.items[0]
    crate::lowering::prepend (&mut fresh[0]) carried
  tail = program.items.split_off at
  program.items.extend fresh
  program.items.extend tail
  open
```

`inner_trivia` takes the module-level doc comments and attributes off a leading list. They
belong above every item, so when the new imports land before the file's first item they
carry them, and the generated Rust does not put a `use` above the `//!` (E0753).

```voltaic
inner_trivia : &mut Vec Trivia -> Vec Trivia
inner_trivia leading =
  mut taken = Vec::new ()
  mut kept  = Vec::new ()
  old       = std::mem::take leading
  mut it = old.into_iter ()
  loop
    Some t = it.next () else break
    | t.kind is TriviaKind::InnerDocComment or TriviaKind::InnerAttribute = taken.push t
    | _                                                                   = kept.push t
  leading.extend kept
  taken
```

`ambiguity` words the refusal, and `import_of` builds an import item from a path.

```voltaic
ambiguity : String -> Span -> Vec (String, String) -> Unresolved
ambiguity name span hits =
  listed = (hits.iter ().map (\h -> format! \-> "`{h.0}` from {h.1}")).collect () : Vec String
  joined = listed.join " and "
  Unresolved {
    name = name.clone (),
    shown = format! \-> "`{name}` is ambiguous: {joined}",
    span,
    code = Code::AmbiguousName,
    related = Vec::new (),
  }

import_of : &str -> Option Item
import_of path =
  source = format! \-> "import {path}\n"
  Ok parsed = voltaic_parser::parse_source $ &source else return None
  ~parsed.items.into_iter ().next ()
```

`bare_use` decides whether the token at a position is a use of a bare name: an
identifier of three characters or more that starts with a capital and has a lowercase
letter, is not a later segment of a path and is not being bound.

```voltaic
bare_use : &[Token] -> usize -> Option String
bare_use tokens at =
  TokenKind::Ident name = &tokens[at].kind else return None
  starts_upper = name.chars ().next ().is_some_and (\c -> c.is_ascii_uppercase ())
  followed     = at > 0 && after_step (&tokens[at - 1].kind)
  bound        = at + 1 < tokens.len () && is_equals (&tokens[at + 1].kind)
  | name.len () < 3 || !starts_upper || !name.chars ().any (\c -> c.is_ascii_lowercase ()) || followed || bound =
    return None
  Some $ name.clone ()

is_equals : &TokenKind -> bool
is_equals (TokenKind::Eq) = true
is_equals _ = false

after_step : &TokenKind -> bool
after_step (TokenKind::ColonColon or TokenKind::Dot) = true
after_step _ = false
```

`hits_for` picks the candidates for a name. Declarations in the same crate win over
those of a dependency, and those over a short table of standard library names.

```voltaic
hits_for : String -> &[(String, String, String)] -> &[(String, String, String)] -> Vec (String, String)
hits_for name inside outside =
  near = ((inside.iter ().filter (\c -> c.0 == name)).map (\c -> (c.1.clone (), c.2.clone ()))).collect () : Vec (String, String)
  | !near.is_empty () =
    return near
  mut far : Vec (String, String) = Vec::new ()
  mut it = outside.iter ()
  loop
    Some c = it.next () else break
    | c.0 == name && !far.iter ().any (\f -> f.0 == c.1) = far.push (c.1.clone (), c.2.clone ())
  | !far.is_empty () =
    return far
  mut std = Vec::new ()
  mut it = STD_NAMES.iter ()
  loop
    Some row = it.next () else break
    | row.0 == name = std.push (row.1.to_string (), "the standard library".to_string ())
  std
```

`std_path` is the standard table's path for a bare type name, which
[`dotted`](dotted.vlt.md) reads as a type at the head of a dotted path.

```voltaic
pub(crate) std_path : &str -> Option (&'static str)
std_path name = (STD_NAMES.iter ().find (\row -> row.0 == name)).map (\row -> row.1)
```

`taken_names` lists the names the file already has: imported, declared, or exported by
a module it globs.

```voltaic
taken_names : &Program -> &str -> Vec String
taken_names program source =
  mut taken = declared_in source
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Import decl = item else continue
    taken.extend (imported_names $ decl.path.as_str ())
    | &decl.alias is Some a = taken.push (a.text.clone ())
  taken

imported_names : &str -> Vec String
imported_names path =
  inner =
    | path.find '{' is Some open = (path.split_at (open + 1)).1.trim_end_matches '}'
    | _                          = path
  mut names = Vec::new ()
  mut it = inner.split ','
  loop
    Some piece = it.next () else break
    named = (piece.rsplit " as ").next ().unwrap_or ""
    word  = ((named.rsplit "::").next ().unwrap_or "").trim ()
    | !word.is_empty () = names.push (word.to_string ())
  names

declared_in : &str -> Vec String
declared_in source =
  mut found = Vec::new ()
  mut it = source.lines ()
  loop
    Some line = it.next () else break
    found.extend (declared_head $ after_visibility line)
  found

exported_by : &str -> bool -> Vec String
exported_by text reexports =
  mut found = Vec::new ()
  mut it = text.lines ()
  loop
    Some line = it.next () else break
    | !line.starts_with "pub" =
      continue
    after = after_visibility line
    | after.starts_with "import " =
      | reexports = found.extend (imported_names $ (after.trim_start_matches "import ").trim ())
      continue
    found.extend (declared_head after)
  found

after_visibility : &str -> &str
after_visibility line =
  trimmed = line.trim_start ()
  | trimmed.starts_with "pub" = (trimmed.split_once ' ').map_or "" (\pair -> pair.1.trim_start ())
  | _                         = trimmed

declared_head : &str -> Vec String
declared_head rest =
  mut words = rest.split_whitespace ()
  Some first = words.next () else return Vec::new ()
  Some second = words.next () else return Vec::new ()
  name = ident_prefix second
  | !name.chars ().next ().is_some_and (\c -> c.is_ascii_uppercase ())            =
    return Vec::new ()
  | first == "=" || first == "|" && name == second || DECLARERS.contains (&first) =
    return vec! \-> name
  Vec::new ()

ident_prefix : &str -> String
ident_prefix word =
  prefix = (word.chars ().take_while (\c -> c.is_alphanumeric () || *c == '_')).collect () : String
  prefix
```

`crate_names` lists the public declarations of the crate's other files, and
`dependency_names` those of the workspace crates the manifest depends on.

```voltaic
crate_names : &Path -> Vec (String, String, String)
crate_names from =
  mut found = Vec::new ()
  Some dir = crate::resolve::vlt_above from else return found
  own = from.canonicalize ().unwrap_or_else (\_ -> from.to_path_buf ())
  Ok entries = std::fs::read_dir $ &dir else return found
  mut it = entries.flatten ()
  loop
    Some entry = it.next () else break
    path = entry.path ()
    | !crate::literate::is_voltaic (&path) || path.canonicalize ().is_ok_and (\c -> c == own) =
      continue
    Ok raw = std::fs::read_to_string $ &path else continue
    text = crate::literate::voltaic_text (&path) raw
    stem = (crate::literate::source_stem $ &path).unwrap_or_default ()
    mut it1 = (exported_by (text.as_str ()) false).into_iter ()
    loop
      Some name = it1.next () else break
      home =
        | stem == "lib" = format! \-> "crate::{name}"
        | _             = format! \-> "crate::{stem}::{name}"
      found.push (name, home, "this crate".to_string ())
  found

dependency_names : &Path -> &Path -> Vec (String, String, String)
dependency_names from root =
  mut found = Vec::new ()
  mut it = (declared_dependencies from).into_iter ()
  loop
    Some dep = it.next () else break
    named = dep.as_str ()
    plain = (((root.join "crates").join named).join "vlt").join "lib.vlt"
    lib =
      | plain.is_file () = plain
      | _                = plain.with_extension "vlt.md"
    Ok raw = std::fs::read_to_string $ &lib else continue
    text   = crate::literate::voltaic_text (&lib) raw
    head   = named.replace "-" "_"
    origin = format! \-> "dependency `{named}`"
    mut it1 = (exported_by (text.as_str ()) true).into_iter ()
    loop
      Some name = it1.next () else break
      found.push (name.clone (), format! \-> "{head}::{name}", origin.clone ())
  found

declared_dependencies : &Path -> Vec String
declared_dependencies from =
  mut names = Vec::new ()
  Some manifest = manifest_above from else return names
  Ok text = std::fs::read_to_string $ &manifest else return names
  mut listed = false
  mut it = text.lines ()
  loop
    Some raw = it.next () else break
    line = raw.trim ()
    | line.starts_with "[dependencies."                            =
      tail = line.trim_start_matches "[dependencies."
      names.push $ (tail.trim_end_matches ']').to_string ()
      listed := false
      continue
    | line.starts_with "["                                         =
      listed := line == "[dependencies]" || line == "[dev-dependencies]"
      continue
    | listed && !line.starts_with "#" && line.find '=' is Some cut =
      key  = line[0..cut].trim ()
      bare = (key.split '.').next ().unwrap_or key
      | !bare.is_empty () = names.push (bare.to_string ())
  names

manifest_above : &Path -> Option PathBuf
manifest_above from =
  mut here    = from.canonicalize ().unwrap_or_else (\_ -> from.to_path_buf ())
  mut climbed = 0
  loop
    | !(climbed < 8) =
      break
    here := here.parent ()? .to_path_buf ()
    manifest = here.join "Cargo.toml"
    | manifest.is_file () && (std::fs::read_to_string $ &manifest).is_ok_and (\t -> t.contains "[package]") =
      return Some manifest
    climbed += 1
  None
```
