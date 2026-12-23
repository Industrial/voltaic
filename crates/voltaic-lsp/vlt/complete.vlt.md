# Completion

`completion` answers `textDocument/completion`. After a `.` it lists the members of the
receiver's type; anywhere else it lists the names in scope at the cursor and the
constants, types and constructors the file declares. Names in scope and the receiver's
type come from Lattice's query layer
([doc 109 §8](<../../../docs/109 - 111 - The Query Layer.md#8-completion-references-and-rename-41>)).

```voltaic
import lsp_types::{CompletionItem, CompletionItemKind, CompletionList, CompletionResponse, Position, Uri}
import voltaic_ast::{ClassMember, ConstructorFields, Item, Program}
import voltaic_lattice::{MemberKind, Query, Site, Ty}

import crate::serve::{offset_of, path_of}

pub(crate) const STD_DETAIL : &str = "std method, from a partial list"
```

`completion` finds the start of the word under the cursor and whether a `.` comes
before it. For a member list it looks up the type of the word before the dot; with no
such word it answers nothing.

```voltaic
pub(crate) completion : &str -> &Uri -> Position -> Option CompletionResponse
completion source uri at =
  offset = offset_of source at
  start  = word_start source offset
  dotted = start > 0 && source.get (start - 1..start) == Some "."
  cut =
    | dotted = start - 1
    | _      = start
  analysed = (analyse source cut offset uri)?
  program  = analysed.0
  query    = analysed.1
  | dotted =
    receiver = word_start source $ start - 1
    | receiver == start - 1 =
      return None
    ty = (query.type_at receiver).map (\t -> t.ty)
    return Some $ members (&program) ty uri
  Some $ CompletionResponse::List (CompletionList {
    is_incomplete = false,
    items = names (&program) (&query) start,
  })
```

`analyse` parses the document and builds a `Query` over it. A document being typed in
often does not parse, so it tries three texts in turn: the document as it is, the
document with the partial word removed, and the document with `()` in its place. The
first that parses is settled against its sidecars and queried.

```voltaic
pub(crate) analyse : &str -> usize -> usize -> &Uri -> Option (Program, Query)
analyse source cut offset uri =
  path = path_of uri
  before = (source.get (0..cut)).unwrap_or ""
  after = (source.get (offset..source.len ())).unwrap_or ""
  removed = format! \-> "{before}{after}"
  filled = format! \-> "{before}(){after}"
  attempts : Vec String = vec! \-> source.to_string () \-> removed \-> filled
  mut each = attempts.into_iter ()
  loop
    Some text = each.next () else break
    Ok parsed = voltaic_parser::parse_source $ &text else continue
    mut program = parsed
    voltaic_driver::settle_members_at (&mut program) (&path)
    query = Query::of $ &program
    return Some (program, query)
  None
```

`word_start` walks back from an offset over identifier bytes.

```voltaic
pub(crate) word_start : &str -> usize -> usize
word_start source offset =
  bytes     = source.as_bytes ()
  mut start = offset.min (bytes.len ())
  loop
    | start == 0 =
      break

    | !(bytes[start - 1].is_ascii_alphanumeric () || bytes[start - 1] == b'_') =
      break
    start -= 1
  start

test "a word starts after the last non-word byte"
  assert_eq! \-> word_start "a.fo" 4 \-> 2
  assert_eq! \-> word_start "a." 2 \-> 2
  assert_eq! \-> word_start "total" 5 \-> 0
```

`names` lists the names in scope at an offset, a definition as a function and anything
else as a variable, each with its type, then the file's constants, its `data` types
and their constructors.

```voltaic
names : &Program -> &Query -> usize -> Vec CompletionItem
names program query offset =
  mut found : Vec CompletionItem = Vec::new ()
  mut each = (query.scope_at offset).into_iter ()
  loop
    Some named = each.next () else break
    kind =
      | named.site == Site::Defined = CompletionItemKind::FUNCTION
      | _                           = CompletionItemKind::VARIABLE
    found.push (item (&named.name) kind $ named.scheme.body.to_string ())
  mut items = program.items.iter ()
  loop
    Some declared = items.next () else break
    | declared is Item::Const c = found.push (item (&c.name.text) CompletionItemKind::CONSTANT $ c.ty.text.clone ())
    | declared is Item::Data d  =
      found.push (item (&d.name.text) CompletionItemKind::STRUCT $ "data".to_string ())
      mut constructors = d.constructors.iter ()
      loop
        Some c = constructors.next () else break
        | c.name.text != d.name.text = found.push (item (&c.name.text) CompletionItemKind::ENUM_MEMBER $ d.name.text.clone ())
    | _                         = ()
  dedup found
```

`members` lists what can follow the `.`. When the receiver's type is not known, or the
file declares nothing on it, the answer is the emitter's partial list of standard
methods, marked incomplete.

```voltaic
members : &Program -> Option Ty -> &Uri -> CompletionResponse
members program ty uri =
  owner = ty.as_ref ().and_then head_of
  mut found : Vec CompletionItem = (owner.as_ref ().map (\named -> of_type program named $ &path_of uri)).unwrap_or_default ()
  | found.is_empty () =
    mut each = voltaic_emit::STD_METHODS.iter ()
    loop
      Some name = each.next () else break
      found.push (item name CompletionItemKind::METHOD $ STD_DETAIL.to_string ())
    return CompletionResponse::List (CompletionList {
      is_incomplete = true,
      items = dedup found,
    })
  CompletionResponse::List (CompletionList {
    is_incomplete = false,
    items = dedup found,
  })
```

`of_type` collects the members of a named type: the fields of a record constructor,
methods declared on the type, the members of its instance blocks and of every class
it implements, and the fields and methods its dependencies publish in their sidecars.

```voltaic
of_type : &Program -> &str -> &Path -> Vec CompletionItem
of_type program owner path =
  mut found : Vec CompletionItem = Vec::new ()
  mut classes : Vec String       = Vec::new ()
  mut items = program.items.iter ()
  loop
    Some declared = items.next () else break
    | declared is Item::Data d && d.name.text == owner                                =
      mut constructors = d.constructors.iter ()
      loop
        Some c = constructors.next () else break
        | &c.fields is ConstructorFields::Record fields =
          mut each = fields.iter ()
          loop
            Some field = each.next () else break
            found.push (item (&field.name.text) CompletionItemKind::FIELD $ field.ty.text.clone ())
    | declared is Item::Fn f && f.owner.as_ref ().is_some_and (\o -> o.text == owner) = found.push (item (&f.name.text) CompletionItemKind::METHOD $ owner.to_string ())
    | declared is Item::Instance block && block.target.head.text == owner             =
      | &block.r#class is Some implemented = classes.push (implemented.head.text.clone ())
      mut each = block.members.iter ()
      loop
        Some member = each.next () else break
        | member is ClassMember::Method f = found.push (item (&f.name.text) CompletionItemKind::METHOD $ owner.to_string ())
    | _                                                                               = ()
  mut items = program.items.iter ()
  loop
    Some declared = items.next () else break
    | declared is Item::Class c && classes.contains (&c.name.text) =
      mut each = c.members.iter ()
      loop
        Some member = each.next () else break
        | member is ClassMember::Method f = found.push (item (&f.name.text) CompletionItemKind::METHOD $ c.name.text.clone ())
  published = voltaic_driver::upstream program path
  mut each = published.members.iter ()
  loop
    Some m = each.next () else break
    | m.owner != owner && !m.owner.ends_with (&format! \-> "::{owner}") =
      continue
    kind =
      | m.kind == MemberKind::Field = CompletionItemKind::FIELD
      | _                           = CompletionItemKind::METHOD
    found.push (item (&m.name) kind $ m.owner.clone ())
  found
```

`head_of` names the type a member lookup is made on, seeing through a reference to its
target and keeping the last segment of a path.

```voltaic
pub(crate) head_of : &Ty -> Option String
head_of ty =
  | ty is Ty::Con { name, args, .. } && (name == "&" || name == "&mut") && args.len () == 1 = head_of $ &args[0]
  | ty is Ty::Con { name, .. }                                                              = (name.rsplit "::").next ().map str::to_string
  | _                                                                                       = None
```

`item` builds one completion entry, and `dedup` drops an entry whose label and kind
already appear.

```voltaic
item : &str -> CompletionItemKind -> String -> CompletionItem
item label kind detail =
  base = CompletionItem::default ()
  base {
    label = label.to_string (),
    kind = Some kind,
    detail = Some detail,
  }

dedup : Vec CompletionItem -> Vec CompletionItem
dedup listed =
  mut found : Vec CompletionItem = Vec::new ()
  mut each = listed.into_iter ()
  loop
    Some one = each.next () else break
    | !found.iter ().any (\f -> f.label == one.label && f.kind == one.kind) = found.push one
  found
```
