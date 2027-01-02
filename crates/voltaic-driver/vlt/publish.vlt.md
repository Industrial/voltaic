# Templates across files

A function over a class with a type-constructor parameter is a template: it is copied
at each instantiation and never emitted itself, so a file that imports one needs its
source, not its signature. This module publishes templates in the sidecar and brings
them into the importing program. [doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) is the design.

`Imported` is what one program gains: the items to add, the imported names that are
erased from the Rust, any refusals, and the text of it all for the cache key.

```voltaic
@!voltaic::propagate

import voltaic_ast::{Span, TriviaKind}

import crate::literate::voltaic_text

@derive Debug Clone
pub data Imported
  pub items   (Vec Item)
  pub erased  (Vec String)
  pub refused (Vec Unresolved)
  pub text    String
```

`published_source` returns the source text of every item a file publishes, each with
the attributes written above it. A file with no class over a type constructor
publishes nothing.

```voltaic
pub published_source : &Program -> &str -> String
published_source program source =
  kinded = crate::lowering::kinded_classes program
  | kinded.is_empty () =
    return String::new ()
  mut out = String::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | published item $ kinded.as_slice () =
      mut it1 = (voltaic_ast::leading item).into_iter ()
      loop
        Some t = it1.next () else break
        | t.kind == TriviaKind::Attribute && t.span.1 <= item.span ().0 =
          out.push_str (slice source t.span)
          out.push '\n'
      out.push_str (slice source $ item.span ())
      out.push_str "\n\n"
  out
```

`sidecar_text` appends that source to a rendered sidecar, one `|`-prefixed line per
line of source, followed by a record of the names the templates use from outside
themselves.

```voltaic
pub sidecar_text : String -> &Path -> String
sidecar_text rendered input =
  Ok raw = std::fs::read_to_string input else return rendered
  read = voltaic_text input raw
  Ok parsed = voltaic_parser::parse_source $ &read else return rendered
  (program, source) = crate::prelude::extended parsed read
  text = published_source (&program) $ &source
  | text.is_empty () =
    return rendered
  mut out = rendered
  mut it = text.trim_end ().lines ()
  loop
    Some line = it.next () else break
    out.push '|'
    | !line.is_empty () =
      out.push ' '
      out.push_str line
    out.push '\n'
  kinded    = crate::lowering::kinded_classes $ &program
  templates = templates_of (&program) $ kinded.as_slice ()
  mut it1 = (escapes (&program) (kinded.as_slice ()) $ templates.as_slice ()).into_iter ()
  loop
    Some pair = it1.next () else break
    out.push_str (&format! \-> "|! {pair.0} names {pair.1}\n")
  out
```

`read_published` is the reverse: it reads the source and those names out of a sidecar.

```voltaic
read_published : &str -> (String, Vec (String, String))
read_published text =
  mut source  = String::new ()
  mut escaped = Vec::new ()
  mut it = text.lines ()
  loop
    Some line = it.next () else break
    | line.strip_prefix "|! " is Some record =
      mut words = record.split_whitespace ()
      template  = words.next ().unwrap_or ""
      verb      = words.next ().unwrap_or ""
      name      = words.next ().unwrap_or ""
      | verb == "names" && !name.is_empty () = escaped.push (template.to_string (), name.to_string ())
      continue

    | line == "|" =
      source.push '\n'
      continue
    Some kept = line.strip_prefix "| " else continue
    source.push_str kept
    source.push '\n'
  (source, escaped)

published : &Item -> &[String] -> bool
published item kinded =
  | item is Item::Fn f                        = f.visibility != Visibility::Private && crate::lowering::erased item kinded
  | item is Item::Class _ or Item::Instance _ = crate::lowering::erased item kinded
  | _                                         = false

slice : &str -> Span -> &str
slice source at =
  end   = at.1.min (source.len ())
  start = at.0.min end
  text  = source[start..end].trim_end ()
  | text.find "\n#[" is Some cut = text[0..cut].trim_end ()
  | text.find "\n#[" is None     = text
```

`import_templates` follows each import to the file that declares it, a sibling for
`crate::` paths and an upstream workspace crate otherwise, and collects the published
items the import reaches.

```voltaic
pub import_templates : &Program -> &Path -> Imported
import_templates program from =
  mut found = Imported {
    items = Vec::new (),
    erased = Vec::new (),
    refused = Vec::new (),
    text = String::new (),
  }
  root          = crate_root from
  workspace     = crate::resolve::workspace_above from
  mut offset    = end_of program
  own_kinded    = crate::lowering::kinded_classes program
  own_instances = crate::lowering::declared_instances program
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Import decl = item else continue
    reached =
      | decl.path.starts_with "crate::" = root.as_ref ().and_then (\at -> sibling_home at $ &decl.path)
      | _                               = workspace.as_ref ().and_then (\at -> upstream_home at $ &decl.path)
    Some found_home = reached else continue
    source = found_home.source
    home   = found_home.program
    kinded = crate::lowering::kinded_classes $ &home
    | kinded.is_empty () =
      continue
    templates           = templates_of (&home) $ kinded.as_slice ()
    wanted : Vec String = (found_home.names.iter ().filter (\n -> templates.contains n || kinded.contains n)).cloned ().collect ()
    | wanted.is_empty ()                                                         =
      continue
    | found_home.escaped.iter ().find (\e -> wanted.contains (&e.0)) is Some bad =
      found.refused.push (Unresolved {
        name = bad.0.clone (),
        shown = format! \-> "`{bad.0}` is a template in `{(home_path $ &decl.path)}`, and it names `{bad.1}`, which is defined beside it and not published with it, so its copy here could call a different `{bad.1}` or none",
        span = decl.span,
        code = Code::TemplateEscape,
        related = Vec::new (),
      })
      continue
    mut text = String::new ()
    mut it1 = home.items.iter ()
    loop
      Some one = it1.next () else break
      | !published one (kinded.as_slice ()) =
        continue

      | one is Item::Class c && own_kinded.contains (&c.name.text) =
        continue

      | one is Item::Instance i && i.r#class.as_ref ().is_some_and (\named -> own_instances.iter ().any (\d -> d.0 == named.head.text && d.1 == i.target.head.text)) =
        continue
      mut it2 = (voltaic_ast::leading one).into_iter ()
      loop
        Some t = it2.next () else break
        | t.kind == TriviaKind::Attribute && t.span.1 <= one.span ().0 =
          text.push_str (slice (&source) t.span)
          text.push '\n'
      whole = one.span ()
      text.push_str (slice (&source) whole)
      text.push_str "\n\n"
    blank  = "\n".repeat offset
    padded = format! \-> "{blank}{text}"
    Ok parsed = voltaic_parser::parse_source $ &padded else continue
    offset := padded.len () + 1
    found.text.push_str (&text)
    found.erased.extend (wanted.iter ().cloned ())
    found.items.extend parsed.items
  | crate::prelude::wanted program && !crate::prelude::claimed_among (found.items.as_slice ()) =
    text   = crate::prelude::source_for program
    blank  = "\n".repeat offset
    padded = format! \-> "{blank}{text}"
    | (voltaic_parser::parse_source $ &padded) is Ok parsed =
      found.text.push_str (&text)
      found.items.extend parsed.items
  found
```

`inject` adds the imported items to the program and removes the erased names from each
import, dropping an import that is left empty.

```voltaic
pub inject : &mut Program -> &Path -> Vec Unresolved
inject program from =
  imported = import_templates program from
  | imported.items.is_empty () =
    return imported.refused
  items = std::mem::take $ &mut program.items
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    | item is Item::Import decl =
      | pruned decl (imported.erased.as_slice ()) is Some kept = program.items.push (Item::Import kept)
    | item is other             = program.items.push other
  program.items.extend imported.items
  imported.refused

pruned : ImportDecl -> &[String] -> Option ImportDecl
pruned decl erased =
  path = decl.path.clone ()
  Some split = path.rsplit_once "::" else return Some decl
  names             = names_in split.1
  kept : Vec String = (names.iter ().filter (\n -> !erased.contains n)).cloned ().collect ()
  | kept.len () == names.len () =
    return Some decl

  | kept.is_empty () =
    return None
  mut changed = decl
  changed.path :=
    | kept.len () == 1 = format! \-> "{split.0}::{kept[0]}"
    | _                = format! \-> "{split.0}::{{{(.join ", " kept)}}}"
  Some changed
```

Where a path's home is: `sibling_home` inside the crate, `upstream_home` in another
workspace crate.

```voltaic
names_in : &str -> Vec String
names_in tail =
  trimmed = tail.trim ()
  inner   = ((trimmed.strip_prefix '{').and_then (\t -> t.strip_suffix '}')).unwrap_or trimmed
  (((inner.split ',').map (\n -> n.trim ().to_string ())).filter (\n -> !n.is_empty ())).collect ()

data Home
  source  String
  program Program
  names   (Vec String)
  escaped (Vec (String, String))

sibling_home : &Path -> &str -> Option Home
sibling_home root path =
  target = (sibling root path)?
  Ok raw = std::fs::read_to_string $ &target.0 else return None
  read = voltaic_text (&target.0) raw
  Ok parsed = voltaic_parser::parse_source $ &read else return None
  (program, source) = crate::prelude::extended parsed read
  kinded            = crate::lowering::kinded_classes $ &program
  templates         = templates_of (&program) $ kinded.as_slice ()
  escaped           = escapes (&program) (kinded.as_slice ()) $ templates.as_slice ()
  Some (Home {
    source,
    program,
    names = target.1,
    escaped,
  })

upstream_home : &Path -> &str -> Option Home
upstream_home workspace path =
  named    = (crate::resolve::crate_of path)?
  split    = (path.split_once "::")?
  inner    = (split.1.rsplit_once "::")?
  mut file = ((workspace.join "crates").join named).join "vlt"
  mut it = inner.0.split "::"
  loop
    Some segment = it.next () else break
    file := file.join segment
  literate = file.with_extension "vlt.md.sig"
  file.set_extension "vlt.sig"
  | !file.is_file () = file := literate
  Ok text = std::fs::read_to_string $ &file else return None
  read = read_published $ &text
  | read.0.trim ().is_empty () =
    return None
  Ok program = voltaic_parser::parse_source $ &read.0 else return None
  Some (Home {
    source = read.0,
    program,
    names = names_in inner.1,
    escaped = read.1,
  })

sibling : &Path -> &str -> Option (PathBuf, Vec String)
sibling root path =
  rest     = path.strip_prefix "crate::"
  split    = (rest.rsplit_once "::")?
  mut file = root.to_path_buf ()
  mut it = split.0.split "::"
  loop
    Some segment = it.next () else break
    file := file.join segment
  literate = file.with_extension "vlt.md"
  file.set_extension "vlt"
  | !file.is_file () = file := literate
  | !file.is_file () =
    return None
  Some (file, names_in split.1)

crate_root : &Path -> Option PathBuf
crate_root from =
  canonical   = from.canonicalize ().ok ()
  mut here    = canonical.parent ()? .to_path_buf ()
  start       = here.clone ()
  mut climbed = 0
  loop
    | !(climbed < 8) =
      break

    | ["lib.vlt", "main.vlt", "lib.vlt.md", "main.vlt.md"].iter ().any (\name -> (here.join name).is_file ()) =
      return Some here
    Some up = here.parent () else return Some start
    here := up.to_path_buf ()
    climbed += 1
  Some start
```

`templates_of` lists a program's template functions, and `escapes` the names a
template mentions that are declared outside it.

```voltaic
end_of : &Program -> usize
end_of program =
  mut end = 0
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    end := end.max (item.span ().1)
  mut it = program.trailing.iter ()
  loop
    Some t = it.next () else break
    end := end.max t.span.1
  end + 1

templates_of : &Program -> &[String] -> Vec String
templates_of program kinded =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && published item kinded = found.push (f.name.text.clone ())
  found

escapes : &Program -> &[String] -> &[String] -> Vec (String, String)
escapes program kinded templates =
  mut local : Vec String = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | !published item kinded && top_name item is Some name = local.push name
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Fn f = item else continue
    | !templates.contains (&f.name.text) =
      continue
    text = format! \-> "{f | ?}"
    mut it1 = local.iter ()
    loop
      Some name = it1.next () else break
      | text.contains (&format! \-> "text: {name | ?}") = found.push (f.name.text.clone (), name.clone ())
  found

top_name : &Item -> Option String
top_name (Item::Fn f) = Some $ f.name.text.clone ()
top_name (Item::Data d) = Some $ d.name.text.clone ()
top_name (Item::Const c) = Some $ c.name.text.clone ()
top_name (Item::Type a) = Some $ a.name.text.clone ()
top_name _ = None

test "an import's last segment names one item or a braced group"
  assert_eq! \-> (names_in "both").join "|" \-> "both"
  assert_eq! \-> (names_in "{{both, Monad}}").join "|" \-> "both|Monad"

home_path : &str -> &str
home_path path = ((path.rsplit_once "::").map (\pair -> pair.0)).unwrap_or path
```
