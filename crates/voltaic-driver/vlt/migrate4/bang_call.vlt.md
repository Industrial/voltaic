# No-argument calls respelled with `!`

[#509](<../../../../docs/139 - Voltaic 4 Tokens.md#64-the-migrator-rewrite-migrate4bang_call>)
spells a call with no arguments `f!`, so `c.bump ()` becomes `c.bump!`, `T::f ()` becomes
`T::f!` and `(s.on_click) ()` becomes `(s.on_click)!`. It runs after `migrate4/macro_call`
and `migrate4/words`
([doc 139 §2.2](<../../../../docs/139 - Voltaic 4 Tokens.md#22-order>)).

`BANG_CALL` is the registry entry, gated `Identical`: `f!` builds the node `f ()` builds,
so the Rust cannot change ([§6.2](<../../../../docs/139 - Voltaic 4 Tokens.md#62-lowering>)).
It reads call nodes, never the text ` ()`, because ` ()` with arguments after it is a unit
argument: `pair v.len () 3` is `pair(v.len, (), 3)` and is left alone
([§1.2](<../../../../docs/139 - Voltaic 4 Tokens.md#12-five-findings-the-tickets-do-not-state>)
finding 3).

A call is respelled when its only argument is a `()` written as such after a space, and its
callee is a `.member`, a bracketed expression, or a name or path ending in a lower-case name
that [`macro_names`](../macro_names.vlt.md) does not know to be a macro: a bare `name!` it
cannot place is a function, the fallback Voltaic 4 reads it with, and `Ok ()` passes the
unit value to a constructor and is left as it is. A bare name or path
indexed straight after the call is bracketed, `(f!)[0]`, because a bracket glued after its
`!` is a verbatim macro body; and one whose line ends at the call while the next line is
deeper is left alone, because the lexer would read that indented line as a macro body.
`.must`, the unwrap spelled as a field, becomes `.must!`, found by
[`retired`](../retired.vlt.md)'s walk, which keeps every `.must` node.

The parser folds a cursor loop, `mut it = xs.into_iter ()` and a `loop` whose first line is
`Some x = it.next () else break`, into one `for` node that holds neither call, so the calls
that make up nine in ten of the compiler's no-argument calls are not call nodes at all.
`cursor_edits` respells them from the folded node instead: the `.into_iter ()` straight
after its source, when the node records one, and the cursor's one `.next ()`, the first in
the loop. `f!` and `f ()` fold alike, so the loop is still one `for` and the gate holds it.

The parser folds a ladder's rows that test one scrutinee into a `match` and keeps only the
first row's spelling in the tree, so one pass respells the first row alone, and the rows
then disagree and the `match` is lost. `rewrite` therefore repeats `pass` until the text
stops changing: once the first row is respelled the rows no longer fold, every row's call
is in the tree, and the next pass respells the rest, after which they fold again.

```voltaic
import std.cell.RefCell

import crate.macro_names.{MacroScope, call_sites, names_a_function}
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate.visit.Pass

pub BANG_CALL : Rewrite = Rewrite
  name: "bang_call"
  ticket: 509
  reads: Reads.Resolver
  gate: GateShape.Identical
  admits: &[]
  run: rewrite

rewrite : &Path -> &str -> Result Rewritten Refusal
rewrite _path text =
  now    = text.to_string!
  rounds = 0
  loop
    next = pass $ &now
    | next == now or rounds == 8 =
      break
    now = next
    rounds += 1
  Ok (Rewritten text: now renames: Vec.new! dropped: Vec.new! manual: Vec.new!)

pass : &str -> Result String Refusal
pass text =
  | voltaic_parser.parse_source text is Ok parsed =
    program = parsed
    cursors = RefCell.new $ Vec.new!
    crate.visit.rewrite_program (&mut program) (Pass.Cursors $ &cursors)
    sites = call_sites $ &mut program
    musts = RefCell.new $ Vec.new!
    crate.visit.rewrite_program (&mut program) (Pass.Retired $ &musts)
    edits : Vec (usize, usize, String) = Vec.new!
    it = cursors.into_inner!.into_iter!
    loop
      Some e = it.next! else break
      edits.extend (cursor_edits (&e) text)
    it = sites.iter!
    loop
      Some pair = it.next! else break
      it1 = pair.1.iter!
      loop
        Some e = it1.next! else break
        | edit_of (&pair.0) e text is Some edit = edits.push edit
    it = musts.into_inner!.into_iter!
    loop
      Some e = it.next! else break
      | must_edit (&e) text is Some edit = edits.push edit
    edits.sort_by_key (edit -> std.cmp.Reverse edit.0)
    edits.dedup!
    mut out = text.to_string!
    it = edits.into_iter!
    loop
      Some edit = it.next! else break
      out.replace_range (edit.0..edit.1) (&edit.2)
    Ok out
  | _                                             = Err (Refusal line: None reason: "the file does not parse, so its calls cannot be found".to_string!)
```

`cursor_edits` is a folded cursor loop's edits, `into_iter_unit` the one for an
`.into_iter ()` after the source, past the `)` of a bracketed one, and `stepped` the one for
the cursor's `.next ()`, which is not a longer name's.

```voltaic
cursor_edits : &Expr -> &str -> Vec (usize, usize, String)
cursor_edits e text = 'done
  Expr.For {
    source,
    cursor,
    into_iter,
    span,
    ..
  } = e else break 'done Vec.new!
  | cursor is Some named =
    from = source.span!.1
    edits : Vec (usize, usize, String) = Vec.new!
    | *into_iter = edits.extend (into_iter_unit text from)
    edits.extend (stepped text (&named.text) from span.1)
    edits
  | _                    = Vec.new!

into_iter_unit : &str -> usize -> Option (usize, usize, String)
into_iter_unit text from =
  rest = text.get (from..text.len!)
  skip =
    | rest.starts_with ')' = 1
    | _                    = 0
  word = ".into_iter ()"
  | not rest[skip..rest.len!].starts_with word = None
  | _                                          =
    start = from + skip
    Some (start + ".into_iter".len!, start + word.len!, "!".to_string!)

stepped : &str -> &str -> usize -> usize -> Option (usize, usize, String)
stepped text cursor from to =
  wanted = format "{cursor}.next ()"
  window = text.get (from..to)
  found  = window.find wanted.as_str!
  at     = from + found
  before = text[0..at].chars!.next_back!
  | before.is_some_and (c -> c.is_alphanumeric! or c == '_') = None
  | _                                                        = Some (at + cursor.len! + ".next".len!, at + wanted.len!, "!".to_string!)
```

`edit_of` is one call's edit: the text from the end of its callee to the end of its `()`
becomes `!`, and for a bare name or path indexed after the call the callee is taken in
too and bracketed. `spaced_unit` finds the `()` and checks that only spaces stand between
it and the callee. `bare_callee` is the name or path a call's callee spells, when
[`macro_names`](../macro_names.vlt.md) reads `name!` as the call, and `opens_a_body`
whether the line ends at the call with a deeper line under it. `must_edit` appends the
`!` to a `.must` that has none.

```voltaic
edit_of : &MacroScope -> &Expr -> &str -> Option (usize, usize, String)
edit_of scope e text =
  | e is Expr.Dot { name, args, .. }    =
    from = name.span.1
    unit = ~spaced_unit text args from

    Some (from, unit?, "!".to_string!)
  | e is Expr.Call { callee, args, .. } =
    from = callee.span!.1
    end  = spaced_unit text args from
    | callee.as_ref! is Expr.Paren { .. } = Some (from, end, "!".to_string!)
    | _                                   =
      named = (~bare_callee scope $ callee.as_ref!)?
      | opens_a_body text end                = None
      | text[end..text.len!].starts_with '[' =
        start = callee.span!.0
        Some (start, end, format "({named}!)")
      | _                                    = Some (from, end, "!".to_string!)
  | _                                   = None

must_edit : &Expr -> &str -> Option (usize, usize, String)
must_edit e text =
  | e is Expr.Field { name, .. } and name.text == "must" and text.get (name.span.1..name.span.1 + 1) != Some "!" = Some (name.span.1, name.span.1, "!".to_string!)
  | _                                                                                                            = None

spaced_unit : &str -> &[Expr] -> usize -> Option usize
spaced_unit text args from =
  | args is [Expr.Unit { span }] =
    between = text.get (from..span.0)
    written = text.get (span.0..span.1)
    | written != "()" or between.is_empty! or not between.chars!.all (c -> c == ' ') = None
    | _                                                                              = Some span.1
  | _                            = None

bare_callee : &MacroScope -> &Expr -> Option String
bare_callee scope callee = 'done
  name =
    | callee is Expr.Ident id          = id.text.clone!
    | callee is Expr.Path { text, .. } = text.clone!
    | _                                =
      break 'done None
  last = (name.rsplit "::").next!.unwrap_or ""
  | not last.chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_') = None
  | names_a_function scope (&name) callee.span!                          = Some name
  | _                                                                    = None

opens_a_body : &str -> usize -> bool
opens_a_body text end =
  rest     = &text[end..text.len!]
  line_end = rest.find '\n'
  | line_end.is_none! = false
  | _                 =
    ends_here = rest[0..line_end.unwrap_or 0].trim!.is_empty!
    start     = (text[0..end].rfind '\n').map_or 0 (at -> at + 1)
    this      = indent_of $ &text[start..end]
    next      = indent_of $ &rest[line_end.unwrap_or 0 + 1..rest.len!]
    ends_here and next > this

indent_of : &str -> usize
indent_of line = (line.chars!.take_while (c -> *c == ' ')).count!
```
