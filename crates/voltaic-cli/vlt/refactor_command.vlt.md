# `voltaic refactor`

`voltaic refactor` makes a change to the source that it can prove does not change what the
program does, and refuses to write anything when it cannot. The proof is the migrator's
gate offered as a user tool: both versions are built with this compiler and the generated
Rust must be identical, or identical up to the renamed name
([doc 143 §4](<../../../docs/143 - The Workspace and the Freeze.md#4-534--voltaic-refactor-and-voltaic-diff---semantic>)).
Three refactorings are here: `rename`, which edits a name through the language server's own
rename, `reorder`, which rearranges the definitions of a file, and `move`, which takes a
definition to another file of the crate ([its own page](refactor_move.vlt.md)). A refused
certificate is `VLT0712`, and a rename the language server would refuse keeps its own code.

```voltaic
import serde_json.{Map, Value}
import voltaic_diag.Code
import voltaic_lexer.TokenKind

import crate.diagnostics_json.{answer, located, put, show}
import crate.refactor_move.{is_module_path, located_name, moved}
import crate.run.usage
```

`RefactorArgs` is the parsed command line: the refactoring, its words, and the two flags.
`parse_refactor_args` reads it, one argument at a time through `refactor_flag`.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data RefactorArgs
  pub(crate) kind    String
  pub(crate) words   (Vec String)
  pub(crate) dry_run bool
  pub(crate) json    bool

pub(crate) parse_refactor_args : &[String] -> Result RefactorArgs String
parse_refactor_args args =
  parsed = RefactorArgs kind: String.new! words: Vec.new! dry_run: false json: false
  read   = ~(args.iter!.try_for_each (arg -> refactor_flag (&mut parsed) arg))
  | read is Err message    = Err message
  | parsed.words.is_empty! = Err $ "error: refactor needs a refactoring: `rename <path>:<line>:<column> <new>`, `move <crate::module::name> <file>` or `reorder <file> <name>...`".to_string!
  | _                      =
    kind  = parsed.words.remove 0
    words = parsed.words
    | kind == "rename" and words.len! != 2                      = Err $ "error: `refactor rename` takes `<path>:<line>:<column>` or `<crate::module::name>`, and the new name".to_string!
    | kind == "move" and words.len! != 2                        = Err $ "error: `refactor move` takes `<crate::module::name>` and the file to move it to".to_string!
    | kind == "reorder" and words.len! < 2                      = Err $ "error: `refactor reorder` takes a file and the definitions in their new order".to_string!
    | kind != "rename" and kind != "reorder" and kind != "move" = Err $ format "error: `{kind}` is not a refactoring; `voltaic refactor` makes `rename`, `move` and `reorder` (doc 143 §4.1)"
    | _                                                         = Ok (RefactorArgs kind: kind words: words dry_run: parsed.dry_run json: parsed.json)

refactor_flag : &mut RefactorArgs -> &str -> Result () String
refactor_flag parsed arg =
  | arg == "--dry-run"  =
    parsed.dry_run = true
    Ok ()
  | arg == "--json"     =
    parsed.json = true
    Ok ()
  | arg.starts_with '-' =
    help = usage!
    Err $ format "error: unknown flag `{arg}`\n\n{help}"
  | _                   =
    parsed.words.push arg.to_string!
    Ok ()

test "refactor reads a rename"
  args   = vec "rename".to_string! "a.vlt:3:5".to_string! "total".to_string! "--dry-run".to_string!
  parsed = (parse_refactor_args $ args.as_slice!).expect "should parse"
  assert_eq parsed.kind "rename"
  assert parsed.dry_run

test "refactor refuses what it does not make"
  args = vec "extract".to_string! "a.vlt".to_string!
  assert $ (parse_refactor_args $ args.as_slice!).unwrap_err!.contains "not a refactoring"
```

An `Edit` is one file's text before and after. A `Certificate` is what the command proved:
how the Rust compared, the substitution it allowed, the hashes that held and moved, and
the published names removed and added with the bump that implies.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Edit
  pub(crate) path   PathBuf
  pub(crate) before String
  pub(crate) after  String

@derive Debug Clone PartialEq Eq
pub(crate) data Certificate
  pub(crate) identity     &'static str
  pub(crate) substitution (Option (String, String))
  pub(crate) unchanged    usize
  pub(crate) moved        (Vec String)
  pub(crate) removed      (Vec String)
  pub(crate) added        (Vec String)
  pub(crate) semver       &'static str
```

`refactor_command` runs the refactoring. A refusal is reported with its code and nothing
is written; otherwise the files are written, and each one's sidecar regenerated when it
has one, unless `--dry-run` asked only for the edit and the certificate.

```voltaic
pub(crate) refactor_command : &[String] -> Result () String
refactor_command args =
  parsed = parse_refactor_args args
  made =
    | parsed.kind == "rename" = ~(renamed (&parsed.words[0]) $ &parsed.words[1])
    | parsed.kind == "move"   = ~(moved (&parsed.words[0]) $ &parsed.words[1])
    | _                       = ~(reordered (&parsed.words[0]) $ &parsed.words[1..parsed.words.len!])
  | made is Err message =
    | parsed.json =
      show $ &refusal_document (&parsed.words[0]) (&message)
      Err $ String.new!
    | _           = Err message
  | _                   =
    | made is Ok outcome =
      edits       = outcome.0
      certificate = outcome.1
      | parsed.json and parsed.dry_run =
        show $ &document (&parsed.kind) edits.as_slice! (&certificate) (not parsed.dry_run)
        Ok ()
      | _                              =
        | not parsed.dry_run = written $ edits.as_slice!
        printed (&parsed.kind) edits.as_slice! (&certificate) $ not parsed.dry_run
        Ok ()
    | _                  = Err $ String.new!

written : &[Edit] -> Result () String
written edits =
  it = edits.iter!
  loop
    Some edit = it.next! else break
    (std.fs.write (&edit.path) (&edit.after)).map_err (e -> format "error: cannot write {(.display edit.path)}: {e}")
  sidecars = edits.iter!
  loop
    Some edit = sidecars.next! else break
    | (crate.sig_command.sidecar_path $ &edit.path).exists! = crate.sig_command.write_sidecar $ &edit.path
  Ok ()
```

`refused` is a failed certificate's message, under `VLT0712`.

```voltaic
pub(crate) refused : &str -> String
refused reason = format "error[{(Code.RefactorCertificate.text!)}]: the refactoring changed the generated Rust beyond the substitution, so nothing was written: {reason}"
```

`renamed` is `refactor rename`. The name is given by its place, or by its module path, which
`place_of` turns into the place of the name in its definition. The language server's `renaming_at` finds every span to
edit, and refuses as the server would, except for a published name another file imports:
the command edits that file too, through `importer_edit`. Each edited file is then built
on both sides and must give the same Rust up to `new → old`, with `new` absent from the
old Rust so that the substitution is one to one. A local's rename must also leave every
hash as it was, since locals are not part of a hash.

```voltaic
renamed : &str -> &str -> Result (Vec Edit, Certificate) String
renamed place wanted =
  located_at = place_of place
  path       = located_at.0
  shown      = path.display!.to_string!
  raw        = (std.fs.read_to_string $ &path).map_err (e -> format "error: cannot read {shown}: {e}")
  text       = voltaic_driver.voltaic_text (&path) raw.clone!
  | offset_at (&text) located_at.1 located_at.2 is Some offset =
    renaming = voltaic_lsp.renaming_at (&text) (&path) offset wanted
    old = renaming.name.clone!
    spans : Vec (usize, usize) = (renaming.spans.iter!.map (s -> (raw_offset (&raw) (&text) s.0, raw_offset (&raw) (&text) s.1))).collect!
    spans.sort!
    edits     = vec (Edit path: path.clone! before: raw.clone! after: (replaced (&raw) spans.as_slice! wanted))
    published = renaming.defined and publishes_name path (&old)
    | published =
      others = (importers path $ &old).into_iter!
      loop
        Some other = others.next! else break
        changed = importer_edit (&other) (&old) wanted
        | changed is Some edit = edits.push edit
    kind =
      | published        = "published"
      | renaming.defined = "private"
      | _                = "local"
    certificate = certified edits.as_slice! (&old) wanted
    | kind == "local" and not certificate.moved.is_empty! = Err $ refused $ &format "renaming a local moved the hash of {(.join ", " (.as_slice certificate.moved))}"
    | _                                                   =
      | published =
        certificate.removed = vec $ old.clone!
        certificate.added = vec $ wanted.to_string!
        certificate.semver = "major"
      Ok (edits, certificate)
  | _                                                          = Err $ format "error: {shown} has no line {located_at.1}, column {located_at.2}"
```

`certified` builds each edited file on both sides with `gate_alpha`, the migrator's
renaming gate, and hashes both sides, with an empty substitution for a refactoring that
renames nothing. `tallied` does it for one file, counting the hashes that held and naming
the ones that moved.

```voltaic
certified : &[Edit] -> &str -> &str -> Result Certificate String
certified edits old wanted =
  renames : Vec (String, String) =
    | old.is_empty! = Vec.new!
    | _             = vec (old.to_string!, wanted.to_string!)
  each : Result (Vec (usize, Vec String)) String = (edits.iter!.map (edit -> tallied edit renames.as_slice!)).collect!
  | each is Err message = Err message
  | each is Ok counts   =
    unchanged : usize  = (counts.iter!.map (c -> c.0)).sum!
    moved : Vec String = (counts.into_iter!.flat_map (c -> c.1)).collect!
    substitution =
      | renames.is_empty! = None
      | _                 = Some (wanted.to_string!, old.to_string!)
    identity =
      | renames.is_empty! = "identical"
      | _                 = "identical-up-to"
    Ok (Certificate
      identity: identity
      substitution: substitution
      unchanged: unchanged
      moved: moved
      removed: Vec.new!
      added: Vec.new!
      semver: "none")

tallied : &Edit -> &[(String, String)] -> Result (usize, Vec String) String
tallied edit renames =
  before = voltaic_driver.voltaic_text (&edit.path) edit.before.clone!
  after  = voltaic_driver.voltaic_text (&edit.path) edit.after.clone!
  gate   = voltaic_driver.gate_alpha renames (&edit.path) (&before) $ &after
  | not gate.passed! = Err $ refused $ &format "{(.display edit.path)}: {(gate.explain!)}"
  | _                =
    was = (voltaic_driver.hash_source (&edit.path) $ &before).map_err (e -> format "error: {e}")
    now = (voltaic_driver.hash_source (&edit.path) $ &after).map_err (e -> format "error: {e}")
    kept = (was.iter!.filter (one -> now.iter!.any (n -> n.hash == one.hash))).count!
    gone : Vec String = ((was.iter!.filter (one -> not now.iter!.any (n -> n.hash == one.hash))).map (one -> one.name.clone!)).collect!
    Ok (kept, gone)
```

`place_of` reads either form of a name's place; for a module path it finds the name's first
whole-word occurrence in its definition, which is where the definition names it, and
`word_at` finds that occurrence, asking `whole_word` of each. `position_of` splits `<path>:<line>:<column>`, both numbers from 1. `offset_at` turns a
line and a column in characters into a byte offset of the text, and `raw_offset` carries an
offset in a page's translated text back to the page, which keeps every code line where it
is ([doc 110 §2](<../../../docs/110 - 112 - Literate Source Files.md#2-the-translation>)).
`replaced` writes the new name over each span.

```voltaic
place_of : &str -> Result (PathBuf, usize, usize) String
place_of place =
  | not is_module_path place = position_of place
  | _                        =
    located = located_name place
    shown   = located.file.display!.to_string!
    raw     = (std.fs.read_to_string $ &located.file).map_err (e -> format "error: cannot read {shown}: {e}")
    text    = voltaic_driver.voltaic_text (&located.file) raw
    spans   = (voltaic_driver.definition_spans $ &text).map_err (e -> format "error: {shown} does not parse: {e}")
    | spans.iter!.find (s -> s.0 == located.name) is Some held =
      span = held.1
      body = (text.get (span.0..span.1)).unwrap_or ""
      | (word_at body $ &located.name) is Some at =
        offset = span.0 + at
        before = (text.get (0..offset)).unwrap_or ""
        line   = (before.matches '\n').count! + 1
        column = (before.chars!.rev!.take_while (c -> *c != '\n')).count! + 1
        Ok (located.file.clone!, line, column)
      | _                                         = Err $ format "error: {shown} has no definition named `{located.name}`"
    | _                                                        = Err $ format "error: {shown} has no definition named `{located.name}`"

word_at : &str -> &str -> Option usize
word_at text name = ((text.match_indices name).find (pair -> whole_word text pair.0 name.len!)).map (pair -> pair.0)

whole_word : &str -> usize -> usize -> bool
whole_word text at len =
  bytes = text.as_bytes!
  word  = (b : u8) -> b.is_ascii_alphanumeric! or b == b'_'
  end   = at + len
  (at == 0 or not word bytes[at - 1]) and (end >= bytes.len! or not word bytes[end])

pub(crate) position_of : &str -> Result (PathBuf, usize, usize) String
position_of place =
  wrong = format "error: `{place}` is not `<path>:<line>:<column>`"
  | place.rsplit_once ':' is Some tail =
    | tail.0.rsplit_once ':' is Some head =
      | head.1.parse! is Ok line =
        | tail.1.parse! is Ok column =
          | line == 0 or column == 0 = Err wrong
          | _                        = Ok (PathBuf.from head.0, line, column)
        | _                          = Err wrong
      | _                        = Err wrong
    | _                                   = Err wrong
  | _                                  = Err wrong

pub(crate) offset_at : &str -> usize -> usize -> Option usize
offset_at text line column =
  start = 0
  row   = 1
  loop
    | row == line =
      break
    at    = ((text.get (start..text.len!)).and_then (rest -> rest.find '\n'))?
    start = start + at + 1
    row += 1
  rest = (text.get (start..text.len!)).unwrap_or ""
  | rest.char_indices!.enumerate!.find (e -> e.0 + 1 == column or e.1.1 == '\n') is Some hit =
    | hit.0 + 1 == column = Some $ start + hit.1.0
    | _                   = None
  | rest.chars!.count! + 1 == column                                                         = Some $ start + rest.len!
  | _                                                                                        = None

pub(crate) raw_offset : &str -> &str -> usize -> usize
raw_offset raw text at =
  before = (text.get (0..at)).unwrap_or ""
  row    = (before.matches '\n').count!
  column = at - (before.rfind '\n').map_or 0 (n -> n + 1)
  start  = 0
  seen   = 0
  loop
    | seen == row =
      break
    Some found = (raw.get (start..raw.len!)).and_then (rest -> rest.find '\n') else break
    start = start + found + 1
    seen += 1
  start + column

pub(crate) replaced : &str -> &[(usize, usize)] -> &str -> String
replaced text spans wanted =
  out  = String.new!
  from = 0
  it = spans.iter!
  loop
    Some span = it.next! else break
    | span.0 < from = ()
    | _             =
      out.push_str ((text.get (from..span.0)).unwrap_or "")
      out.push_str wanted
      from = span.1
      ()
  out.push_str ((text.get (from..text.len!)).unwrap_or "")
  out

test "a place reads as a path, a line and a column"
  assert_eq (position_of "src/a.vlt:3:7") (Ok (PathBuf.from "src/a.vlt", 3, 7))
  assert $ (position_of "src/a.vlt:0:7").is_err!
  assert $ (position_of "src/a.vlt").is_err!

test "a line and a column find their byte"
  assert_eq (offset_at "ab\ncd\n" 2 2) (Some 4)
  assert_eq (offset_at "ab\ncd\n" 3 1) (Some 6)
  assert_eq (offset_at "ab\n" 1 9) None

test "spans are replaced in order"
  assert_eq (replaced "a + a" (&[(0, 1), (4, 5)]) "b") "b + b"
```

`publishes_name` is true when the file's sidecar publishes the name. `importers` lists the
other sources that import it: the file's siblings and, inside a workspace laid out as
`crates/<name>/vlt/`, every crate's sources. A source imports the name when one of its
`import` lines names the file's module and the name.

```voltaic
publishes_name : &Path -> &str -> bool
publishes_name path name =
  | (std.fs.read_to_string $ crate.sig_command.sidecar_path path) is Ok text =
    head = format "{name} :"
    text.lines!.any (line -> line.starts_with head.as_str!)
  | _                                                                        = false

importers : &Path -> &str -> Vec PathBuf
importers path name =
  | voltaic_driver.source_stem path is Some stem =
    own = path.canonicalize!.unwrap_or_else (_ -> path.to_path_buf!)
    dirs : Vec PathBuf = (path.parent!.map (p -> p.to_path_buf!)).into_iter!.collect!
    | voltaic_driver.workspace_above path is Some root and std.fs.read_dir (root.join "crates") is Ok crates =
      each = crates.flatten!
      loop
        Some entry = each.next! else break
        vlt = entry.path!.join "vlt"
        | vlt.is_dir! and not dirs.contains (&vlt) = dirs.push vlt
    found = Vec.new!
    it = dirs.iter!
    loop
      Some dir = it.next! else break
      files = (crate.base_tree.sources_under dir).into_iter!
      loop
        Some file = files.next! else break
        | file.canonicalize!.unwrap_or_else (_ -> file.clone!) == own = ()
        | (std.fs.read_to_string $ &file) is Ok raw                   =
          text = voltaic_driver.voltaic_text (&file) raw
          | text.lines!.any (line -> imports_from line (&stem) name) = found.push file
    found.sort!
    found.dedup!
    found
  | _                                            = Vec.new!

imports_from : &str -> &str -> &str -> bool
imports_from line stem name =
  trimmed = line.trim_start!
  | not trimmed.starts_with "import " and not trimmed.starts_with "pub import " = false
  | _                                                                           = (trimmed.contains (&format "{stem}::") or trimmed.contains (&format "{stem}.")) and word_in trimmed name

word_in : &str -> &str -> bool
word_in text name = (text.match_indices name).any (pair -> whole_word text pair.0 name.len!)

test "an import names a module and a name"
  assert $ imports_from "import crate::published::total" "published" "total"
  assert $ imports_from "import crate.published.{{total, other}}" "published" "total"
  assert $ not imports_from "import crate::published::totals" "published" "total"
  assert $ not imports_from "total = 1" "published" "total"
```

`importer_edit` renames the name in an importing file: every identifier token spelled so,
except one after a `.` outside an `import` line, which is a field or a method of something
else. The certificate is what proves the edit: had it renamed something that is not the
import, the Rust would differ beyond the substitution.

```voltaic
importer_edit : &Path -> &str -> &str -> Result (Option Edit) String
importer_edit path old wanted =
  shown = path.display!.to_string!
  raw = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
  text = voltaic_driver.voltaic_text path raw.clone!
  tokens = ((voltaic_lexer.lex $ &text).map (lexed -> voltaic_parser.contextual_keywords $ &lexed)).map_err (e -> format "error: {shown} does not lex: {e | ?}")
  spans : Vec (usize, usize) = Vec.new!
  dotted = false
  it = tokens.iter!
  loop
    Some token = it.next! else break
    after_dot = dotted
    dotted    = token.kind == TokenKind.Dot
    | ident_of (&token.kind) != Some old or after_dot and not on_import_line (&text) token.span.0 = ()
    | _                                                                                           =
      spans.push (raw_offset (&raw) (&text) token.span.0, raw_offset (&raw) (&text) token.span.1)
      ()
  | spans.is_empty! = Ok None
  | _               = Ok $ Some (Edit path: path.to_path_buf! before: raw.clone! after: (replaced (&raw) spans.as_slice! wanted))

ident_of : &TokenKind -> Option (&str)
ident_of (TokenKind.Ident text) = Some $ text.as_str!
ident_of _ = None

on_import_line : &str -> usize -> bool
on_import_line text at =
  start   = (((text.get (0..at)).unwrap_or "").rfind '\n').map_or 0 (n -> n + 1)
  line    = (text.get (start..text.len!)).unwrap_or ""
  trimmed = line.trim_start!
  trimmed.starts_with "import " or trimmed.starts_with "pub import "
```

`reordered` is `refactor reorder`: the named definitions trade places, each taking the
place the next name's held, in the order given, and the rest of the file stays where it
is. `slotted` finds each name's place and text, refusing a name with no definition or
named twice. In a plain `.vlt` a definition carries the comment lines directly above it,
which `carried` walks back over. The certificate is that every
definition keeps its hash and that the Rust holds the same items, which is the migrator's
`item_set` gate.

```voltaic
reordered : &str -> &[String] -> Result (Vec Edit, Certificate) String
reordered file names =
  path        = PathBuf.from file
  shown       = path.display!.to_string!
  raw         = (std.fs.read_to_string $ &path).map_err (e -> format "error: cannot read {shown}: {e}")
  text        = voltaic_driver.voltaic_text (&path) raw.clone!
  spans       = (voltaic_driver.definition_spans $ &text).map_err (e -> format "error: {shown} does not parse: {e}")
  placed      = slotted (&path) (&raw) (&text) spans.as_slice! names Vec.new! Vec.new!
  slots       = placed.0
  pieces      = placed.1
  mut ordered = slots.clone!
  ordered.sort!
  after = raw.clone!
  k     = ordered.len!
  loop
    | k == 0 =
      break
    k -= 1
    slot = ordered[k]
    after.replace_range (slot.0..slot.1) (&pieces[k])
  edit        = Edit path: path.clone! before: raw.clone! after: after
  before_text = text.clone!
  after_text  = voltaic_driver.voltaic_text (&path) edit.after.clone!
  pair        = (voltaic_driver.transpiled (&path) (&before_text) $ &after_text).map_err (gate -> refused $ &gate.explain!)
  gate        = voltaic_driver.item_set (&pair.0) $ &pair.1
  | not gate.passed! = Err $ refused $ &gate.explain!
  | _                =
    mut was = (voltaic_driver.hash_source (&path) $ &before_text).map_err (e -> format "error: {e}")
    mut now = (voltaic_driver.hash_source (&path) $ &after_text).map_err (e -> format "error: {e}")
    was.sort_by_key (h -> h.name.clone!)
    now.sort_by_key (h -> h.name.clone!)
    | was != now = Err $ refused "a definition's hash moved"
    | _          =
      certificate = Certificate
        identity: "identical-items"
        substitution: None
        unchanged: was.len!
        moved: Vec.new!
        removed: Vec.new!
        added: Vec.new!
        semver: "none"
      Ok (vec edit, certificate)

type Placed = (Vec (usize, usize), Vec String)

slotted : &Path -> &str -> &str -> &[(String, voltaic_ast.Span)] -> &[String] -> Vec (usize, usize) -> Vec String -> Result Placed String
slotted path raw text spans names slots pieces =
  | names.split_first! is Some parts =
    name = parts.0
    shown = path.display!.to_string!
    held : Vec (&(String, voltaic_ast.Span)) = (spans.iter!.filter (s -> &s.0 == name)).collect!
    | held.len! != 1 = Err $ format "error: {shown} has no definition named `{name}`"
    | _              =
      span  = held[0].1
      start = carried raw (voltaic_driver.is_literate path) $ raw_offset raw text span.0
      end   = raw_offset raw text span.1
      | slots.contains (&(start, end)) = Err $ format "error: `{name}` is named twice"
      | _                              =
        piece = (raw.get (start..end)).unwrap_or ""
        ~(slotted path raw text spans parts.1 ([slots, vec (start, end)].concat!) ([pieces, vec $ piece.to_string!].concat!))
  | _                                = Ok (slots, pieces)

pub(crate) carried : &str -> bool -> usize -> usize
carried raw literate start =
  at = (((raw.get (0..start)).unwrap_or "").rfind '\n').map_or 0 (n -> n + 1)
  | literate = start
  | at == 0  = at
  | _        =
    above : usize = (((((raw.get (0..at - 1)).unwrap_or "").split '\n').rev!.take_while (line -> line.trim_start!.starts_with "--")).map (line -> line.len! + 1)).sum!
    at - above
```

`printed` reports the refactoring: what it changed, the certificate, and what was
written. `document` is the same as the shared JSON document's `refactor` key
([doc 143 §4.2](<../../../docs/143 - The Workspace and the Freeze.md#42-command>)), and
`refusal_document` is a refusal as a diagnostic.

```voltaic
printed : &str -> &[Edit] -> &Certificate -> bool -> ()
printed kind edits certificate wrote =
  it = edits.iter!
  loop
    Some edit = it.next! else break
    shown            = edit.path.display!.to_string!
    was : Vec (&str) = edit.before.lines!.collect!
    now : Vec (&str) = edit.after.lines!.collect!
    line             = 0
    loop
      | line >= was.len! or line >= now.len! =
        break

      | was[line] != now[line] and kind == "rename" = print "{shown}:{(line + 1)}: {now[line]}"
      line += 1
  verdict =
    | &certificate.substitution is Some pair    = format "the generated Rust is identical up to `{pair.0}` -> `{pair.1}`"
    | certificate.identity == "identical-items" = "the generated Rust holds the same items".to_string!
    | _                                         = "the generated Rust is identical".to_string!
  print "certificate: {verdict}; {certificate.unchanged} hash(es) unchanged"
  | kind == "move" = print "  with `use` lines set aside, and rustc accepts the crate after the move"

  | not certificate.moved.is_empty! and kind == "move" = print "  its hash, or a dependant's, moves with its path: {(.join ", " (.as_slice certificate.moved))}"
  | not certificate.moved.is_empty!                    = print "  renamed, so its hash moves: {(.join ", " (.as_slice certificate.moved))}"

  | not certificate.removed.is_empty! = print "  interface: removed {(.join ", " (.as_slice certificate.removed))}, added {(.join ", " (.as_slice certificate.added))}; semver: {certificate.semver}"
  verb =
    | wrote = "written"
    | _     = "would write (dry run)"
  files = edits.iter!
  loop
    Some edit = files.next! else break
    print "{verb}: {(.display edit.path)}"

document : &str -> &[Edit] -> &Certificate -> bool -> Value
document kind edits certificate wrote =
  files : Vec Value = (edits.iter!.map (e -> file_json e wrote)).collect!
  proof             = Map.new!
  put (&mut proof) "rust" $ Value.String $ certificate.identity.to_string!
  | &certificate.substitution is Some pair = put (&mut proof) "substitution" $ Value.String $ format "{pair.0} -> {pair.1}"
  put (&mut proof) "hashes_unchanged" $ Value.from certificate.unchanged
  put (&mut proof) "hashes_moved" $ strings $ certificate.moved.as_slice!
  interface = Map.new!
  put (&mut interface) "removed" $ strings $ certificate.removed.as_slice!
  put (&mut interface) "added" $ strings $ certificate.added.as_slice!
  put (&mut proof) "interface" $ Value.Object interface
  put (&mut proof) "semver" $ Value.String $ certificate.semver.to_string!
  refactor = Map.new!
  put (&mut refactor) "kind" $ Value.String $ kind.to_string!
  put (&mut refactor) "files" $ Value.Array files
  put (&mut refactor) "certificate" $ Value.Object proof
  answer Vec.new! $ vec ("refactor", Value.Object refactor)

file_json : &Edit -> bool -> Value
file_json edit wrote =
  entry = Map.new!
  put (&mut entry) "path" $ Value.String $ edit.path.display!.to_string!
  put (&mut entry) "written" $ Value.Bool wrote
  Value.Object entry

strings : &[String] -> Value
strings every = Value.Array $ (every.iter!.map (s -> Value.String $ s.clone!)).collect!

refusal_document : &str -> &str -> Value
refusal_document place message =
  rest = (message.strip_prefix "error[").unwrap_or ""
  code = (rest.split_once ']').map_or String.new! (pair -> pair.0.to_string!)
  said = (message.split_once "]: ").map_or message.to_string! (pair -> pair.1.to_string!)
  path = (place.split_once ':').map_or place (pair -> pair.0)
  answer (vec $ located code "error" said path 1 1) Vec.new!
```
