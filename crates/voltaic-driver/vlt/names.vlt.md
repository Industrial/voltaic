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

When the text being compiled is not the file on disk, as when the migrator gates a
rewrite it has not written yet, the caller enters `SourceInHand` with that text and
`resolve_names` reads it instead of the file. Reading the file there resolved the migrated
text's names against the original's, so a name only the original used bare still got its
import, the gate saw the same Rust on both sides, and the written file lost the `use`
(#708).

```voltaic
import voltaic_diag.Span
import voltaic_lexer.{Trivia, TriviaKind}

DECLARERS : &[&str] = &["data", "class", "type", "errors", "newtype", "union", "const", "static", "enum", "struct", "trait"]
STD_NAMES : &[(&str, &str)] = &[("HashMap", "std::collections::HashMap"), ("HashSet", "std::collections::HashSet"), ("BTreeMap", "std::collections::BTreeMap"), ("BTreeSet", "std::collections::BTreeSet"), ("VecDeque", "std::collections::VecDeque"), ("BinaryHeap", "std::collections::BinaryHeap"), ("Path", "std::path::Path"), ("PathBuf", "std::path::PathBuf"), ("Rc", "std::rc::Rc"), ("Arc", "std::sync::Arc"), ("Mutex", "std::sync::Mutex"), ("RwLock", "std::sync::RwLock"), ("Cell", "std::cell::Cell"), ("RefCell", "std::cell::RefCell"), ("Duration", "std::time::Duration"), ("Instant", "std::time::Instant"), ("SystemTime", "std::time::SystemTime"), ("Cow", "std::borrow::Cow"), ("PhantomData", "std::marker::PhantomData"), ("OsString", "std::ffi::OsString")]

pub resolve_names : &mut Program -> &Path -> Vec Unresolved
resolve_names program from =
  open = crate.scope.field_shadows program
  | from.as_os_str!.is_empty! = open
  | _                         =
    held : Option String = IN_HAND.with_borrow (text -> text.clone!)
    | held is Some text =
      open.extend (resolve_names_in program from $ text.as_str!)
      open
    | _                 =
      | std.fs.read_to_string from is Ok raw =
        source = crate.literate.voltaic_text from raw
        open.extend (resolve_names_in program from $ source.as_str!)
        open
      | _                                    = open

pub data SourceInHand
  previous (Option String)

  Drop
    drop : &mut Self -> ()
    drop = IN_HAND.set it.previous.take!

pub SourceInHand.enter : String -> Self
SourceInHand.enter text = SourceInHand
  previous: IN_HAND.replace (Some text)

rust """
  thread_local! {{
      /// The text `resolve_names` reads instead of the file, while a `SourceInHand` is held.
      static IN_HAND: std::cell::RefCell<Option<String>> = const {{ std::cell::RefCell::new(None) }};
  }}
"""

pub(crate) resolve_names_in : &mut Program -> &Path -> &str -> Vec Unresolved
resolve_names_in program from source =
  open = Vec.new!
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    | crate.resolve.workspace_above from is Some root =
      taken = taken_names program source
      inside : Vec (String, String, String) = Vec.new!
      outside : Vec (String, String, String) = Vec.new!
      loaded = false
      seen : Vec String = Vec.new!
      fresh : Vec Item = Vec.new!
      it = tokens.iter!.enumerate!
      loop
        Some pair = it.next! else break
        | bare_use tokens.as_slice! pair.0 is Some name =
          | taken.contains (&name) or seen.contains (&name) = ()
          | _                                               =
            seen.push name.clone!
            | not loaded =
              inside  = crate_names from
              outside = dependency_names from $ &root
              loaded  = true
            asked = name.clone!
            hits  = hits_for asked inside.as_slice! $ outside.as_slice!
            | hits.len! > 1                                               = open.push (ambiguity name pair.1.span hits)
            | hits.len! == 1 and import_of hits[0].0.as_str! is Some item = fresh.push item
      at = 0
      it = program.items.iter!.enumerate!
      loop
        Some pair = it.next! else break
        | pair.1 is Item.Import _ =
          at = pair.0 + 1
      | at == 0 and not fresh.is_empty! and not program.items.is_empty! =
        carried = inner_trivia $ crate.lowering.leading_mut $ &mut program.items[0]
        crate.lowering.prepend (&mut fresh[0]) carried
      tail = program.items.split_off at
      program.items.extend fresh
      program.items.extend tail
      open
    | _                                               = open
  | _                                                                                                  = open
```

`inner_trivia` takes the module-level doc comments and attributes off a leading list. They
belong above every item, so when the new imports land before the file's first item they
carry them, and the generated Rust does not put a `use` above the `//!` (E0753).

```voltaic
inner_trivia : &mut Vec Trivia -> Vec Trivia
inner_trivia leading =
  taken    = Vec.new!
  mut kept = Vec.new!
  old      = std.mem.take leading
  it = old.into_iter!
  loop
    Some t = it.next! else break
    | t.kind is TriviaKind.InnerDocComment or TriviaKind.InnerAttribute = taken.push t
    | _                                                                 = kept.push t
  leading.extend kept
  taken
```

`ambiguity` words the refusal, and `import_of` builds an import item from a path.

```voltaic
ambiguity : String -> Span -> Vec (String, String) -> Unresolved
ambiguity name span hits =
  listed = (hits.iter!.map (h -> format "`{h.0}` from {h.1}")).collect! : Vec String
  joined = listed.join " and "
  Unresolved
    name: name.clone!
    shown: format "`{name}` is ambiguous: {joined}"
    span: span
    code: Code.AmbiguousName
    related: Vec.new!

import_of : &str -> Option Item
import_of path =
  source = format "import {path}\n"
  | (voltaic_parser.parse_source $ &source) is Ok parsed = ~parsed.items.into_iter!.next!
  | _                                                    = None
```

`bare_use` decides whether the token at a position is a use of a bare name: an
identifier of three characters or more that starts with a capital and has a lowercase
letter, is not a later segment of a path and is not being bound.

```voltaic
bare_use : &[Token] -> usize -> Option String
bare_use tokens at =
  | &tokens[at].kind is TokenKind.Ident name =
    starts_upper = name.chars!.next!.is_some_and (c -> c.is_ascii_uppercase!)
    followed     = at > 0 and after_step (&tokens[at - 1].kind)
    bound        = at + 1 < tokens.len! and is_equals (&tokens[at + 1].kind)
    | name.len! < 3 or not starts_upper or not name.chars!.any (c -> c.is_ascii_lowercase!) or followed or bound = None
    | _                                                                                                          = Some $ name.clone!
  | _                                        = None

is_equals : &TokenKind -> bool
is_equals (TokenKind.Eq) = true
is_equals _ = false

after_step : &TokenKind -> bool
after_step (TokenKind.ColonColon or TokenKind.Dot) = true
after_step _ = false
```

`hits_for` picks the candidates for a name. Declarations in the same crate win over
those of a dependency, and those over a short table of standard library names.

```voltaic
hits_for : String -> &[(String, String, String)] -> &[(String, String, String)] -> Vec (String, String)
hits_for name inside outside =
  near = ((inside.iter!.filter (c -> c.0 == name)).map (c -> (c.1.clone!, c.2.clone!))).collect! : Vec (String, String)
  | not near.is_empty! = near
  | _                  =
    far : Vec (String, String) = Vec.new!
    it = outside.iter!
    loop
      Some c = it.next! else break
      | c.0 == name and not far.iter!.any (f -> f.0 == c.1) = far.push (c.1.clone!, c.2.clone!)
    | not far.is_empty! = far
    | _                 =
      std = Vec.new!
      it2 = STD_NAMES.iter!
      loop
        Some row = it2.next! else break
        | row.0 == name = std.push (row.1.to_string!, "the standard library".to_string!)
      std
```

`std_path` is the standard table's path for a bare type name, which
[`dotted`](dotted.vlt.md) reads as a type at the head of a dotted path.

```voltaic
pub(crate) std_path : &str -> Option (&'static str)
std_path name = (STD_NAMES.iter!.find (row -> row.0 == name)).map (row -> row.1)
```

`taken_names` lists the names the file already has: imported, declared, or exported by
a module it globs, and a class a template's import copied in, whose import was erased
(`crate.publish.inject`): a top-level `Monad (Result e)` block names it bare, and it
must not gain back the `use` of a trait that is never emitted (#530). `imported_names` takes the last segment of each name an import
brings in, whether the path is written with `::` or with dots (#702): a dotted
`pub import inner.Thing` in a dependency's `lib` re-exports `Thing`, not `inner.Thing`.

```voltaic
taken_names : &Program -> &str -> Vec String
taken_names program source =
  taken = declared_in source
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl =
      taken.extend (imported_names $ decl.path.as_str!)
      | &decl.alias is Some a = taken.push a.text.clone!
    | item is Item.Class c     = taken.push c.name.text.clone!
    | _                        = ()
  taken

imported_names : &str -> Vec String
imported_names path =
  inner =
    | path.find '{' is Some open = (path.split_at (open + 1)).1.trim_end_matches '}'
    | _                          = path
  names = Vec.new!
  it = inner.split ','
  loop
    Some piece = it.next! else break
    named = (piece.rsplit " as ").next!.unwrap_or ""
    last  = (named.rsplit "::").next!.unwrap_or ""
    word  = ((last.rsplit '.').next!.unwrap_or "").trim!
    | not word.is_empty! = names.push word.to_string!
  names

declared_in : &str -> Vec String
declared_in source =
  found = Vec.new!
  it = source.lines!
  loop
    Some line = it.next! else break
    found.extend (declared_head $ after_visibility line)
  found

exported_by : &str -> bool -> Vec String
exported_by text reexports =
  found = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | not line.starts_with "pub" = ()
    | _                          =
      after = after_visibility line
      | after.starts_with "import " =
        | reexports = found.extend (imported_names $ (after.trim_start_matches "import ").trim!)
        ()
      | _                           = found.extend (declared_head after)
  found

after_visibility : &str -> &str
after_visibility line =
  trimmed = line.trim_start!
  | trimmed.starts_with "pub" = (trimmed.split_once ' ').map_or "" (pair -> pair.1.trim_start!)
  | _                         = trimmed

declared_head : &str -> Vec String
declared_head rest =
  mut words = rest.split_whitespace!
  | words.next! is Some first =
    | words.next! is Some second =
      name = ident_prefix second
      | not name.chars!.next!.is_some_and (c -> c.is_ascii_uppercase!)                 = Vec.new!
      | first == "=" or first == "|" and name == second or DECLARERS.contains (&first) = vec name
      | _                                                                              = Vec.new!
    | _                          = Vec.new!
  | _                         = Vec.new!

ident_prefix : &str -> String
ident_prefix word =
  prefix = (word.chars!.take_while (c -> c.is_alphanumeric! or *c == '_')).collect! : String
  prefix
```

`crate_names` lists the public declarations of the crate's other files, and
`dependency_names` those of the workspace crates the manifest depends on.

```voltaic
crate_names : &Path -> Vec (String, String, String)
crate_names from =
  found = Vec.new!
  | crate.resolve.vlt_above from is Some dir =
    own = from.canonicalize!.unwrap_or_else (_ -> from.to_path_buf!)
    | (std.fs.read_dir $ &dir) is Ok entries =
      it = entries.flatten!
      loop
        Some entry = it.next! else break
        path = entry.path!
        | not crate.literate.is_voltaic (&path) or path.canonicalize!.is_ok_and (c -> c == own) = ()
        | (std.fs.read_to_string $ &path) is Ok raw                                             =
          text = crate.literate.voltaic_text (&path) raw
          stem = (crate.literate.source_stem $ &path).unwrap_or_default!
          it1 = (exported_by text.as_str! false).into_iter!
          loop
            Some name = it1.next! else break
            home =
              | stem == "lib" = format "crate::{name}"
              | _             = format "crate::{stem}::{name}"
            found.push (name, home, "this crate".to_string!)
      found
    | _                                      = found
  | _                                        = found

dependency_names : &Path -> &Path -> Vec (String, String, String)
dependency_names from root =
  found = Vec.new!
  it = (declared_dependencies from).into_iter!
  loop
    Some dep = it.next! else break
    named = dep.as_str!
    plain = (((root.join "crates").join named).join "vlt").join "lib.vlt"
    lib =
      | plain.is_file! = plain
      | _              = plain.with_extension "vlt.md"
    | (std.fs.read_to_string $ &lib) is Ok raw =
      text   = crate.literate.voltaic_text (&lib) raw
      head   = named.replace "-" "_"
      origin = format "dependency `{named}`"
      it1 = (exported_by text.as_str! true).into_iter!
      loop
        Some name = it1.next! else break
        found.push (name.clone!, format "{head}::{name}", origin.clone!)
  found

declared_dependencies : &Path -> Vec String
declared_dependencies from =
  names = Vec.new!
  | manifest_above from is Some manifest =
    | (std.fs.read_to_string $ &manifest) is Ok text =
      listed = false
      it = text.lines!
      loop
        Some raw = it.next! else break
        line = raw.trim!
        | line.starts_with "[dependencies."                                 =
          tail = line.trim_start_matches "[dependencies."
          names.push $ (tail.trim_end_matches ']').to_string!
          listed = false
        | line.starts_with "["                                              =
          listed = line == "[dependencies]" or line == "[dev-dependencies]"
        | listed and not line.starts_with "#" and line.find '=' is Some cut =
          key  = line[0..cut].trim!
          bare = (key.split '.').next!.unwrap_or key
          | not bare.is_empty! = names.push bare.to_string!
      names
    | _                                              = names
  | _                                    = names

manifest_above : &Path -> Option PathBuf
manifest_above from = 'done
  here    = from.canonicalize!.unwrap_or_else (_ -> from.to_path_buf!)
  climbed = 0
  loop
    | not (climbed < 8) =
      break
    here     = here.parent!? .to_path_buf!
    manifest = here.join "Cargo.toml"
    | manifest.is_file! and (std.fs.read_to_string $ &manifest).is_ok_and (t -> t.contains "[package]") =
      break 'done Some manifest
    climbed += 1
  None
```
