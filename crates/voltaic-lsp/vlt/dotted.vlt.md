# Dotted paths under the cursor

A Voltaic 4 path is written with `.`, `inner.deeper.deep` or `std.fs.read_to_string`
([#512](<../../../docs/141 - Names, Records and Declarations.md#18-fixtures-and-gates>)),
and each of its segments names something: the cursor on `deeper` means the module, on
`deep` the function inside it. `definition` and `hover` in [`serve`](serve.vlt.md) ask
this page first. A 3.x path spelled with `::` reads the same way.

`segments_at` reads the chain of names around an offset, joined by `.` or `::` with no
space, and which of them the offset is on. A lone name is not a chain and answers nothing,
so the word lookups that were already there keep that case.

```voltaic
import lsp_types::{Hover, HoverContents, MarkupContent, MarkupKind}

import crate::serve::range_of as to_range
import crate::serve::{declared, word_at}

pub(crate) type Chain = Vec (String, (usize, usize))

pub(crate) segments_at : &str -> usize -> Option (Chain, usize)
segments_at source offset =
  word = (word_at source offset)?
  at = (word_start source offset $ &word)?
  mut found : Vec (String, (usize, usize)) = vec! \-> (word.clone (), (at, at + word.len ()))
  mut start = at
  loop
    Some before = step_back source start else break
    start := before.1.0
    found.insert 0 before
  mut end = at + word.len ()
  loop
    Some after = step_on source end else break
    end := after.1.1
    found.push after
  | found.len () < 2 =
    return None
  index = (found.iter ().position (\s -> s.1.0 == at))?
  Some (found, index)
```

`word_start` finds where the word `word_at` read begins, `step_back` the segment before a
start, across a `.` or a `::`, and `step_on` the one after an end. `is_word` is the
lexer's idea of an identifier character.

```voltaic
word_start : &str -> usize -> &str -> Option usize
word_start source offset word =
  low    = offset.saturating_sub (word.len ())
  high   = (offset + 1).min (source.len ())
  mut at = low
  loop
    | at > high =
      return None

    | source.get (at..at + word.len ()) == Some word && !before_is_word source at =
      return Some at
    at += 1

before_is_word : &str -> usize -> bool
before_is_word source at = (source.get (0..at)).is_some_and (\head -> head.chars ().next_back ().is_some_and is_word)

step_back : &str -> usize -> Option (String, (usize, usize))
step_back source start =
  head = (source.get (0..start))?
  rest =
    | head.ends_with "::"                        = &head[0..head.len () - 2]
    | head.ends_with '.' && !head.ends_with ".." = &head[0..head.len () - 1]
    | _                                          =
      return None
  taken : String = (rest.chars ().rev ().take_while (\c -> is_word $ *c)).collect ()
  | taken.is_empty () =
    return None
  name : String = taken.chars ().rev ().collect ()
  Some (name.clone (), (rest.len () - name.len (), rest.len ()))

step_on : &str -> usize -> Option (String, (usize, usize))
step_on source end =
  tail = (source.get (end..source.len ()))?
  skip =
    | tail.starts_with "::"                          = 2
    | tail.starts_with '.' && !tail.starts_with ".." = 1
    | _                                              =
      return None
  name : String = (tail[skip..tail.len ()].chars ().take_while (\c -> is_word $ *c)).collect ()
  | name.is_empty () || name.chars ().next ().is_some_and (\c -> c.is_ascii_digit ()) =
    return None
  Some (name.clone (), (end + skip, end + skip + name.len ()))

is_word : char -> bool
is_word c = c.is_ascii_alphanumeric () || c == '_'
```

`item_at` follows a chain through the file's items up to the segment under the cursor: a
segment names an item of the current list, a module's items are the list for the next
segment, and after a type the next segment is one of its associated definitions, written
`Type.name` beside it. A chain that leaves the file, through `std` or a dependency, finds
nothing.

```voltaic
pub(crate) item_at : &'a [Item] -> &[(String, (usize, usize))] -> usize -> Option (&'a Item)
item_at items chain index =
  mut list = items
  mut owner : Option String = None
  mut at = 0
  loop
    segment = &chain[at].0
    found =
      | &owner is Some held = list.iter ().find (\item -> owned_by item held segment)
      | _                   = list.iter ().find (\item -> (declared item).is_some_and (\pair -> &pair.1 == segment))
    item = found?
    | at == index =
      return Some item
    owner := None
    | item is Item::Module decl                                               =
      nested = decl.items.as_ref ()?
      list := nested.as_slice ()
    | item is Item::Data _ or Item::Type _ or Item::Class _ or Item::Errors _ =
      owner := Some $ segment.clone ()
    | _                                                                       =
      return None
    at += 1

owned_by : &Item -> &str -> &str -> bool
owned_by (Item::Fn decl) owner name = decl.name.text == name && decl.owner.as_ref ().is_some_and (\o -> o.text == owner)
owned_by (Item::Const decl) owner name = decl.name.text == name && decl.owner.as_ref ().is_some_and (\o -> o.text == owner)
owned_by _ _ _ = false
```

`dotted_definition` is the span of the item the segment under the cursor names, for
go-to-definition. `dotted_hover` describes that segment: the item it names, by keyword,
name and first line, or, for a chain that leaves the file through a root Rust always has
(`std`, `core`, `alloc`, `crate`, `super`, `self`), the path the segments up to it spell
and its Rust spelling.

```voltaic
pub(crate) dotted_definition : &[Item] -> &str -> usize -> Option (usize, usize)
dotted_definition items source offset =
  found = (segments_at source offset)?
  item  = (item_at items (found.0.as_slice ()) found.1)?
  Some $ item.span ()

pub(crate) dotted_hover : &[Item] -> &str -> usize -> Option Hover
dotted_hover items source offset =
  found = (segments_at source offset)?
  chain = found.0
  index = found.1
  segment = chain[index].1
  written : Vec String = (chain[0..index + 1].iter ().map (\s -> s.0.clone ())).collect ()
  dotted = written.join "."
  rusty = written.join "::"
  body =
    | item_at items (chain.as_slice ()) index is Some item =
      pair  = (declared item)?
      span  = item.span ()
      first = (((source.get (span.0..source.len ())).unwrap_or "").lines ().next ().unwrap_or "").trim ()
      format! \-> "```voltaic\n{pair.0} {dotted}\n```\n\n```voltaic\n{first}\n```"
    | ROOTS.contains (&chain[0].0.as_str ())               = format! \-> "```voltaic\npath {dotted}\n```\n\nRust: `{rusty}`"
    | _                                                    =
      return None
  Some (Hover {
    contents = HoverContents::Markup (MarkupContent {
      kind = MarkupKind::Markdown,
      value = body,
    }),
    range = Some $ to_range source segment,
  })

const ROOTS : &[&str] = &["std", "core", "alloc", "crate", "super", "self"]
```
