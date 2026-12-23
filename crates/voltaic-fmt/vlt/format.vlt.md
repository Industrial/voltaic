# Formatting a program

`Render` is the class of a node that prints itself at an indentation. `format` prints a
whole program: it records every function's arity and the argument labels, merges the
imports, lays the items out, and appends the comments after the last item, ending the text
with exactly one newline. `format_keeping_ladders` prints a guard ladder as written rather
than as equations, and `format_items` prints a list of items on its own.

```voltaic
@!voltaic::propagate

import std::cell::RefCell

import voltaic_ast::{ArgLabel, Span}
import voltaic_lexer::{Trivia, TriviaKind}

import crate::expr_text::expr_text
import crate::instance_text::{items_text, settled_leading, visibility_text}
import crate::item_text::item_text
import crate::pattern_text::pattern_text
import crate::stmt_text::{stmt_text, trivia_text}

pub class Render
  render : &Self -> usize -> &str -> String

pub format : &Program -> &str -> String
format program source = format_with program source false

pub format_keeping_ladders : &Program -> &str -> String
format_keeping_ladders program source = format_with program source true

format_with : &Program -> &str -> bool -> String
format_with program source kept =
  mut table = (ArityTable::from_items $ &program.items).labelled $ &program.labels
  table.keeps_ladders := kept
  _arity   = ArityScope::enter table
  merged   = merged_imports $ &program.items
  mut out  = items_text (&merged) 0 source
  trailing = settled_leading $ &program.trailing
  | !out.is_empty () =
    out.push '\n'
    | !trailing.is_empty () = out.push '\n'
  mut it = (&trailing).into_iter ()
  loop
    Some trivium = it.next () else break
    out.push_str (&trivia_text trivium 0)
    out.push '\n'
  trimmed_tail out

pub format_items : &[Item] -> &str -> String
format_items items source =
  program = Program {
    items = items.to_vec (),
    span = (0, 0),
    trailing = Vec::new (),
    labels = Vec::new (),
    units = Vec::new (),
  }
  format (&program) source
```

`trimmed_tail` drops extra blank lines at the end.

```voltaic
pub(crate) trimmed_tail : String -> String
trimmed_tail text =
  mut text = text
  loop
    | !text.ends_with "\n\n" =
      break
    text.pop ()
  text
```

`merged_imports` merges each run of adjacent imports into one import per path prefix with
a braced list, sorted, and `import_run` does one run. An import that carries a comment
stays on its own. `mergeable` splits an import into prefix and names, `braced` writes the
braced form, and `import_group` orders `std`, `core` and `alloc` first, external crates
next and the crate's own paths last.

```voltaic
pub(crate) merged_imports : &[Item] -> Vec Item
merged_imports items =
  mut out : Vec Item       = Vec::new ()
  mut run : Vec ImportDecl = Vec::new ()
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    | item is Item::Import decl = run.push (decl.clone ())
    | _                         =
      out.extend (import_run $ std::mem::take $ &mut run)
      out.push (item.clone ())
  out.extend (import_run run)
  out

pub(crate) import_run : Vec ImportDecl -> Vec Item
import_run run =
  Some first = run.first () else return Vec::new ()
  cut = (first.leading.iter ().rposition stays_on_top).map_or 0 (\at -> at + 1)
  head : Vec Trivia = first.leading[0..cut].to_vec ()
  mut groups : Vec ImportDecl = Vec::new ()
  mut members : Vec (Vec String) = Vec::new ()
  mut kept : Vec ImportDecl = Vec::new ()
  mut it = run.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    mut decl = pair.1.clone ()
    skip =
      | pair.0 == 0 = cut
      | _           = 0
    decl.leading := ((decl.leading.iter ().skip skip).filter (\t -> t.kind != TriviaKind::BlankLines)).cloned ().collect ()
    | (mergeable $ &decl) is Some split =
      found = groups.iter ().position (\g -> g.path == split.0 && g.visibility == decl.visibility)
      | found is Some at =
        groups[at].leading.extend decl.leading
        members[at].extend split.1
      | found is None    =
        decl.path := split.0
        groups.push decl
        members.push split.1
    | (mergeable $ &decl) is None       = kept.push decl
  mut it = groups.iter_mut ().zip members
  loop
    Some pair = it.next () else break
    pair.0.path := braced (&pair.0.path) pair.1
  kept.extend groups
  kept.sort_by_key (\d -> (import_group d, d.path.clone (), visibility_text $ &d.visibility))
  | kept.first_mut () is Some top =
    mut leading = head
    leading.append (&mut top.leading)
    top.leading := leading
  (kept.into_iter ().map Item::Import).collect ()

pub(crate) stays_on_top : &Trivia -> bool
stays_on_top trivium =
  | trivium.kind is TriviaKind::BlankLines or TriviaKind::InnerAttribute or TriviaKind::InnerDocComment = true
  | _                                                                                                   = false

pub(crate) mergeable : &ImportDecl -> Option (String, Vec String)
mergeable decl =
  attributed = decl.leading.iter ().any (\t -> t.kind == TriviaKind::Attribute)
  | decl.alias.is_some () || attributed || decl.path.contains " as " =
    return None
  path = decl.path.as_str ()
  | path.ends_with '}' =
    open   = path.find '{'
    prefix = path[0..open].strip_suffix "::"
    inner  = &path[open + 1..path.len () - 1]
    | prefix.is_empty () || inner.contains '{' =
      return None
    names : Vec String = (((inner.split ',').map (\name -> name.trim ().to_string ())).filter (\name -> !name.is_empty ())).collect ()
    return Some (prefix.to_string (), names)
  split = (path.rsplit_once "::")?
  | split.0.is_empty () || split.1 == "*" =
    return None
  Some (split.0.to_string (), vec! \-> split.1.to_string ())

pub(crate) braced : &str -> Vec String -> String
braced prefix names =
  mut names = names
  names.sort_by_key (\name -> (name != "self", name.clone ()))
  names.dedup ()
  | names.as_slice () is [only] && only != "self" = format! \-> "{prefix}::{only}"
  | _                                             =
    mut out = format! \-> "{prefix}::"
    out.push '{'
    out.push_str (&names.join ", ")
    out.push '}'
    out

render (it Item) indent src = item_text it indent src

render (it Stmt) indent src = stmt_text it indent src

render (it Expr) indent src = expr_text it 0 indent src

render (it Pattern) _indent _src = pattern_text it

pub(crate) import_group : &ImportDecl -> u8
import_group decl =
  first = (decl.path.split "::").next ().unwrap_or ""
  | first == "std" || first == "core" || first == "alloc"   = 1
  | first == "crate" || first == "super" || first == "self" = 3
  | _                                                       = 2

rust """
  thread_local! {{
    static IN_SCOPE: RefCell<ArityTable> = RefCell::new(ArityTable::default());
  }}
"""
```

The printers need each function's arity, to know whether `f a $ b` folds into one call, and
each argument label. These live in a thread-local `ArityTable` while a program is printed:
`ArityScope::enter` installs one and its `Drop` restores the previous, so a nested
`format` cannot leak its table into the outer one.

```voltaic
pub(crate) data ArityScope
  previous ArityTable

pub(crate) ArityScope::enter : ArityTable -> Self
ArityScope::enter table =
  previous = IN_SCOPE.with_borrow_mut (\slot -> std::mem::replace slot table)
  ArityScope {
    previous,
  }

pub(crate) ArityScope::arity_of : &str -> Option usize
ArityScope::arity_of name = IN_SCOPE.with_borrow (\table -> table.arity_of name)

pub(crate) ArityScope::keeps_ladders : bool
ArityScope::keeps_ladders = IN_SCOPE.with_borrow (\table -> table.keeps_ladders)

pub(crate) ArityScope::label_of : Span -> Option String
ArityScope::label_of span = IN_SCOPE.with_borrow (\table -> table.label_of span)

instance Drop ArityScope
  drop : &mut Self -> ()
  drop it =
    restored = std::mem::take $ &mut it.previous
    _dropped = IN_SCOPE.with_borrow_mut (\slot -> std::mem::replace slot restored)
    ()
```

`ArityTable` maps function names to arities, dropping a name declared twice with two
arities, and spans to argument labels. `ArityTable::from_items` builds it from a file's
items, modules included.

```voltaic
@derive Debug Clone Default
pub(crate) data ArityTable
  arities       (BTreeMap String usize)
  labels        (BTreeMap Span String)
  keeps_ladders bool

  gather : &mut Self -> &[Item] -> &mut Vec String -> ()
  gather items ambiguous =
    mut each = items.into_iter ()
    loop
      Some item = each.next () else break
      | item is Item::Fn decl     =
        arity = decl.sig.params.len ()
        clash = (arities.insert (decl.name.text.clone ()) arity).is_some_and (!= arity)
        | clash = ambiguous.push (decl.name.text.clone ())
      | item is Item::Module decl =
        | &decl.items is Some inner = it.gather inner ambiguous
      | _                         = ()
    ()

  pub(crate) arity_of : &str -> Option usize
  arity_of name = (arities.get name).copied ()

  pub(crate) label_of : Span -> Option String
  label_of span = (labels.get (&span)).cloned ()

  pub(crate) labelled : Self -> &[ArgLabel] -> Self
  labelled found =
    mut table = it
    mut each = found.iter ()
    loop
      Some one = each.next () else break
      table.labels.insert one.span (one.name.text.clone ())
    table

pub(crate) ArityTable::from_items : &[Item] -> Self
ArityTable::from_items items =
  mut table     = ArityTable::default ()
  mut ambiguous = Vec::new ()
  table.gather items (&mut ambiguous)
  mut it = ambiguous.into_iter ()
  loop
    Some name = it.next () else break
    table.arities.remove (&name)
  table
```
