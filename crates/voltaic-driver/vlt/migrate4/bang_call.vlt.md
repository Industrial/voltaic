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
callee is a `.member`, a bracketed expression, or a name or path that
[`macro_names`](../macro_names.vlt.md) knows is a function: a bare `name!` it cannot place
keeps the 3.x reading, a macro call, in the window. A bare name or path indexed straight
after the call is bracketed, `(f!)[0]`, because a bracket glued after its `!` is a verbatim
macro body; and one whose line ends at the call while the next line is deeper is left
alone, because the lexer would read that indented line as a macro body.

The parser folds a ladder's rows that test one scrutinee into a `match` and keeps only the
first row's spelling in the tree, so one pass respells the first row alone, and the rows
then disagree and the `match` is lost. `rewrite` therefore repeats `pass` until the text
stops changing: once the first row is respelled the rows no longer fold, every row's call
is in the tree, and the next pass respells the rest, after which they fold again.

```voltaic
import crate::macro_names::{MacroScope, call_sites, names_a_function}
import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const BANG_CALL : Rewrite = Rewrite {
  name = "bang_call",
  ticket = 509,
  reads = Reads::Resolver,
  gate = GateShape::Identical,
  admits = &[],
  run = rewrite,
}

rewrite : &Path -> &str -> Result Rewritten Refusal
rewrite _path text =
  mut now    = text.to_string ()
  mut rounds = 0
  loop
    next = (pass $ &now)?
    | next == now || rounds == 8 =
      break
    now := next
    rounds += 1
  Ok (Rewritten {
    text = now,
    renames = Vec::new (),
    dropped = Vec::new (),
  })

pass : &str -> Result String Refusal
pass text =
  Ok parsed = voltaic_parser::parse_source text else return Err (Refusal {
    line = None,
    reason = "the file does not parse, so its calls cannot be found".to_string (),
  })
  mut program = parsed
  sites = call_sites $ &mut program
  mut edits : Vec (usize, usize, String) = Vec::new ()
  mut it = sites.iter ()
  loop
    Some pair = it.next () else break
    mut it1 = pair.1.iter ()
    loop
      Some e = it1.next () else break
      | edit_of (&pair.0) e text is Some edit = edits.push edit
  edits.sort_by_key (\edit -> std::cmp::Reverse edit.0)
  edits.dedup ()
  mut out = text.to_string ()
  mut it = edits.into_iter ()
  loop
    Some edit = it.next () else break
    out.replace_range (edit.0..edit.1) (&edit.2)
  Ok out
```

`edit_of` is one call's edit: the text from the end of its callee to the end of its `()`
becomes `!`, and for a bare name or path indexed after the call the callee is taken in
too and bracketed. `spaced_unit` finds the `()` and checks that only spaces stand between
it and the callee. `bare_callee` is the name or path a call's callee spells, when
[`macro_names`](../macro_names.vlt.md) reads `name!` as the call, and `opens_a_body`
whether the line ends at the call with a deeper line under it.

```voltaic
edit_of : &MacroScope -> &Expr -> &str -> Option (usize, usize, String)
edit_of scope e text =
  | e is Expr::Dot { name, args, .. }    =
    from = name.span.1
    unit = spaced_unit text args from

    Some (from, unit?, "!".to_string ())
  | e is Expr::Call { callee, args, .. } =
    from = callee.span ().1
    end  = (spaced_unit text args from)?
    | callee.as_ref () is Expr::Paren { .. } =
      return Some (from, end, "!".to_string ())
    named = (bare_callee scope $ callee.as_ref ())?
    | opens_a_body text end =
      return None

    | text[end..text.len ()].starts_with '[' =
      start = callee.span ().0
      return Some (start, end, format! \-> "({named}!)")
    Some (from, end, "!".to_string ())
  | _                                    = None

spaced_unit : &str -> &[Expr] -> usize -> Option usize
spaced_unit text args from =
  [Expr::Unit { span }] = args else return None
  between = (text.get (from..span.0))?
  written = (text.get (span.0..span.1))?
  | written != "()" || between.is_empty () || !between.chars ().all (\c -> c == ' ') =
    return None
  Some span.1

bare_callee : &MacroScope -> &Expr -> Option String
bare_callee scope callee =
  name =
    | callee is Expr::Ident id          = id.text.clone ()
    | callee is Expr::Path { text, .. } = text.clone ()
    | _                                 =
      return None
  | names_a_function scope (&name) (callee.span ()) = Some name
  | _                                               = None

opens_a_body : &str -> usize -> bool
opens_a_body text end =
  rest     = &text[end..text.len ()]
  line_end = rest.find '\n'
  | line_end.is_none () =
    return false
  ends_here = rest[0..line_end.unwrap_or 0].trim ().is_empty ()
  start     = (text[0..end].rfind '\n').map_or 0 (\at -> at + 1)
  this      = indent_of $ &text[start..end]
  next      = indent_of $ &rest[line_end.unwrap_or 0 + 1..rest.len ()]
  ends_here && next > this

indent_of : &str -> usize
indent_of line = (line.chars ().take_while (\c -> *c == ' ')).count ()
```
