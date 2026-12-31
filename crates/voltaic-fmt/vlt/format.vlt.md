# Formatting a program

`Render` is the class of a node that prints itself at an indentation. `format` prints a
whole program: it records every function's arity and the argument labels, merges the
imports, lays the items out, and appends the comments after the last item, ending the text
with exactly one newline. `format_keeping_ladders` prints a guard ladder as written rather
than as equations, and `format_items` prints a list of items on its own.

```voltaic
import std.cell.RefCell

import voltaic_ast.{ArgLabel, Span}
import voltaic_lexer.{Trivia, TriviaKind}

import crate.expr_text.expr_text
import crate.instance_text.{items_text, settled_leading, visibility_text}
import crate.item_text.item_text
import crate.pattern_text.pattern_text
import crate.stmt_text.{stmt_text, trivia_text}

pub class Render
  render : &Self -> usize -> &str -> String

pub format : &Program -> &str -> String
format program source = format_with program source false

pub format_keeping_ladders : &Program -> &str -> String
format_keeping_ladders program source = format_with program source true

format_with : &Program -> &str -> bool -> String
format_with program source kept =
  mut table = (ArityTable.from_items $ &program.items).labelled $ &program.labels
  table.keeps_ladders = kept
  table.source = source.to_string!
  _arity   = ArityScope.enter table
  merged   = merged_imports $ &program.items
  out      = items_text merged 0 source
  trailing = settled_leading $ &program.trailing
  | not out.is_empty! =
    out.push '\n'
    | not trailing.is_empty! = out.push '\n'
  it = (&trailing).into_iter!
  loop
    Some trivium = it.next! else break
    out.push_str (&trivia_text trivium 0)
    out.push '\n'
  trimmed_tail out

pub format_items : &[Item] -> &str -> String
format_items items source =
  program = Program items: items.to_vec! span: (0, 0) trailing: Vec.new! labels: Vec.new! units: Vec.new!
  format (&program) source
```

`trimmed_tail` drops extra blank lines at the end.

```voltaic
pub(crate) trimmed_tail : String -> String
trimmed_tail text =
  text = text
  loop
    | not text.ends_with "\n\n" =
      break
    text.pop!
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
  out : Vec Item       = Vec.new!
  run : Vec ImportDecl = Vec.new!
  it = items.into_iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl = run.push decl.clone!
    | _                        =
      out.extend (import_run $ std.mem.take $ &mut run)
      out.push item.clone!
  out.extend (import_run run)
  out

pub(crate) import_run : Vec ImportDecl -> Vec Item
import_run run =
  | run.first! is Some first =
    cut = (first.leading.iter!.rposition stays_on_top).map_or 0 (at -> at + 1)
    head : Vec Trivia = first.leading[0..cut].to_vec!
    groups : Vec ImportDecl = Vec.new!
    members : Vec (Vec String) = Vec.new!
    kept : Vec ImportDecl = Vec.new!
    it = run.iter!.enumerate!
    loop
      Some pair = it.next! else break
      mut decl = pair.1.clone!
      skip =
        | pair.0 == 0 = cut
        | _           = 0
      decl.leading = ((decl.leading.iter!.skip skip).filter (t -> t.kind != TriviaKind.BlankLines)).cloned!.collect!
      | (mergeable $ &decl) is Some split =
        found = groups.iter!.position (g -> g.path == split.0 and g.visibility == decl.visibility)
        | found is Some at =
          groups[at].leading.extend decl.leading
          members[at].extend split.1
        | found is None    =
          decl.path = split.0
          groups.push decl
          members.push split.1
      | (mergeable $ &decl) is None       = kept.push decl
    it = groups.iter_mut!.zip members
    loop
      Some pair = it.next! else break
      pair.0.path = braced (&pair.0.path) pair.1
    kept.extend groups
    kept.sort_by_key (d -> (import_group d, d.path.clone!, visibility_text $ &d.visibility))
    | kept.first_mut! is Some top =
      leading = head
      leading.append (&mut top.leading)
      top.leading = leading
    (kept.into_iter!.map Item.Import).collect!
  | _                        = Vec.new!

pub(crate) stays_on_top : &Trivia -> bool
stays_on_top trivium =
  | trivium.kind is TriviaKind.BlankLines or TriviaKind.InnerAttribute or TriviaKind.InnerDocComment = true
  | _                                                                                                = false

pub(crate) mergeable : &ImportDecl -> Option (String, Vec String)
mergeable decl =
  attributed = decl.leading.iter!.any (t -> t.kind == TriviaKind.Attribute)
  | decl.alias.is_some! or attributed or decl.path.contains " as " = None
  | _                                                              =
    path = decl.path.as_str!
    | path.ends_with '}' =
      open   = path.find '{'
      prefix = path[0..open].strip_suffix "::"
      inner  = &path[open + 1..path.len! - 1]
      | prefix.is_empty! or inner.contains '{' = None
      | _                                      =
        names : Vec String = (((inner.split ',').map (name -> name.trim!.to_string!)).filter (name -> not name.is_empty!)).collect!
        Some (prefix.to_string!, names)
    | _                  =
      split = (path.rsplit_once "::")?
      | split.0.is_empty! or split.1 == "*" = None
      | _                                   = Some (split.0.to_string!, vec $ split.1.to_string!)

pub(crate) braced : &str -> Vec String -> String
braced prefix names =
  names = names
  names.sort_by_key (name -> (name != "self", name.clone!))
  names.dedup!
  | names.as_slice! is [only] and only != "self" = std.format "{prefix}::{only}"
  | _                                            =
    out = std.format "{prefix}::"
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
  first = (decl.path.split "::").next!.unwrap_or ""
  | first == "std" or first == "core" or first == "alloc"   = 1
  | first == "crate" or first == "super" or first == "self" = 3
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
`format` cannot leak its table into the outer one. `ArityScope::flatten` sets the flag that
asks every labelled record for its one-line form, and answers the flag it replaced, which
[`stmt_text`](stmt_text.vlt.md) sets while it prints a statement that a statement
opening with an operator follows.

```voltaic
pub(crate) data ArityScope
  previous ArityTable

pub(crate) ArityScope.enter : ArityTable -> Self
ArityScope.enter table =
  previous = IN_SCOPE.with_borrow_mut (slot -> std.mem.replace slot table)
  ArityScope previous: previous

pub(crate) ArityScope.arity_of : &str -> Option usize
ArityScope.arity_of name = IN_SCOPE.with_borrow (table -> table.arity_of name)

pub(crate) ArityScope.keeps_ladders : bool
ArityScope.keeps_ladders = IN_SCOPE.with_borrow (table -> table.keeps_ladders)

pub(crate) ArityScope.label_of : Span -> Option String
ArityScope.label_of span = IN_SCOPE.with_borrow (table -> table.label_of span)

pub(crate) ArityScope.written : Span -> String
ArityScope.written span = IN_SCOPE.with_borrow (table -> table.written span)

pub(crate) ArityScope.keep : Span -> ()
ArityScope.keep span = IN_SCOPE.with_borrow_mut (table -> table.kept.push span)

pub(crate) ArityScope.kept : Span -> bool
ArityScope.kept span = IN_SCOPE.with_borrow (table -> table.kept.contains (&span))

pub(crate) ArityScope.in_block : bool
ArityScope.in_block = IN_SCOPE.with_borrow (table -> table.in_block)

pub(crate) ArityScope.block : bool -> bool
ArityScope.block inside = IN_SCOPE.with_borrow_mut (table -> std.mem.replace (&mut table.in_block) inside)

pub(crate) ArityScope.flat : bool
ArityScope.flat = IN_SCOPE.with_borrow (table -> table.flat)

pub(crate) ArityScope.flatten : bool -> bool
ArityScope.flatten inside = IN_SCOPE.with_borrow_mut (table -> std.mem.replace (&mut table.flat) inside)

instance Drop ArityScope
  drop : &mut Self -> ()
  drop it =
    restored = std.mem.take $ &mut it.previous
    _dropped = IN_SCOPE.with_borrow_mut (slot -> std.mem.replace slot restored)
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
  source        String
  kept          (Vec Span)
  in_block      bool
  flat          bool

  pub(crate) written : &Self -> Span -> String
  written span =
    n  = source.len!
    lo = n.min span.0
    hi = n.min span.1
    | lo < hi and source.is_char_boundary lo and source.is_char_boundary hi = source[lo..hi].to_string!
    | _                                                                               = String.new!

  gather : &mut Self -> &[Item] -> &mut Vec String -> ()
  gather items ambiguous =
    each = items.into_iter!
    loop
      Some item = each.next! else break
      | item is Item.Fn decl     =
        arity = decl.sig.params.len!
        clash = (arities.insert decl.name.text.clone! arity).is_some_and (!= arity)
        | clash = ambiguous.push decl.name.text.clone!
      | item is Item.Module decl =
        | &decl.items is Some inner = it.gather inner ambiguous
      | _                        = ()

  pub(crate) arity_of : &str -> Option usize
  arity_of name = (arities.get name).copied!

  pub(crate) label_of : Span -> Option String
  label_of span = (labels.get (&span)).cloned!

  pub(crate) labelled : Self -> &[ArgLabel] -> Self
  labelled found =
    mut table = it
    each = found.iter!
    loop
      Some one = each.next! else break
      table.labels.insert one.span one.name.text.clone!
    table

pub(crate) ArityTable.from_items : &[Item] -> Self
ArityTable.from_items items =
  table     = ArityTable.default!
  ambiguous = Vec.new!
  table.gather items (&mut ambiguous)
  it = ambiguous.into_iter!
  loop
    Some name = it.next! else break
    table.arities.remove (&name)
  table
```

The table also holds the source being printed, because Voltaic 4 spells several
constructs differently from 3.x while the parser builds the same node for both: the window
reads both spellings ([doc 138 §3.4](<../../../docs/138 - Voltaic 4 Plan of Plans.md#34-phase-2--the-additive-window>)),
so the formatter keeps the one it was given and prints that spelling's canonical form.
`ArityScope::written` is the text of a span. `dotted` prints a path the way it was written,
with `.` where the source had it ([doc 141 §1](<../../../docs/141 - Names, Records and Declarations.md#11-the-40-spelling>)),
and `dotted_type` does the same for a type's text, which the tree holds with `::`: a type
written with `.` and no `::` is printed with `.` (#777).
`bang_call` is a call that ended in `!`, whose unit argument spans the one byte of the `!`
([doc 139 §6](<../../../docs/139 - Voltaic 4 Tokens.md#61-the-40-spelling-and-the-lexing-rule>)).
`bare_lambda` is a lambda written without its backslash (§4), `worded` whether the text
between two offsets holds a word such as `and` or `or`, and `worded_not` whether a
negation was written `not` (§3). `ArityScope::keep` marks a bracketed pattern test whose
brackets must stay, because the `or` after it would otherwise continue its pattern.

```voltaic
pub(crate) dotted : &str -> Span -> String
dotted text span =
  spelled : String = text.replace "::" "."
  | spelled != text and (ArityScope.written span).starts_with (&spelled) = spelled
  | _                                                                    = text.to_string!

pub(crate) dotted_type : &str -> Span -> String
dotted_type text span =
  written = ArityScope.written span
  | written.contains '.' and not written.contains "::" = text.replace "::" "."
  | _                                                  = text.to_string!

pub(crate) bang_call : &[Expr] -> bool
bang_call args =
  | args.len! == 1 and &args[0] is Expr.Unit { span } = span.1 == span.0 + 1
  | _                                                 = false

pub(crate) bare_lambda : Span -> bool
bare_lambda span =
  written = ArityScope.written span
  rest    = written.trim_start!
  after   = (rest.strip_prefix "move").map_or rest (r -> r.trim_start!)
  not written.is_empty! and not after.starts_with '\\'

pub(crate) worded : usize -> usize -> &str -> bool
worded from to word =
  gap = ArityScope.written (from, to)
  (gap.split ((c : char) -> not c.is_alphanumeric! and c != '_')).any (w -> w == word)

pub(crate) worded_not : Span -> bool
worded_not span =
  written = ArityScope.written span
  rest    = written.trim_start!
  rest.starts_with "not" and not (rest[3..rest.len!].starts_with ((c : char) -> c.is_alphanumeric! or c == '_'))
```
