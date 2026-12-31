# Content hashes of definitions

`voltaic hash` gives every definition a hash of what it means, not of how it is
written: comments, layout, the names of locals and the spelling of imports do not
change it, and a change to anything it depends on does. [doc 112, Content Hashes](<../../../docs/112 - 114 - Content Hashes.md>) is the design and
states exactly what the hash covers.

A `DefinitionHash` is a definition's name and hash. A `Normalised` definition is its
canonical text with the names and methods it refers to. A `Unit` is one file's
definitions under its module path.

```voltaic
import voltaic_ast.{ClassMember, ImportDecl, Span}
import voltaic_lexer.TriviaKind

import crate.alpha.{Scope, bind_pattern, walk_block, walk_expr, walk_fn}

pub HASH_TAG : &str = "vh1"

@derive Debug Clone PartialEq Eq
pub data DefinitionHash
  pub name String
  pub hash String

@derive Debug Clone PartialEq Eq
pub data Normalised
  pub name String
  pub text String
  refers   (Vec String)
  methods  (Vec String)
  short    (Option String)

@derive Debug Clone PartialEq Eq
data Unit
  home        String
  definitions (Vec Normalised)
```

`hash_files` hashes each path together with the files of its compilation unit, since a
definition's hash covers the definitions it refers to in sibling files. A unit is
hashed once however many of its files were asked for. `hash_source` hashes one file's
text alone.

```voltaic
pub hash_file : &Path -> Result (Vec DefinitionHash) String
hash_file path =
  found = hash_files $ &[path.to_path_buf!]
  Ok $ found.into_iter!.next!.map_or Vec.new! (pair -> pair.1)

pub hash_files : &[PathBuf] -> Result (Vec (PathBuf, Vec DefinitionHash)) String
hash_files paths =
  done : Vec (Vec PathBuf, Vec (Vec DefinitionHash)) = Vec.new!
  mut out = Vec.new!
  it = paths.iter!
  loop
    Some path = it.next! else break
    members = unit_of path
    | not done.iter!.any (d -> d.0 == members) =
      units = units_of $ members.as_slice!
      done.push (members.clone!, hashed $ units.as_slice!)

    | done.iter!.find (d -> d.0 == members) is Some unit and unit.0.iter!.position (m -> same_file m path) is Some at = out.push (path.clone!, unit.1[at].clone!)
  Ok out

units_of : &[PathBuf] -> Result (Vec Unit) String
units_of members =
  units : Vec Unit = Vec.new!
  it = members.iter!
  loop
    Some member = it.next! else break
    shown = member.display!.to_string!
    raw   = (std.fs.read_to_string member).map_err (e -> format "error: cannot read {shown}: {e}")
    text  = crate.literate.voltaic_text member raw
    found = (~remembered member $ text.as_str!).map_err (e -> format "error: {shown} does not parse: {e}")
    units.push (Unit home: (module_of member) definitions: found)
  Ok units

pub hash_source : &Path -> &str -> Result (Vec DefinitionHash) String
hash_source path text =
  found = normalise_at path text
  units = vec (Unit home: (module_of path) definitions: found)
  Ok $ (hashed $ units.as_slice!).into_iter!.next!.unwrap_or_default!
```

The hashes are stored beside the source. `hash_sidecar_text` prints them, one per line.

```voltaic
pub hash_sidecar_path : &Path -> PathBuf
hash_sidecar_path input =
  mut shown = input.as_os_str!.to_os_string!
  shown.push ".hash"
  PathBuf.from shown

pub hash_sidecar_text : &[DefinitionHash] -> String
hash_sidecar_text hashes =
  out = String.new!
  it = hashes.iter!
  loop
    Some one = it.next! else break
    shown = escaped $ one.name.as_str!
    out.push_str shown.as_str!
    out.push '\t'
    out.push_str one.hash.as_str!
    out.push '\n'
  out

escaped : &str -> String
escaped name =
  slashes = name.replace "\\" "\\\\"
  tabs    = slashes.replace "\t" "\\t"
  tabs.replace "\n" "\\n"
```

`remembered` is `normalise_at` remembered for the rest of the process, keyed on the file and
its text, so that writing the interface file of every source of a crate in one run
normalises each source once rather than once per file of its unit.

```voltaic
remembered : &Path -> &str -> Result (Vec Normalised) String
remembered member text =
  key = member.to_path_buf!
  hit = NORMALISED.with (cell -> (cell.borrow!.iter!.find (row -> row.0 == key and row.1 == text)).map (row -> row.2.clone!))
  | hit is Some found = Ok found
  | _                 =
    found = normalise_at member text
    NORMALISED.with (cell -> cell.borrow_mut!.push (key, text.to_string!, found.clone!))
    Ok found

rust """
  thread_local! {{
      /// The normalised definitions of every file hashed so far, with the text they were read from.
      static NORMALISED: std::cell::RefCell<Vec<(std::path::PathBuf, String, Vec<Normalised>)>> = const {{ std::cell::RefCell::new(Vec::new()) }};
  }}
"""
```

`unit_of` lists the files hashed together with a path, and `module_of` gives a file's
module name.

```voltaic
same_file : &Path -> &Path -> bool
same_file left right =
  | left == right = true
  | _             =
    | left.canonicalize! is Ok a =
      | right.canonicalize! is Ok b = a == b
      | _                           = false
    | _                          = false

unit_of : &Path -> Vec PathBuf
unit_of path =
  alone = vec $ path.to_path_buf!
  | path.parent! is Some dir =
    | not dir.file_name!.is_some_and (n -> n == "vlt") = alone
    | _                                                =
      | std.fs.read_dir dir is Ok entries =
        found : Vec PathBuf = Vec.new!
        it = entries.flatten!
        loop
          Some entry = it.next! else break
          member = entry.path!
          | member.is_file! and (member.extension!.is_some_and (x -> x == "vlt") or crate.literate.is_literate (&member)) = found.push member
        found.sort!
        | not found.iter!.any (m -> same_file m path) = found.push path.to_path_buf!
        found
      | _                                 = alone
  | _                        = alone

module_of : &Path -> String
module_of path =
  stem = (crate.literate.source_stem path).unwrap_or_default!
  | stem == "lib" or stem == "main" or stem.is_empty! = "crate".to_string!
  | _                                                 = format "crate::{stem}"
```

`normalise_at` produces a file's normalised definitions: blank the comments, parse,
format, parse the formatted text, and resolve bare names against the crate when a path
is given. Formatting first is what removes layout from the hash.

```voltaic
pub normalise : &str -> Result (Vec Normalised) String
normalise text = normalise_at (Path.new "") text

pub normalise_at : &Path -> &str -> Result (Vec Normalised) String
normalise_at path text =
  blanked   = blank_comments text
  first     = (voltaic_parser.parse_source $ blanked.as_str!).map_err (e -> format "{e | ?}")
  formatted = voltaic_fmt.format (&first) blanked.as_str!
  canonical = formatted
  program =
    | (voltaic_parser.parse_source $ canonical.as_str!) is Ok reparsed = reparsed
    | _                                                                = first.clone!
  | not path.as_os_str!.is_empty! = crate.names.resolve_names_in (&mut program) path canonical.as_str!
  Ok $ definitions_of $ &program
```

`definitions_of` normalises each item that defines a name. It clones the item, runs
[`alpha`](alpha.vlt.md) over the clone with the file's imports, prints the clone's
debug form and cleans it with `rendered`. The scope's free names and methods become the
definition's references.

```voltaic
pub(crate) hash_program : &Program -> Vec DefinitionHash
hash_program program =
  units = vec (Unit home: "crate".to_string! definitions: (definitions_of program))
  (hashed $ units.as_slice!).into_iter!.next!.unwrap_or_default!

definitions_of : &Program -> Vec Normalised
definitions_of program =
  imports = imported $ &program.items
  out : Vec Normalised = Vec.new!
  holder : Option String = None
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | holder_of item is Some named =
      holder = Some named

    | (definition_name item $ holder.as_deref!) is Some name =
      mut held  = item.clone!
      mut scope = Scope.seeded $ imports.clone!
      walk_item (&mut scope) $ &mut held
      shown = format "{held | ?}"
      out.push (Normalised
        name: unique_name out.as_slice! name
        text: rendered $ shown.as_str!
        refers: scope.free
        methods: scope.methods
        short: member_name item)
  out
```

`definition_spans` names the same definitions, in the same order and by the same names, with
the span each covers in the text as written. `voltaic diff --semantic` reads it to tell a
definition whose text changed from one that did not, and `voltaic refactor reorder` to cut
definitions out ([doc 143 §4](<../../../docs/143 - The Workspace and the Freeze.md#4-534--voltaic-refactor-and-voltaic-diff---semantic>)).

```voltaic
pub definition_spans : &str -> Result (Vec (String, Span)) String
definition_spans text =
  program = (voltaic_parser.parse_source text).map_err (e -> format "{e | ?}")
  out : Vec (String, Span) = Vec.new!
  holder : Option String = None
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | holder_of item is Some named =
      holder = Some named

    | (definition_name item $ holder.as_deref!) is Some name =
      taken : Vec String = (out.iter!.map (pair -> pair.0.clone!)).collect!
      out.push (unique_among taken.as_slice! name, item.span!)
  Ok out

unique_among : &[String] -> String -> String
unique_among taken name = 'done
  | not taken.contains (&name) = name
  | _                          =
    nth = 2
    loop
      candidate = format "{name} #{nth}"
      | not taken.contains (&candidate) =
        break 'done candidate
      nth += 1
```

How a definition is named: a member by its owner and its own name, a repeated name with
a suffix. `published_names` lists, named that way, the definitions another file can reach:
the ones whose hashes an interface file publishes.

```voltaic
unique_name : &[Normalised] -> String -> String
unique_name taken name = 'done
  | not taken.iter!.any (n -> n.name == name) = name
  | _                                         =
    nth = 2
    loop
      candidate = format "{name} #{nth}"
      | not taken.iter!.any (n -> n.name == candidate) =
        break 'done candidate
      nth += 1

holder_of : &Item -> Option String
holder_of (Item.Data d) = Some $ d.name.text.clone!
holder_of (Item.Errors e) = Some $ e.name.text.clone!
holder_of _ = None

definition_name : &Item -> Option (&str) -> Option String
definition_name item holder =
  | item is Item.Fn f and f.member and f.owner.is_none! and holder.is_some! =
    held = holder.unwrap_or_default!
    Some $ format "{held}::{f.name.text}"
  | item is Item.Fn f                                                       = Some $ owned (&f.owner) $ f.name.text.as_str!
  | item is Item.Data d                                                     = Some $ d.name.text.clone!
  | item is Item.Type a                                                     = Some $ owned (&a.owner) $ a.name.text.as_str!
  | item is Item.Class c                                                    = Some $ c.name.text.clone!
  | item is Item.Instance i                                                 =
    target = i.target.rust_text!
    | &i.r#class is Some head =
      named = head.rust_text!
      Some $ format "instance {named} {target}"
    | _                       = Some $ format "instance {target}"
  | item is Item.Errors e                                                   = Some $ e.name.text.clone!
  | item is Item.Test t                                                     = Some $ format "test {t.description}"
  | item is Item.Const c                                                    = Some $ owned (&c.owner) $ c.name.text.as_str!
  | item is Item.PatternSynonym p                                           = Some $ format "pattern {p.name.text}"
  | item is Item.OperatorDecl o                                             = Some $ format "operator {o.spelling.text}"
  | item is Item.UnitDecl u                                                 = Some $ format "unit {u.name.text}"
  | item is Item.Extern e                                                   = Some $ format "extern {e.abi}"
  | _                                                                       = None

pub(crate) published_names : &Program -> Vec String
published_names program =
  found : Vec String     = Vec.new!
  holder : Option String = None
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | holder_of item is Some named =
      holder = Some named

    | visible_elsewhere item and (definition_name item $ holder.as_deref!) is Some name = found.push name
  found

visible_elsewhere : &Item -> bool
visible_elsewhere (Item.Fn f) = f.visibility != Visibility.Private
visible_elsewhere (Item.Data d) = d.visibility != Visibility.Private
visible_elsewhere (Item.Type a) = a.visibility != Visibility.Private
visible_elsewhere (Item.Class c) = c.visibility != Visibility.Private
visible_elsewhere (Item.Const c) = c.visibility != Visibility.Private
visible_elsewhere (Item.Errors e) = e.visibility != Visibility.Private
visible_elsewhere _ = false

owned : &Option Ident -> &str -> String
owned (Some held) name = format "{held.text}::{name}"
owned _ name           = name.to_string!

member_name : &Item -> Option String
member_name item =
  | item is Item.Fn f =
    | f.owner.is_some! or f.member = Some $ f.name.text.clone!
    | _                            = None
  | _                 = None
```

`walk_item` applies the alpha walk to each kind of item.

```voltaic
walk_item : &mut Scope -> &mut Item -> ()
walk_item scope item =
  | item is Item.Fn f             = walk_fn scope f
  | item is Item.Test t           = walk_block scope (&mut t.body)
  | item is Item.Const c          = walk_expr scope (&mut c.value)
  | item is Item.Class c          = walk_members scope $ &mut c.members
  | item is Item.Instance i       = walk_members scope $ &mut i.members
  | item is Item.PatternSynonym p = bind_pattern scope (&mut p.body) false
  | item is Item.Data d           =
    | &mut d.refinement is Some refined = walk_expr scope (&mut refined.predicate)
    ()
  | _                             = ()

walk_members : &mut Scope -> &mut [ClassMember] -> ()
walk_members scope members =
  it = members.iter_mut!
  loop
    Some member = it.next! else break
    | member is ClassMember.Method f                          = walk_fn scope f
    | member is ClassMember.AssocConst { value = Some v, .. } = walk_expr scope v
    | _                                                       = ()
```

`imported` maps each imported name to its full path.

```voltaic
imported : &[Item] -> BTreeMap String String
imported items =
  mut found : BTreeMap String String = BTreeMap.new!
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl = import_names decl $ found
  found

import_names : &ImportDecl -> &mut BTreeMap String String -> ()
import_names decl found =
  path = decl.path.trim!
  | &decl.alias is Some alias =
    found.insert alias.text.clone! path.to_string!
    ()
  | _                         =
    prefix =
      | path.find '{' is Some open = (path[0..open].trim_end_matches "::").to_string!
      | _                          = String.new!
    inner =
      | path.find '{' is Some open = (path[open + 1..path.len!].trim_end_matches '}').to_string!
      | _                          = path.to_string!
    | inner.contains '{' = ()
    | _                  =
      it = inner.split ','
      loop
        Some raw = it.next! else break
        piece = raw.trim!
        | piece.is_empty! or piece.ends_with '*' = ()
        | _                                      =
          split = piece.split_once " as "
          named =
            | split is Some pair = pair.0.trim!
            | _                  = piece
          | prefix.is_empty! and named == "self" = ()
          | _                                    =
            full =
              | prefix.is_empty! = named.to_string!
              | named == "self"  = prefix.clone!
              | _                = format "{prefix}::{named}"
            short =
              | split is Some pair = pair.1.trim!.to_string!
              | _                  = ((full.rsplit "::").next!.unwrap_or "").to_string!
            | short != "_" and not short.is_empty! = found.insert short full
      ()
    ()
```

The text clean-ups. `blank_comments` overwrites comments with spaces before parsing.
`rendered` removes from the printed tree what must not count: spans, empty trivia and
fields at their defaults.

```voltaic
blank_comments : &str -> String
blank_comments source =
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    bytes = source.as_bytes!.to_vec!
    it = tokens.iter!
    loop
      Some token = it.next! else break
      it1 = token.leading.iter!.chain token.trailing.iter!
      loop
        Some trivium = it1.next! else break
        | is_comment $ &trivium.kind = blank (&mut bytes) trivium.span
    | String.from_utf8 bytes is Ok blanked =
      out = String.new!
      it2 = (source.split_inclusive '\n').zip (blanked.split_inclusive '\n')
      loop
        Some pair = it2.next! else break
        | pair.1.trim!.is_empty! and not pair.0.trim!.is_empty! = ()
        | _                                                     = out.push_str pair.1
      out
    | _                                    = source.to_string!
  | _                                                                                                  = source.to_string!

is_comment : &TriviaKind -> bool
is_comment (TriviaKind.LineComment or TriviaKind.DocComment or TriviaKind.InnerDocComment or TriviaKind.FencedComment) = true
is_comment _ = false

blank : &mut [u8] -> Span -> ()
blank bytes span =
  end = span.1.min $ bytes.len!
  at  = span.0
  loop
    | not (at < end)     =
      break
    | bytes[at] != b'\n' =
      bytes[at] = b' '
    at += 1

rendered : &str -> String
rendered shown =
  spanless  = scrubbed shown
  blankless = without_blank_trivia $ spanless.as_str!
  without_defaults $ blankless.as_str!

DEFAULTS : &[&str] = &["None", "false", "[]", "_"]

without_defaults : &str -> String
without_defaults shown =
  chars : Vec char = shown.chars!.collect!
  out = String.new!
  at = 0
  loop
    | not (at < chars.len!) =
      break
    c = chars[at]
    | c == '"' or c == '\'' =
      at = quoted chars.as_slice! at c $ out
      ()
    | _                     =
      spaced = at + 1 < chars.len! and chars[at + 1] == ' '
      | c == ',' and spaced and default_field chars.as_slice! (at + 2) is Some end                                            =
        at = end
        ()
      | c == '{' and spaced and default_field chars.as_slice! (at + 2) is Some end and end < chars.len! and chars[end] == ',' =
        out.push '{'
        at = end + 1
        ()
      | _                                                                                                                     =
        out.push c
        at += 1
  out

default_field : &[char] -> usize -> Option usize
default_field chars start =
  at = start
  loop
    | not (at < chars.len! and (chars[at].is_ascii_lowercase! or chars[at].is_ascii_digit! or chars[at] == '_')) =
      break
    at += 1
  | at == start or not (at + 1 < chars.len! and chars[at] == ':' and chars[at + 1] == ' ') = None
  | _                                                                                      =
    at += 2
    rest : String = chars[at..chars.len!.min (at + 5)].iter!.collect!
    value         = DEFAULTS.iter!.find (d -> rest.starts_with (*d))
    end           = at + value.len!
    closes        = end < chars.len! and chars[end] == ','
    ends          = end + 1 < chars.len! and chars[end] == ' ' and chars[end + 1] == '}'
    | closes or ends = Some end
    | _              = None

BLANK_KIND : &str = "kind: BlankLines, text: "
TRIVIUM_OPEN : usize = 9

without_blank_trivia : &str -> String
without_blank_trivia shown =
  text = shown.to_string!
  loop
    Some kind = text.find BLANK_KIND else break
    | kind < TRIVIUM_OPEN or not text[kind - TRIVIUM_OPEN..kind].starts_with "Trivia" =
      break
    at = kind - TRIVIUM_OPEN
    chars : Vec char = text[kind + BLANK_KIND.len!..text.len!].chars!.collect!
    mut ignored = String.new!
    _skipped = quoted chars.as_slice! 0 '"' $ &mut ignored
    after_text = kind + BLANK_KIND.len! + ignored.len!
    Some close = text[after_text..text.len!].find '}' else break
    mut start = at
    mut end   = after_text + close + 1
    | text[end..text.len!].starts_with ", "                                     =
      end += 2
      text.replace_range (start..end) ""
    | text[0..start].ends_with ", "                                             =
      start -= 2
      text.replace_range (start..end) ""
    | text[0..start].ends_with "Some(" and text[end..text.len!].starts_with ")" =
      start -= 5
      end += 1
      text.replace_range (start..end) "None"
    | _                                                                         = text.replace_range (start..end) ""
  text

scrubbed : &str -> String
scrubbed shown =
  chars : Vec char = shown.chars!.collect!
  out = String.new!
  at = 0
  loop
    | not (at < chars.len!) =
      break
    c = chars[at]
    | c == '"'                                            =
      at = quoted chars.as_slice! at '"' $ out
      ()
    | c == '\''                                           =
      at = quoted chars.as_slice! at '\'' $ out
      ()
    | c == '(' and span_at chars.as_slice! at is Some end =
      out.push '_'
      at = end
      ()
    | _                                                   =
      out.push c
      at += 1
  out

quoted : &[char] -> usize -> char -> &mut String -> usize
quoted chars start close out = 'done
  out.push chars[start]
  at = start + 1
  loop
    | not (at < chars.len!) =
      break 'done at
    c = chars[at]
    out.push c
    at += 1
    | c == '\\' and at < chars.len! =
      out.push chars[at]
      at += 1
      ()
    | c == close                    =
      break 'done at

span_at : &[char] -> usize -> Option usize
span_at chars start =
  at    = start + 1
  first = digits chars at
  | first == at = None
  | _           =
    at = first
    | not (at + 1 < chars.len! and chars[at] == ',' and chars[at + 1] == ' ') = None
    | _                                                                       =
      at += 2
      second = digits chars at
      | second == at or not (second < chars.len! and chars[second] == ')') = None
      | _                                                                  = Some $ second + 1

digits : &[char] -> usize -> usize
digits chars start = 'done
  at = start
  loop
    | not (at < chars.len! and chars[at].is_ascii_digit!) =
      break 'done at
    at += 1
```

`hashed` builds a graph with a node per definition and an edge per reference that
resolves, and computes which nodes reach which. `hash_of` hashes a node together with
every node that it reaches and that reaches it, so mutually recursive definitions get
one hash for the group; each member contributes its name, its text and the hashes of
what it refers to outside the group.

```voltaic
hashed : &[Unit] -> Vec (Vec DefinitionHash)
hashed units =
  nodes : Vec (usize, usize) = Vec.new!
  it = units.iter!.enumerate!
  loop
    Some pair = it.next! else break
    it1 = 0..pair.1.definitions.len!
    loop
      Some at = it1.next! else break
      nodes.push (pair.0, at)
  index = index_of units $ nodes.as_slice!
  edges = (nodes.iter!.map (n -> edges_of units index $ *n)).collect! : Vec (Vec usize)
  reach = ((0..nodes.len!).map (n -> reachable edges.as_slice! n)).collect! : Vec (Vec bool)
  mut done : Vec (Option String) = ((0..nodes.len!).map (_ -> None)).collect!
  mut out : Vec (Vec DefinitionHash) = ((0..units.len!).map (_ -> Vec.new!)).collect!
  it = nodes.iter!.enumerate!
  loop
    Some pair = it.next! else break
    hash = hash_of units nodes.as_slice! edges.as_slice! reach.as_slice! done pair.0
    out[pair.1.0].push (DefinitionHash name: units[pair.1.0].definitions[pair.1.1].name.clone! hash: hash)
  out

definition_at : &[Unit] -> (usize, usize) -> &Normalised
definition_at units node = &units[node.0].definitions[node.1]

@derive Debug Clone Default PartialEq Eq
data Index
  local     (BTreeMap (usize, String) usize)
  qualified (BTreeMap String usize)
  members   (BTreeMap String (Vec usize))

index_of : &[Unit] -> &[(usize, usize)] -> Index
index_of units nodes =
  mut index = Index.default!
  it = nodes.iter!.enumerate!
  loop
    Some pair = it.next! else break
    named = (definition_at units $ *pair.1).name.clone!
    home  = units[pair.1.0].home.clone!
    index.qualified.insert (format "{home}::{named}") pair.0
    index.local.insert (pair.1.0, named) pair.0
    | (definition_at units $ *pair.1).short.clone! is Some short = (index.members.entry short).or_default!.push pair.0
  index

edges_of : &[Unit] -> &Index -> (usize, usize) -> Vec usize
edges_of units index node =
  own   = definition_at units node
  found = Vec.new!
  it = own.refers.iter!
  loop
    Some written = it.next! else break
    bare = (written.strip_prefix "self::").unwrap_or written.as_str!
    | index.local.get (&(node.0, bare.to_string!)) is Some at = found.push (*at)
    | index.qualified.get written is Some at                  = found.push (*at)
  it = own.methods.iter!
  loop
    Some called = it.next! else break
    | index.members.get called is Some all = found.extend (all.iter!.copied!)
  found.sort!
  found.dedup!
  found

reachable : &[Vec usize] -> usize -> Vec bool
reachable edges start =
  seen : Vec bool = ((0..edges.len!).map (_ -> false)).collect!
  pending         = vec start
  loop
    Some at = pending.pop! else break
    it = edges[at].iter!
    loop
      Some next = it.next! else break
      | not seen[*next] =
        seen[*next] = true
        pending.push (*next)
  seen

hash_of : &[Unit] -> &[(usize, usize)] -> &[Vec usize] -> &[Vec bool] -> &mut Vec (Option String) -> usize -> String
hash_of units nodes edges reach done at =
  | &done[at] is Some known = known.clone!
  | _                       =
    group = ((0..nodes.len!).filter (n -> *n == at or reach[at][*n] and reach[*n][at])).collect! : Vec usize
    group.sort_by_key (n -> (definition_at units nodes[*n]).name.clone!)
    hasher = blake3.Hasher.new!
    field (&mut hasher) HASH_TAG
    it = group.iter!
    loop
      Some member = it.next! else break
      own = definition_at units nodes[*member]
      field (&mut hasher) $ own.name.as_str!
      field (&mut hasher) $ own.text.as_str!
      mut outside : Vec (String, String) = Vec.new!
      it1 = edges[*member].iter!
      loop
        Some dep = it1.next! else break
        | group.contains dep = ()
        | _                  =
          dep_hash = hash_of units nodes edges reach done $ *dep
          outside.push ((definition_at units nodes[*dep]).name.clone!, dep_hash)
      outside.sort!
      outside.dedup!
      it1 = outside.iter!
      loop
        Some pair = it1.next! else break
        field (&mut hasher) $ pair.0.as_str!
        field (&mut hasher) $ pair.1.as_str!
    digest = hasher.finalize!
    it = group.iter!
    loop
      Some member = it.next! else break
      named = (definition_at units nodes[*member]).name.clone!
      shown =
        | group.len! == 1 = format "{HASH_TAG}:{digest}"
        | _               =
          mut single = blake3.Hasher.new!
          field (&mut single) HASH_TAG
          single.update digest.as_bytes!
          field (&mut single) $ named.as_str!
          finished = single.finalize!
          format "{HASH_TAG}:{finished}"
      done[*member] = Some shown
    done[at].clone!.unwrap_or_default!
```

`field` feeds one length-prefixed string to the hasher.

```voltaic
field : &mut blake3.Hasher -> &str -> ()
field hasher text =
  length = .unwrap_or u64.MAX $ u64.try_from $ text.len!
  hasher.update (&length.to_le_bytes!)
  hasher.update text.as_bytes!

pub(crate) item_text : &Item -> String
item_text item =
  held  = item.clone!
  scope = Scope.seeded $ BTreeMap.new!
  walk_item (&mut scope) $ &mut held
  rendered $ (format "{held | ?}").as_str!
```
