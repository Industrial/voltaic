# Moving `union`, `extern`, `static` and `unsafe` into `rust` blocks

[#524](<../../../../docs/141 - Names, Records and Declarations.md#55-the-migrator-rewrite>)
takes four words out of Voltaic 4: a `union`, an `extern` block, a `static`, and every
`unsafe` (an unsafe function, an unsafe class or instance, an unsafe block) is written in a
`rust` block instead. This rewrite does that by replacing each construct with **the Rust the
compiler already emits for it**, so the generated Rust is the same by construction: the
item's emitted text goes into a `rust """ … """` item, with its braces doubled as the `"""`
form wants, and an unsafe block's emitted `unsafe { … }` becomes the indented body of a
`rust` expression, where a layout body takes its braces as they are. An `extern "C"` marker
on an exported function is not unsafe and stays (doc 141 §13 Q8, ruled), as does an
`@unsafe no_mangle` attribute.

`HATCH` is the registry's entry and `hatch_rewrite` its run. The gate is the one named
difference this rewrite makes: Lattice cannot see into a `rust` block, so a local whose
method one calls is held to be possibly mutated ([doc 141 §5.7](<../../../../docs/141 - Names, Records and Declarations.md#57-risks>)),
and a `let` that the unsafe block only reads through a method gains a `mut`.
`hatch_gained_mut` accepts that pair of lines and nothing else. A file that does not build
refuses, since there is no emitted Rust to move. The Rust is the same, but a moved item is
no longer one the sidecar lists, so the rewrite names each moved item, and the methods
of a moved class, instance or `extern` block, in its `dropped` (`item_names`), and the
gate forgives exactly those entries.

```voltaic
import std::path::Path

import voltaic_ast::{ClassMember, Item, Program}

import crate::migrate4::page::{Difference, GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate::migrate::transpile

pub const HATCH : Rewrite = Rewrite {
  name = "hatch",
  ticket = 524,
  reads = Reads::Syntax,
  gate = GateShape::NamedDifference HATCH_GAINED_MUT,
  admits = &[],
  run = hatch_rewrite,
}

const HATCH_GAINED_MUT : Difference = Difference {
  name = "a local named only inside a `rust` block is declared `mut`",
  accepts = hatch_gained_mut,
}

hatch_gained_mut : &str -> &str -> bool
hatch_gained_mut was now = was.contains "let " && now == was.replacen "let " "let mut " 1

hatch_rewrite : &Path -> &str -> Result Rewritten Refusal
hatch_rewrite path text =
  Ok program = voltaic_parser::parse_source_accepting_self text else return Ok $ hatch_unchanged text
  lines : Vec (&str) = (text.split '\n').collect ()
  items = hatched_items (&program) text $ lines.as_slice ()
  blocks = unsafe_blocks (lines.as_slice ()) $ items.as_slice ()
  | items.is_empty () && blocks.is_empty () =
    return Ok $ hatch_unchanged text
  Ok built = transpile path text else return Err $ hatch_refused None "the file does not build, so there is no emitted Rust to move into a `rust` block"
  emitted : Vec (&str)           = built.lines ().collect ()
  mut edits : Vec HatchEdit      = Vec::new ()
  mut taken : Vec (usize, usize) = Vec::new ()
  mut it = items.iter ()
  loop
    Some item = it.next () else break
    Some found = emitted_item (emitted.as_slice ()) (taken.as_slice ()) item else return Err $ hatch_refused (Some $ item.first + 1) "the emitted Rust of this item could not be found, so it is left for a hand edit"
    taken.push found
    edits.push $ HatchEdit {
      first = item.first,
      last = item.last,
      lines = item_block $ &emitted[found.0..found.1 + 1],
    }
  spans = emitted_blocks (emitted.as_slice ()) $ taken.as_slice ()
  | spans.len () != blocks.len () =
    return Err $ hatch_refused None "manual: the unsafe blocks in the emitted Rust do not line up one for one with the source's, so the file is left for a hand edit"
  mut paired = blocks.iter ().zip (spans.iter ())
  loop
    Some pair = paired.next () else break
    edits.push $ block_edit (lines.as_slice ()) pair.0 $ pair.1.as_str ()
  edits.sort_by_key (\edit -> edit.first)
  mut out : Vec String = (lines.iter ().map (\line -> line.to_string ())).collect ()
  mut back = edits.iter ().rev ()
  loop
    Some edit = back.next () else break
    tail = out.split_off (edit.last + 1)
    out.truncate edit.first
    out.extend (edit.lines.iter ().cloned ())
    out.extend tail
  Ok (Rewritten {
    text = out.join "\n",
    renames = Vec::new (),
    dropped = (items.iter ().flat_map (\item -> item.names.iter ().cloned ())).collect (),
  })

hatch_unchanged : &str -> Rewritten
hatch_unchanged text = Rewritten {
  text = text.to_string (),
  renames = Vec::new (),
  dropped = Vec::new (),
}

hatch_refused : Option usize -> &str -> Refusal
hatch_refused line reason = Refusal {
  line,
  reason = reason.to_string (),
}
```

A `Hatched` item is a top-level construct that moves, with its source lines, its attribute
lines above it included, and the `HatchKind` that says how to find its emitted Rust. A
`HatchEdit` replaces the source lines `first..=last` with `lines`. `hatched_items` reads
the syntax tree: a `union`, an `extern` block, a `static`, a function whose signature says
`unsafe`, and an `unsafe class` or `unsafe instance`, each ending at its last line that is
neither blank nor a comment (`blank_or_comment`), since a literate page's prose and
fences translate to comments. A function that is only `extern "C"` is an export and stays.

```voltaic
@derive Debug Clone PartialEq Eq
pub data HatchKind
  = Union String
  | Extern
  | Static String
  | UnsafeFn String
  | UnsafeTrait String
  | UnsafeImpl

@derive Debug Clone PartialEq Eq
pub data Hatched
  pub kind  HatchKind
  pub first usize
  pub last  usize
  pub names (Vec String)

@derive Debug Clone PartialEq Eq
pub data HatchEdit
  pub first usize
  pub last  usize
  pub lines (Vec String)

hatched_items : &Program -> &str -> &[&str] -> Vec Hatched
hatched_items program text lines =
  mut out : Vec Hatched = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Some kind = hatch_kind item else continue
    span = item.span ()
    start =
      | item is Item::Fn f = span.0.min f.sig.span.0
      | _                  = span.0
    first    = attributes_above lines $ line_of text start
    mut last = line_of text $ span.1.max (start + 1) - 1
    loop
      | last <= first || !(blank_or_comment lines[last]) =
        break
      last -= 1
    out.push $ Hatched {
      kind,
      first,
      last,
      names = item_names item,
    }
  out

item_names : &Item -> Vec String
item_names item =
  mut names : Vec String = Vec::new ()
  | item is Item::Data d     = names.push (d.name.text.clone ())
  | item is Item::Const c    = names.push (c.name.text.clone ())
  | item is Item::Fn f       = names.push (f.name.text.clone ())
  | item is Item::Class c    =
    names.push (c.name.text.clone ())
    names.extend (member_names $ c.members.as_slice ())
  | item is Item::Instance i = names.extend (member_names $ i.members.as_slice ())
  | item is Item::Extern e   = names.extend (e.decls.iter ().map (\d -> d.name.text.clone ()))
  | _                        = ()
  names

member_names : &[ClassMember] -> Vec String
member_names members = (members.iter ().filter_map method_name).collect ()

method_name : &ClassMember -> Option String
method_name (ClassMember::Method f) = Some $ f.name.text.clone ()
method_name _ = None

hatch_kind : &Item -> Option HatchKind
hatch_kind item =
  | item is Item::Data d && d.is_union    = Some $ HatchKind::Union $ d.name.text.clone ()
  | item is Item::Extern _                = Some HatchKind::Extern
  | item is Item::Const c && c.is_static  = Some $ HatchKind::Static $ c.name.text.clone ()
  | item is Item::Fn f && f.sig.is_unsafe = Some $ HatchKind::UnsafeFn $ f.name.text.clone ()
  | item is Item::Class c && c.is_unsafe  = Some $ HatchKind::UnsafeTrait $ c.name.text.clone ()
  | item is Item::Instance i              = unsafe_instance i
  | _                                     = None

unsafe_instance : &voltaic_ast::InstanceDecl -> Option HatchKind
unsafe_instance i =
  | i.is_unsafe = Some HatchKind::UnsafeImpl
  | _           = None

blank_or_comment : &str -> bool
blank_or_comment line = line.trim ().is_empty () || line.trim_start ().starts_with "--"

line_of : &str -> usize -> usize
line_of text offset = (text[0..offset.min (text.len ())].matches '\n').count ()

attributes_above : &[&str] -> usize -> usize
attributes_above lines at =
  mut first = at
  loop
    | first == 0 || !lines[first - 1].trim_start ().starts_with '@' =
      break
    first -= 1
  first
```

`emitted_item` finds a hatched item's Rust: the first line at the left margin that starts
an item of its kind, by its name where it has one, and is not inside an item already found.
The items are looked for in source order, so two impls or two `extern` blocks pair up by
their order. From that line it goes up over the item's `#[…]` attributes and down to the
line that closes it. `margin_head` strips the visibility a key line may carry, and
`item_end` follows braces, outside string literals, to the line where they balance or a
statement ends.

```voltaic
emitted_item : &[&str] -> &[(usize, usize)] -> &Hatched -> Option (usize, usize)
emitted_item emitted taken item =
  key       = (key_line emitted taken $ &item.kind)?
  mut first = key
  loop
    | first == 0 || !emitted[first - 1].starts_with "#[" =
      break
    first -= 1
  Some (first, item_end emitted key)

key_line : &[&str] -> &[(usize, usize)] -> &HatchKind -> Option usize
key_line emitted taken kind =
  mut it = emitted.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    free = !taken.iter ().any (\range -> range.0 <= pair.0 && pair.0 <= range.1)
    | free && starts_kind (margin_head pair.1) kind =
      return Some pair.0
  None

starts_kind : &str -> &HatchKind -> bool
starts_kind head kind =
  | kind is HatchKind::Union name       = named_after head $ &format! \-> "union {name}"
  | kind is HatchKind::Static name      = named_after head (&format! \-> "static {name}") || named_after head (&format! \-> "static mut {name}")
  | kind is HatchKind::UnsafeTrait name = named_after head $ &format! \-> "unsafe trait {name}"
  | kind is HatchKind::UnsafeFn name    = head.contains "unsafe " && (head.contains (&format! \-> "fn {name}(") || head.contains (&format! \-> "fn {name}<"))
  | kind is HatchKind::Extern           = head.starts_with "unsafe extern " && !head.contains " fn "
  | kind is HatchKind::UnsafeImpl       = head.starts_with "unsafe impl"

named_after : &str -> &str -> bool
named_after head prefix =
  Some rest = head.strip_prefix prefix else return false
  rest.starts_with ([' ', '<', ':', '{', ';', '('])

margin_head : &str -> &str
margin_head line =
  | line.starts_with ' ' || line.starts_with '\t' = ""
  | line.strip_prefix "pub(crate) " is Some rest  = rest
  | line.strip_prefix "pub " is Some rest         = rest
  | _                                             = line

item_end : &[&str] -> usize -> usize
item_end emitted key =
  mut depth : i64 = 0
  mut at          = key
  loop
    | at >= emitted.len () =
      return emitted.len () - 1
    depth += brace_balance emitted[at]
    trimmed = emitted[at].trim_end ()
    | depth <= 0 && (trimmed.ends_with '}' || trimmed.ends_with ';') =
      return at
    at += 1

brace_balance : &str -> i64
brace_balance line =
  mut depth : i64 = 0
  mut quoted      = false
  mut escaped     = false
  mut chars = line.chars ()
  loop
    Some c = chars.next () else break
    | quoted   =
      quoted := escaped || c != '"'
      escaped := !escaped && c == '\\'
      continue
    | c == '"' = quoted := true
    | c == '{' = depth += 1
    | c == '}' = depth -= 1
    | _        = ()
  depth
```

`item_block` is the replacement text: the item's Rust in a `rust """` item, indented two
spaces, with every brace doubled by `doubled`.

```voltaic
item_block : &[&str] -> Vec String
item_block code =
  fence = "\"\"\""
  mut out : Vec String = [format! \-> "rust {fence}"].to_vec ()
  mut it = code.iter ()
  loop
    Some line = it.next () else break
    | line.trim ().is_empty () = out.push (String::new ())
    | _                        = out.push $ "  ".to_string () + &doubled line
  out.push $ fence.to_string ()
  out

doubled : &str -> String
doubled line =
  mut out = String::new ()
  mut it = line.chars ()
  loop
    Some c = it.next () else break
    | c == '{' || c == '}' = out.push c
    out.push c
  out
```

An unsafe block in the source is a line that ends in the word `unsafe`, a binding's value,
a function's body or a statement of its own, with the block indented below it. It is read
from the lines rather than the tree because what changes is exactly those lines, and the
gate holds the result to its Rust. `unsafe_blocks` skips the lines of a hatched item, whose
unsafe blocks move with it, and comment lines, which are the page's prose. An `UnsafeLine`
is the `unsafe` line and the last line of its block.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data UnsafeLine
  pub head usize
  pub last usize

unsafe_blocks : &[&str] -> &[Hatched] -> Vec UnsafeLine
unsafe_blocks lines items =
  mut out : Vec UnsafeLine = Vec::new ()
  mut at = 0
  loop
    | at >= lines.len () =
      break
    inside = items.iter ().any (\item -> item.first <= at && at <= item.last)
    | !inside && opens_unsafe lines[at] =
      last = block_last lines at
      out.push $ UnsafeLine {
        head = at,
        last,
      }
      at := last + 1
      continue
    at += 1
  out

opens_unsafe : &str -> bool
opens_unsafe line =
  trimmed = line.trim ()
  | trimmed.starts_with "--" =
    return false
  trimmed == "unsafe" || trimmed.ends_with " unsafe"

block_last : &[&str] -> usize -> usize
block_last lines head =
  depth    = hatch_indent_of lines[head]
  mut last = head
  mut at   = head + 1
  loop
    | at >= lines.len ()                 =
      break
    | lines[at].trim ().is_empty ()      =
      at += 1
      continue
    | hatch_indent_of lines[at] <= depth =
      break
    last := at
    at += 1
  last

hatch_indent_of : &str -> usize
hatch_indent_of line = line.len () - line.trim_start ().len ()
```

`emitted_blocks` lists each `unsafe { … }` the emitted Rust holds outside the items already
taken, outermost only, as text, with the lines after its first dedented by the indentation
of the line it starts on. `block_edit` puts one in place of a source block: `unsafe` at the
end of the head line becomes `rust`, and the Rust becomes the body, at the body's own
indentation.

```voltaic
emitted_blocks : &[&str] -> &[(usize, usize)] -> Vec String
emitted_blocks emitted taken =
  mut out : Vec String = Vec::new ()
  mut line             = 0
  loop
    | line >= emitted.len () =
      break

    | taken.iter ().any (\range -> range.0 <= line && line <= range.1) || !(emitted[line].contains "unsafe {{") =
      line += 1
      continue
    column = (emitted[line].find "unsafe {{").unwrap_or 0
    found  = block_text emitted line column
    out.push found.0
    line := found.1 + 1
  out

block_text : &[&str] -> usize -> usize -> (String, usize)
block_text emitted line column =
  base            = hatch_indent_of emitted[line]
  mut text        = String::new ()
  mut depth : i64 = 0
  mut at          = line
  mut from        = column
  loop
    | at >= emitted.len () =
      return (text, emitted.len () - 1)
    piece       = &emitted[at][from..emitted[at].len ()]
    mut quoted  = false
    mut escaped = false
    mut it = piece.char_indices ()
    loop
      Some pair = it.next () else break
      c = pair.1
      | quoted   =
        quoted := escaped || c != '"'
        escaped := !escaped && c == '\\'
        continue
      | c == '"' = quoted := true
      | c == '{' = depth += 1
      | c == '}' =
        depth -= 1
        | depth == 0 =
          text.push_str (&piece[0..pair.0 + 1])
          return (text, at)
      | _        = ()
    text.push_str piece
    text.push '\n'
    at += 1
    next = emitted.get at
    from := ((next.map (\l -> hatch_indent_of l)).unwrap_or 0).min base

block_edit : &[&str] -> &UnsafeLine -> &str -> HatchEdit
block_edit lines block code =
  head = lines[block.head]
  Some stem = head.trim_end ().strip_suffix "unsafe" else return HatchEdit {
    first = block.head,
    last = block.last,
    lines = (lines[block.head..block.last + 1].iter ().map (\l -> l.to_string ())).collect (),
  }
  inner = hatch_indent_of lines[(block.head + 1).min block.last]
  pad = " ".repeat inner
  mut out : Vec String = [format! \-> "{stem}rust"].to_vec ()
  mut it = code.lines ()
  loop
    Some line = it.next () else break
    out.push $ format! \-> "{pad}{line}"
  HatchEdit {
    first = block.head,
    last = block.last,
    lines = out,
  }
```
