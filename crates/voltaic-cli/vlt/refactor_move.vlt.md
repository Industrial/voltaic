# `voltaic refactor move`, and names by their module path

`refactor move <crate::module::name> <file>` moves a definition to another file of the same
crate. The definition's text is cut from its file and added to the end of the target, and the
`import` lines follow it: the target gains the imports the definition reads, the file it left
imports it back when it still uses it, and every other file of the crate that imported it from
the old module imports it from the new one
([doc 143 §4.1](<../../../docs/143 - The Workspace and the Freeze.md#41-the-refactorings-the-list-the-owner-approves>)).

The certificate has two halves. Both versions of the whole crate are built with this compiler
in a scratch copy, and every item of the Rust must be the same once `use` lines are set aside
and the moved name's new path is read as its old one. Then rustc must accept the crate after
the move, because privacy is rustc's to judge and a move can break it. A refusal is `VLT0712`,
and nothing is written.

```voltaic
import crate.refactor_command.{Certificate, Edit, carried, raw_offset, refused}
```

`Located` is a name given by its module path: the crate's source directory, the file that
holds the module, the module's segments and the name. `located_name` reads
`crate::module::name`, or the dotted `crate.module.name`, against the current directory: the
crate's sources are its `vlt/` when it has one, and the directory itself otherwise.
`is_module_path` tells this form from `<path>:<line>:<column>`.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Located
  pub(crate) root     PathBuf
  pub(crate) file     PathBuf
  pub(crate) segments (Vec String)
  pub(crate) name     String

pub(crate) is_module_path : &str -> bool
is_module_path place = place.starts_with "crate::" or place.starts_with "crate." and not place.contains ':' and not place.contains '/'

pub(crate) located_name : &str -> Result Located String
located_name place =
  wrong = format "error: `{place}` is not `crate::<module>::<name>`"
  spelled = place.replace "::" "."
  parts : Vec String = ((spelled.split '.').map (p -> p.to_string!)).collect!
  | parts.len! < 2 or parts[0] != "crate" or parts.iter!.any (p -> p.is_empty!) = Err wrong
  | _                                                                           =
    root     = crate_root!
    segments = parts[1..parts.len! - 1].to_vec!
    name     = parts[parts.len! - 1].clone!
    | (module_file root $ segments.as_slice!) is Some file = Ok (Located root: root file: file segments: segments name: name)
    | _                                                    = Err $ format "error: no source holds `{(module_text (segments.as_slice!))}` under {(root.display!)}"

crate_root : PathBuf
crate_root =
  | (Path.new "vlt").is_dir! = PathBuf.from "vlt"
  | _                        = PathBuf.from "."

module_file : &Path -> &[String] -> Option PathBuf
module_file root segments =
  stems : Vec PathBuf =
    | segments.is_empty! = vec (root.join "lib") (root.join "main")
    | _                  = vec $ root.join (segments.join "/")
  found : Option PathBuf = None
  it = stems.iter!
  loop
    Some stem = it.next! else break
    it2 = [".vlt.md", ".vlt"].into_iter!
    loop
      Some suffix = it2.next! else break
      mut shown = stem.as_os_str!.to_os_string!
      shown.push suffix
      candidate = PathBuf.from shown
      | candidate.is_file! =
        found = Some candidate
        break
    | found.is_some! =
      break
  found

test "a module path names a module and a name"
  assert $ is_module_path "crate::shapes::double"
  assert $ is_module_path "crate.shapes.double"
  assert $ not is_module_path "vlt/shapes.vlt.md:3:1"
  assert (located_name "crate").is_err!
  assert (located_name "other::shapes::double").is_err!
```

`module_of` is the module path of a file under the crate's sources: its path without the
suffix, with the root file (`lib` or `main`) as the crate itself. `bare` takes the suffix off a
source's path, and `module_text` writes a module path in Rust's spelling, `crate::a::b`.

```voltaic
module_of : &Path -> &Path -> Option (Vec String)
module_of root file =
  inside = (file.strip_prefix root).ok!
  shown = inside.display!.to_string!
  stem = bare $ &shown
  parts : Vec String = ((stem.split '/').map (p -> p.to_string!)).collect!
  | parts.len! == 1 and (parts[0] == "lib" or parts[0] == "main") = Some $ Vec.new!
  | _                                                             = Some parts

bare : &str -> Option String
bare shown =
  | shown.strip_suffix ".vlt.md" is Some stem = Some $ stem.to_string!
  | _                                         = (shown.strip_suffix ".vlt").map (s -> s.to_string!)

module_text : &[String] -> String
module_text segments =
  | segments.is_empty! = "crate".to_string!
  | _                  = format "crate::{(segments.join "::")}"

test "a file's module is its path under the sources"
  assert_eq (module_of (Path.new "vlt") $ Path.new "vlt/a/b.vlt.md") (Some $ vec "a".to_string! "b".to_string!)
  assert_eq (module_of (Path.new "vlt") $ Path.new "vlt/lib.vlt") (Some $ Vec.new!)
  assert_eq (module_of (Path.new "vlt") $ Path.new "elsewhere/a.vlt") None
  assert_eq (module_text $ &[]) "crate"
```

`Import` is one `import` line taken apart: what precedes the path (indentation and `pub`), the
module path in Rust's spelling, each entry as written, and whether the line was dotted.
`import_of` reads it, `entry_name` is the name an entry brings from the module and `entry_local`
the name it binds, `names_from` is true for a line importing a name from a module, and
`import_line` writes an import back in the line's own spelling.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Import
  pub(crate) lead    String
  pub(crate) path    String
  pub(crate) entries (Vec String)
  pub(crate) dotted  bool

pub(crate) import_of : &str -> Option Import
import_of line =
  trimmed = line.trim_start!
  indent  = ((line.get (0..line.len! - trimmed.len!)).unwrap_or "").to_string!
  keyword =
    | trimmed.starts_with "pub import " = "pub import "
    | trimmed.starts_with "import "     = "import "
    | _                                 = ""
  | keyword.is_empty! = None
  | _                 =
    body    = ((trimmed.get (keyword.len!..trimmed.len!)).unwrap_or "").trim!
    dotted  = not body.contains "::"
    spelled = body.replace "::" "."
    | spelled.find '{' is Some open =
      head = ((spelled.get (0..open)).unwrap_or "").trim_end_matches '.'
      inside = ((spelled.get (open + 1..spelled.len!)).unwrap_or "").trim_end_matches '}'
      entries : Vec String = (((inside.split ',').map (e -> e.trim!.to_string!)).filter (e -> not e.is_empty!)).collect!
      Some (Import
        lead: format "{indent}{keyword}"
        path: head.replace "." "::"
        entries: entries
        dotted: dotted)
    | _                             =
      cut = (spelled.rfind '.')?
      Some (Import
        lead: format "{indent}{keyword}"
        path: ((spelled.get (0..cut)).unwrap_or "").replace "." "::"
        entries: vec $ ((spelled.get (cut + 1..spelled.len!)).unwrap_or "").to_string!
        dotted: dotted)

entry_name : &str -> &str
entry_name entry = entry.split_whitespace!.next!.unwrap_or entry

entry_local : &str -> &str
entry_local entry = entry.split_whitespace!.last!.unwrap_or entry

names_from : &str -> &str -> &str -> bool
names_from line from name =
  | import_of line is Some taken = taken.path == from and taken.entries.iter!.any (e -> entry_name e == name)
  | _                            = false

import_line : &Import -> String
import_line taken =
  path =
    | taken.dotted = taken.path.replace "::" "."
    | _            = taken.path.clone!
  sep =
    | taken.dotted = "."
    | _            = "::"
  | taken.entries.len! == 1 = format "{taken.lead}{path}{sep}{taken.entries[0]}"
  | _                       = format "{taken.lead}{path}{sep}{{{(taken.entries.join ", ")}}}"

test "an import line comes apart and back together"
  one = (import_of "import crate::shapes::double").expect "an import"
  assert_eq one.path "crate::shapes"
  assert_eq one.entries (vec $ "double".to_string!)
  assert_eq (import_line $ &one) "import crate::shapes::double"
  many = (import_of "  pub import crate.shapes.{{double, Area as Size}}").expect "an import"
  assert_eq many.path "crate::shapes"
  assert_eq (entry_local $ &many.entries[1]) "Size"
  assert_eq (entry_name $ &many.entries[1]) "Area"
  assert_eq (import_line $ &many) "  pub import crate.shapes.{{double, Area as Size}}"
  assert_eq (import_of "double n = n") None
```

`moved` is `refactor move`. It finds the definition by its module path, refuses a target that
is not another existing file of the same crate, and builds the edit of every file the move
touches through `move_edits`. `certified_move` proves it, and a published definition's move is
reported as the interface losing the old path and gaining the new one, which is a major bump.

```voltaic
pub(crate) moved : &str -> &str -> Result (Vec Edit, Certificate) String
moved place target_given =
  located = located_name place
  target  = PathBuf.from target_given
  | not target.is_file! = Err $ format "error: {target_given} does not exist; `refactor move` moves a definition into a file the crate already has"
  | _                   =
    root_full   = located.root.canonicalize!.map_err (e -> format "error: cannot read {(located.root.display!)}: {e}")
    from_full   = located.file.canonicalize!.map_err (e -> format "error: cannot read {(located.file.display!)}: {e}")
    target_full = target.canonicalize!.map_err (e -> format "error: cannot read {target_given}: {e}")
    | from_full == target_full = Err $ format "error: `{located.name}` is already in {target_given}"
    | _                        =
      | (module_of (&root_full) $ &target_full) is Some to_module =
        inside      = (target_full.strip_prefix (&root_full)).map_or target.clone! (p -> p.to_path_buf!)
        target_path = located.root.join inside
        made        = move_edits located (&target_path) $ to_module.as_slice!
        edits       = made.0
        published   = made.1
        old_path    = format "{(module_text (located.segments.as_slice!))}::{located.name}"
        new_path    = format "{(module_text (to_module.as_slice!))}::{located.name}"
        certificate = certified_move (&located.root) edits.as_slice! old_path $ new_path
        | published =
          certificate.removed = vec $ old_path.clone!
          certificate.added = vec $ new_path.clone!
          certificate.semver = "major"
        Ok (edits, certificate)
      | _                                                         = Err $ format "error: {target_given} is not a source of the crate under {(located.root.display!)}"
```

`move_edits` makes the edits and says whether the definition is published, `pub` without a
restriction. The definition is cut from its file with the comment lines it carries, and a code
block it leaves empty goes with it. The target gains the source file's imports the definition
reads, an import of each sibling definition it calls, and the definition at the end of its last
code block; an import of the name from the old module is dropped from the target, and the source
file imports the name back when it still uses it. Every other source of the crate has its
import of the name from the old module pointed at the new one.

```voltaic
move_edits : &Located -> &Path -> &[String] -> Result (Vec Edit, bool) String
move_edits located target to_module =
  from_path = located.file.clone!
  shown = from_path.display!.to_string!
  raw = (std.fs.read_to_string $ &from_path).map_err (e -> format "error: cannot read {shown}: {e}")
  text = voltaic_driver.voltaic_text (&from_path) raw.clone!
  spans = (voltaic_driver.definition_spans $ &text).map_err (e -> format "error: {shown} does not parse: {e}")
  held : Vec (&(String, voltaic_ast.Span)) = (spans.iter!.filter (s -> s.0 == located.name)).collect!
  | held.len! != 1 = Err $ format "error: {shown} has no definition named `{located.name}`"
  | _              =
    span = held[0].1
    literate = voltaic_driver.is_literate $ &from_path
    start = carried (&raw) literate $ raw_offset (&raw) (&text) span.0
    end = raw_offset (&raw) (&text) span.1
    piece = ((raw.get (start..end)).unwrap_or "").trim_end!.to_string!
    used = identifiers $ &piece
    published = is_published $ &piece
    from_text = module_text $ located.segments.as_slice!
    to_text = module_text to_module
    cut_end = past_blank (&raw) end
    head = (raw.get (0..start)).unwrap_or ""
    tail = (raw.get (cut_end..raw.len!)).unwrap_or ""
    left = without_empty_blocks $ &format "{head}{tail}"
    left_text = voltaic_driver.voltaic_text (&from_path) left.clone!
    source_lines : Vec String = Vec.new!
    | (identifiers $ &left_text).contains (&located.name) = source_lines.push (import_line $ &Import
      lead: "import ".to_string!
      path: to_text.clone!
      entries: vec $ located.name.clone!
      dotted: false)
    source_after = with_imports (&from_path) left $ source_lines.as_slice!
    target_lines : Vec String = Vec.new!
    each = text.lines!
    loop
      Some line = each.next! else break
      | import_of line is Some taken and taken.path != to_text and taken.entries.iter!.any (e -> used.iter!.any (u -> u == entry_local e)) = target_lines.push (line.trim!.to_string!)
    siblings : Vec String = ((spans.iter!.map (s -> s.0.clone!)).filter (n -> n != &located.name and not n.contains ' ' and not n.contains '.' and used.contains n)).collect!
    | not siblings.is_empty! = target_lines.push (import_line $ &Import lead: "import ".to_string! path: from_text.clone! entries: siblings dotted: false)
    target_raw = (std.fs.read_to_string target).map_err (e -> format "error: cannot read {(target.display!)}: {e}")
    target_text = voltaic_driver.voltaic_text target target_raw.clone!
    have : Vec String = (target_text.lines!.map (l -> l.trim!.to_string!)).collect!
    fresh : Vec String = (target_lines.into_iter!.filter (l -> not have.contains l)).collect!
    dropped = (dropping_import (&target_raw) (&target_text) from_text $ &located.name).unwrap_or target_raw.clone!
    imported = with_imports target (&dropped) $ fresh.as_slice!
    target_after = appended target imported $ &piece
    edits = vec (Edit path: from_path.clone! before: raw.clone! after: source_after) (Edit path: target.to_path_buf! before: target_raw.clone! after: target_after)
    from_full = from_path.canonicalize!.unwrap_or_else (_ -> from_path.clone!)
    target_full = target.canonicalize!.unwrap_or_else (_ -> target.to_path_buf!)
    others = (crate.base_tree.sources_under $ &located.root).into_iter!
    loop
      Some other = others.next! else break
      full = other.canonicalize!.unwrap_or_else (_ -> other.clone!)
      | full == from_full or full == target_full         = ()
      | (std.fs.read_to_string $ &other) is Ok other_raw =
        other_text = voltaic_driver.voltaic_text (&other) other_raw.clone!
        | repointed (&other_raw) (&other_text) from_text to_text (&located.name) is Some after = edits.push (Edit path: other.clone! before: other_raw.clone! after: after)
    Ok (edits, published)
```

`identifiers` is every identifier token of a piece of source. `is_published` is true for a
definition with a line that starts with `pub` and no restriction after it. `past_blank` moves
an end past the line break that ends the definition and one blank line after it.

```voltaic
identifiers : &str -> Vec String
identifiers text =
  | (voltaic_lexer.lex text).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    found : Vec String = Vec.new!
    it = tokens.iter!
    loop
      Some token = it.next! else break
      | &token.kind is voltaic_lexer.TokenKind.Ident name and not found.contains name = found.push name.clone!
    found
  | _                                                                                                = Vec.new!

is_published : &str -> bool
is_published piece = piece.lines!.any (l -> l.starts_with "pub ")

past_blank : &str -> usize -> usize
past_blank raw end =
  at   = end
  rest = (raw.get (at..raw.len!)).unwrap_or ""
  | rest.starts_with '\n' =
    at += 1
  after = (raw.get (at..raw.len!)).unwrap_or ""
  | after.starts_with '\n' =
    at += 1
  at

test "a definition's identifiers and whether it is published"
  assert $ (identifiers "area w h = double w * h").contains (&"double".to_string!)
  assert $ is_published "pub area : u64 -> u64\narea n = n"
  assert $ not is_published "pub(crate) area : u64 -> u64\narea n = n"
  assert $ not is_published "area : u64 -> u64\narea n = n"
  assert_eq (past_blank "a\n\nb" 1) 3
```

`without_empty_blocks` removes a code block that holds only blank lines, which is what cutting
a page's only definition from a block leaves. `with_imports` adds import lines after the last
import of a file, or at the start of its code when it has none. `appended` adds the definition
at the end of a page's last code block, or at the end of a plain file.

```voltaic
without_empty_blocks : &str -> String
without_empty_blocks text =
  lines : Vec (&str) = (text.split '\n').collect!
  kept : Vec (&str) = Vec.new!
  i = 0
  loop
    | i >= lines.len!                    =
      break
    | lines[i].trim_end! == "```voltaic" =
      mut j = i + 1
      loop
        | j >= lines.len! or not lines[j].trim!.is_empty! =
          break
        j += 1
      | j < lines.len! and lines[j].trim_end! == "```" =
        i = j + 1
        | not kept.is_empty! and kept[kept.len! - 1].trim!.is_empty! and i < lines.len! and lines[i].trim!.is_empty! =
          i += 1
      | _                                              =
        kept.push lines[i]
        i += 1
    | _                                  =
      kept.push lines[i]
      i += 1
  kept.join "\n"

with_imports : &Path -> &str -> &[String] -> String
with_imports path raw added =
  | added.is_empty! = raw.to_string!
  | _               =
    text = voltaic_driver.voltaic_text path raw.to_string!
    lines : Vec (&str) = (raw.split '\n').collect!
    last : Option usize = None
    each = (text.split '\n').enumerate!
    loop
      Some pair = each.next! else break
      | (import_of pair.1).is_some! =
        last = Some pair.0
    block            = added.join "\n"
    out : Vec String = Vec.new!
    | last is Some at =
      i = 0
      loop
        | i >= lines.len! =
          break
        out.push lines[i].to_string!
        | i == at = out.push block.clone!
        i += 1
      out.join "\n"
    | _               =
      first = first_code_line path $ lines.as_slice!
      i     = 0
      loop
        | i >= lines.len! =
          break
        | i == first      =
          out.push block.clone!
          out.push String.new!
        out.push lines[i].to_string!
        i += 1
      out.join "\n"

first_code_line : &Path -> &[&str] -> usize
first_code_line path lines =
  | not voltaic_driver.is_literate path = 0
  | _                                   =
    i  = 0
    at = 0
    loop
      | i >= lines.len!                    =
        break
      | lines[i].trim_end! == "```voltaic" =
        at = i + 1
        break
      i += 1
    at

appended : &Path -> &str -> &str -> String
appended path raw piece =
  | not voltaic_driver.is_literate path = format "{(raw.trim_end!)}\n\n{piece}\n"
  | _                                   =
    lines : Vec (&str) = (raw.split '\n').collect!
    inside = false
    close : Option usize = None
    i = 0
    loop
      | i >= lines.len! =
        break
      trimmed = lines[i].trim_end!
      | not inside and trimmed == "```voltaic" =
        inside = true
      | inside and trimmed == "```"            =
        inside = false
        close  = Some i
      i += 1
    | close is Some at =
      out : Vec String = Vec.new!
      k = 0
      loop
        | k >= lines.len! =
          break
        | k == at         =
          | k > 0 and not lines[k - 1].trim!.is_empty! = out.push String.new!
          out.push piece.to_string!
        out.push lines[k].to_string!
        k += 1
      out.join "\n"
    | _                = format "{(raw.trim_end!)}\n\n```voltaic\n{piece}\n```\n"

test "an emptied block goes"
  assert_eq (without_empty_blocks "a\n\n```voltaic\n\n```\n\nb\n") "a\n\nb\n"
  assert_eq (without_empty_blocks "```voltaic\nx = 1\n```\n") "```voltaic\nx = 1\n```\n"

test "imports go after the last import"
  assert_eq (with_imports (Path.new "a.vlt") "import a::b\n\nf = 1\n" $ &["import c::d".to_string!]) "import a::b\nimport c::d\n\nf = 1\n"
  assert_eq (with_imports (Path.new "a.vlt") "f = 1\n" $ &["import c::d".to_string!]) "import c::d\n\nf = 1\n"

test "a definition goes at the end of the last block"
  assert_eq (appended (Path.new "a.vlt.md") "# a\n\n```voltaic\nf = 1\n```\n" "g = 2") "# a\n\n```voltaic\nf = 1\n\ng = 2\n```\n"
  assert_eq (appended (Path.new "a.vlt") "f = 1\n" "g = 2") "f = 1\n\ng = 2\n"
```

`dropping_import` takes the name out of a file's imports from the old module, dropping the
line when it imported nothing else, and the blank line after it when nothing came before it
in its block. `repointed` points a file's import of the name from the
old module at the new one, splitting it from the other names on its line; both answer `None`
when the file has no such import.

```voltaic
dropping_import : &str -> &str -> &str -> &str -> Option String
dropping_import raw text from name =
  lines : Vec (&str) = (raw.split '\n').collect!
  out : Vec String = Vec.new!
  changed = false
  skip = false
  each = (text.split '\n').enumerate!
  loop
    Some pair = each.next! else break
    line     = pair.1
    original = (lines.get pair.0).map_or "" (l -> *l)
    | skip and original.trim!.is_empty! =
      skip = false
      ()
    | _                                 =
      skip = false
      | not (names_from line from name) =
        out.push original.to_string!
        ()
      | import_of line is Some taken    =
        changed           = true
        rest : Vec String = (taken.entries.iter!.filter (e -> entry_name e != name)).cloned!.collect!
        | not rest.is_empty! = out.push (import_line $ &Import entries: rest ...taken)
        | _                  =
          skip = (~out.last!).is_none_or (l -> l.trim!.is_empty! or l.trim_end! == "```voltaic")
        ()
  | changed = Some $ out.join "\n"
  | _       = None

repointed : &str -> &str -> &str -> &str -> &str -> Option String
repointed raw text from to name =
  lines : Vec (&str) = (raw.split '\n').collect!
  out : Vec String   = Vec.new!
  changed            = false
  each = (text.split '\n').enumerate!
  loop
    Some pair = each.next! else break
    line     = pair.1
    original = (lines.get pair.0).map_or "" (l -> *l)
    | not (names_from line from name) =
      out.push original.to_string!
      ()
    | import_of line is Some taken    =
      changed            = true
      named : Vec String = (taken.entries.iter!.filter (e -> entry_name e == name)).cloned!.collect!
      rest : Vec String  = (taken.entries.iter!.filter (e -> entry_name e != name)).cloned!.collect!
      | not rest.is_empty! = out.push (import_line $ &Import entries: rest ...taken.clone!)
      out.push (import_line $ &Import path: to.to_string! entries: named ...taken)
      ()
  | changed = Some $ out.join "\n"
  | _       = None

test "an import of the moved name follows it"
  assert_eq (repointed "import crate::a::{{f, g}}\nx = f\n" "import crate::a::{{f, g}}\nx = f\n" "crate::a" "crate::b" "f") (Some $ "import crate::a::g\nimport crate::b::f\nx = f\n".to_string!)
  assert_eq (repointed "import crate::c::f\n" "import crate::c::f\n" "crate::a" "crate::b" "f") None
  assert_eq (dropping_import "import crate::a::f\nx = f\n" "import crate::a::f\nx = f\n" "crate::a" "f") (Some $ "x = f\n".to_string!)
  assert_eq (dropping_import "import crate::a::f\n\nx = f\n" "import crate::a::f\n\nx = f\n" "crate::a" "f") (Some $ "x = f\n".to_string!)
```

`certified_move` builds the crate before and after in a scratch copy, the after side with the
edits applied and each edited file's sidecar written again, and compares the two Rust trees by
`item_set` once `use` lines are set aside and the new path reads as the old. rustc then checks
the crate after the move; if it refused the crate before the move too, the move cannot be
certified at all, and that is the refusal. The hashes are reported as `refactor rename` reports
them.

```voltaic
certified_move : &Path -> &[Edit] -> &str -> &str -> Result Certificate String
certified_move root edits old_path new_path =
  scratch = scratch_dir root
  | scratch.exists! = (std.fs.remove_dir_all $ &scratch).map_err (e -> format "error: cannot clear {(scratch.display!)}: {e}")

  name = (root.canonicalize!.ok!.and_then (p -> p.file_name!.map (n -> n.to_string_lossy!.to_string!))).unwrap_or "vlt".to_string!
  before = (scratch.join "before").join (&name)
  after  = (scratch.join "after").join (&name)
  (copy_sources root $ &before)?
  (copy_sources root $ &after)?
  it = edits.iter!
  loop
    Some edit = it.next! else break
    inside = (edit.path.strip_prefix root).map_or edit.path.clone! (p -> p.to_path_buf!)
    (std.fs.write (after.join (&inside)) (&edit.after)).map_err (e -> format "error: cannot write the scratch copy: {e}")
  again = edits.iter!
  loop
    Some edit = again.next! else break
    inside = (edit.path.strip_prefix root).map_or edit.path.clone! (p -> p.to_path_buf!)
    copied = after.join (&inside)
    | (crate.sig_command.sidecar_path $ &copied).exists! = crate.sig_command.write_sidecar $ &copied
  was  = crate_rust $ &before
  now  = crate_rust $ &after
  gate = voltaic_driver.item_set (&without_uses was.as_slice! "" "") $ &without_uses now.as_slice! new_path old_path
  | not gate.passed! =
    _cleared = (std.fs.remove_dir_all $ &scratch).ok!
    Err $ refused $ &gate.explain!
  | _                =
    baseline = rustc_verdict (&scratch.join "rust-before") $ was.as_slice!
    verdict  = rustc_verdict (&scratch.join "rust-after") $ now.as_slice!
    hashes   = moved_hashes (&before) $ &after
    _cleared = (std.fs.remove_dir_all $ &scratch).ok!
    | &baseline is Some complaint = Err $ refused $ &format "rustc refuses the crate before the move, so the move cannot be certified: {complaint}"
    | _                           =
      | &verdict is Some complaint = Err $ refused $ &format "rustc refuses the crate after the move: {complaint}"
      | _                          = Ok (Certificate
        identity: "identical-up-to"
        substitution: Some (new_path.to_string!, old_path.to_string!)
        unchanged: hashes.0
        moved: hashes.1
        removed: Vec.new!
        added: Vec.new!
        semver: "none")
```

`scratch_dir` is under the workspace's `target/voltaic/` when there is one, so a copied source
reads other crates' sidecars as it does in place, and under the system's temporary directory
otherwise. `copy_sources` copies a crate's sources and their sidecars.

```voltaic
scratch_dir : &Path -> PathBuf
scratch_dir root =
  pid = std.process.id!
  | voltaic_driver.workspace_above root is Some top = top.join (format "target/voltaic/refactor-move-{pid}")
  | _                                               = std.env.temp_dir!.join (format "voltaic-refactor-move-{pid}")

copy_sources : &Path -> &Path -> Result () String
copy_sources from to =
  ((std.fs.create_dir_all to).map_err (e -> format "error: cannot create {(to.display!)}: {e}"))?
  it = (crate.base_tree.sources_under from).into_iter!
  loop
    Some file = it.next! else break
    inside = (file.strip_prefix from).map_or file.clone! (p -> p.to_path_buf!)
    copied = to.join (&inside)
    | copied.parent! is Some dir = (std.fs.create_dir_all dir).map_err (e -> format "error: cannot create {(dir.display!)}: {e}")

    ((std.fs.copy (&file) (&copied)).map_err (e -> format "error: cannot copy {(file.display!)}: {e}"))?
    sidecar = crate.sig_command.sidecar_path $ &file
    | sidecar.exists! = (std.fs.copy (&sidecar) (crate.sig_command.sidecar_path $ &copied)).map_err (e -> format "error: cannot copy {(sidecar.display!)}: {e}")
  Ok ()
```

`crate_rust` is the Rust of every source of a crate, each keyed by its path as a `.rs` file
relative to the crate. `without_uses` joins it into one text with every `use` line left out and
one path read as another. `rustc_verdict` writes the tree and has rustc check it from its root,
`lib.rs` or `main.rs`, answering the first error when rustc refuses it. `moved_hashes` counts
the definitions whose hash held and names those whose hash moved.

```voltaic
crate_rust : &Path -> Result (Vec (String, String)) String
crate_rust root =
  out = Vec.new!
  it = (crate.base_tree.sources_under root).into_iter!
  loop
    Some file = it.next! else break
    shown  = file.display!.to_string!
    raw    = (std.fs.read_to_string $ &file).map_err (e -> format "error: cannot read {shown}: {e}")
    source = voltaic_driver.voltaic_text (&file) raw
    built  = (voltaic_driver.transpile (&file) $ &source).map_err (d -> refused $ &format "{shown} does not build: {(voltaic_diag.render (&d) true)}")
    inside = (file.strip_prefix root).map_or shown.clone! (p -> p.display!.to_string!)
    stem   = (bare $ &inside).unwrap_or inside.clone!
    out.push (format "{stem}.rs", built)
  Ok out

without_uses : &[(String, String)] -> &str -> &str -> String
without_uses files from to =
  out = String.new!
  it = files.iter!
  loop
    Some file = it.next! else break
    lines = file.1.lines!
    loop
      Some line = lines.next! else break
      trimmed = line.trim_start!
      | trimmed.starts_with "use " or trimmed.starts_with "pub use " or trimmed.starts_with "pub(crate) use " = ()
      | _                                                                                                     =
        | not from.is_empty! = out.push_str (&line.replace from to)
        | _                  = out.push_str line
        out.push '\n'
        ()
  out

rustc_verdict : &Path -> &[(String, String)] -> Result (Option String) String
rustc_verdict dir files =
  it = files.iter!
  loop
    Some file = it.next! else break
    path = dir.join (&file.0)
    | path.parent! is Some parent = (std.fs.create_dir_all parent).map_err (e -> format "error: cannot create {(parent.display!)}: {e}")

    (std.fs.write (&path) (&file.1)).map_err (e -> format "error: cannot write {(path.display!)}: {e}")
  root_file =
    | (dir.join "lib.rs").is_file! = dir.join "lib.rs"
    | _                            = dir.join "main.rs"
  | not root_file.is_file! = Ok $ Some $ "the crate has no `lib` or `main` source for rustc to start from".to_string!
  | _                      =
    | voltaic_driver.rustc_path! is Some rustc =
      out = ((((std.process.Command.new $ &rustc).args (["--edition", "2024", "--crate-type", "lib", "--crate-name", "moved", "--error-format=short", "--emit=metadata", "-o"])).arg (dir.join "moved.rmeta")).arg (&root_file)).output!.map_err (e -> format "error: cannot run rustc: {e}")
      | out.status.success! = Ok None
      | _                   =
        said   = (String.from_utf8_lossy $ &out.stderr).to_string!
        first  = ((said.lines!.find (l -> l.contains "error")).unwrap_or "rustc failed").to_string!
        prefix = format "{(dir.display!)}/"
        Ok $ Some $ first.replace prefix.as_str! ""
    | _                                        = Err $ "error: no rustc found; `refactor move` has rustc check the crate after the move".to_string!

moved_hashes : &Path -> &Path -> (usize, Vec String)
moved_hashes before after =
  was = all_hashes before
  now = all_hashes after
  unchanged = 0
  moved : Vec String = Vec.new!
  it = was.iter!
  loop
    Some one = it.next! else break
    | now.contains one =
      unchanged += 1
    | _                = moved.push one.0.clone!
  (unchanged, moved)

all_hashes : &Path -> Vec (String, String)
all_hashes root =
  files = crate.base_tree.sources_under root
  | (voltaic_driver.hash_files $ files.as_slice!) is Ok hashed =
    out = Vec.new!
    it = hashed.iter!
    loop
      Some pair = it.next! else break
      out.extend (pair.1.iter!.map (h -> (h.name.clone!, h.hash.clone!)))
    out
  | _                                                          = Vec.new!

test "use lines are set aside and the new path reads as the old"
  files = vec ("a.rs".to_string!, "use crate::b::f;\nfn g() {{ crate::b::f() }}\n".to_string!)
  assert_eq (without_uses files.as_slice! "crate::b::f" "crate::a::f") "fn g() {{ crate::a::f() }}\n"
```
