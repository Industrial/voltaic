# Macro calls respelled as function calls

[#510](<../../../../docs/139 - Voltaic 4 Tokens.md#74-the-migrator-rewrite-migrate4macro_call>)
calls a macro the way a function is called, so `name! \-> a \-> b` becomes `name a b`, and
`println! \-> "…"` becomes `print "…"`, which lowers to the same `println!`. It is the first
of the token rewrites to run
([doc 139 §2.2](<../../../../docs/139 - Voltaic 4 Tokens.md#22-order>)): the backslashes it
removes are the ones `migrate4/lambda` would otherwise drop and leave `name! -> a`, which
nothing reads.

`MACRO_CALL` is the registry entry. It reads the resolver's scopes, through
[`macro_names`](../macro_names.vlt.md), and is gated `Identical`: the emitter writes a
macro's arguments without their source brackets, so the brackets the new spelling needs
never reach the Rust. `rewrite` refuses a file that does not parse.

A call is respelled only where the 4.0 reading is certain to be the same macro: its name is
one [`macro_names`](../macro_names.vlt.md) recognises at that site, the call sits on one
line, and it is not Rust's newline-less `print!`, whose 4.0 spelling `std::print` would
write a different path. Everything else keeps its 3.x spelling, which the window still
reads, and the dry run names it: a multi-line argument, a verbatim body, and a macro the
file neither defines nor marks.

```voltaic
import voltaic_ast::Span

import crate::macro_names::{MacroScope, call_sites, is_macro}
import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const MACRO_CALL : Rewrite = Rewrite {
  name = "macro_call",
  ticket = 510,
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
    reason = "the file does not parse, so its macro calls cannot be found".to_string (),
  })
  mut program = parsed
  sites = call_sites $ &mut program
  mut calls : Vec Expr = Vec::new ()
  mut it = sites.iter ()
  loop
    Some pair = it.next () else break
    mut it1 = pair.1.iter ()
    loop
      Some e = it1.next () else break
      | respellable (&pair.0) e text = calls.push (e.clone ())
  Ok $ respelled text $ calls.as_slice ()
```

`respellable` is the test above, for one macro call. `arrowed` says the source spells it
`name!` followed by its arguments, and `one_line` that its span holds no line break.

```voltaic
respellable : &MacroScope -> &Expr -> &str -> bool
respellable scope e text =
  Expr::MacroCall {
    name,
    args,
    span,
  } = e else return false
  !args.is_empty () && name.as_str () != "print" && arrowed text name (*span) && one_line text (*span) && is_macro scope name (*span)

arrowed : &str -> &str -> Span -> bool
arrowed text name span =
  Some spelled = text.get (span.0..span.1) else return false
  (spelled.strip_prefix name).is_some_and (\rest -> rest.starts_with "! ")

one_line : &str -> Span -> bool
one_line text span = (text.get (span.0..span.1)).is_some_and (\s -> !s.contains '\n')
```

`respelled` writes every outermost respellable call into the text, from the last to the
first so the earlier spans stay valid. `spelled_call` is one call's new spelling: its name,
`println` written `print`, and each argument after a space. `spelled_within` is the source
of a span with the respellable calls inside it respelled, which is what lets
`vec! \-> vec! \-> true` become `vec (vec true)`, and `atomic` says whether an argument can
stand juxtaposed without brackets. A list is not one: a spaced `[` after any operand is an
index, so `assert_eq ys [1, 2]` would index `ys`, and the list is written `([1, 2])`.
`rewrite` repeats `pass` until the text stops changing, for the reason
[`bang_call`](bang_call.vlt.md) gives: a folded ladder hides every row but the first.

```voltaic
respelled : &str -> &[Expr] -> String
respelled text calls =
  outer : Vec (&Expr) = (calls.iter ().filter (\e -> !calls.iter ().any (\o -> strictly_inside (e.span ()) $ o.span ()))).collect ()
  mut sorted          = outer
  sorted.sort_by_key (\e -> std::cmp::Reverse (e.span ().0))
  mut out = text.to_string ()
  mut it = sorted.into_iter ()
  loop
    Some e = it.next () else break
    span = e.span ()
    out.replace_range (span.0..span.1) (&spelled_call text e calls)
  out

strictly_inside : Span -> Span -> bool
strictly_inside inner outer = outer.0 <= inner.0 && inner.1 <= outer.1 && inner != outer

spelled_call : &str -> &Expr -> &[Expr] -> String
spelled_call text e calls =
  Expr::MacroCall {
    name,
    args,
    ..
  } = e else return String::new ()
  mut out =
    | name.as_str () == "println" = "print".to_string ()
    | _                           = name.clone ()
  mut it = args.iter ()
  loop
    Some arg = it.next () else break
    inner = spelled_within text (arg.span ()) calls
    out.push ' '
    | atomic arg = out.push_str (&inner)
    | _          = out.push_str (&format! \-> "({inner})")
  out

spelled_within : &str -> Span -> &[Expr] -> String
spelled_within text span calls =
  inner : Vec Expr = (calls.iter ().filter (\e -> strictly_inside (e.span ()) span || e.span () == span)).cloned ().collect ()
  | inner.iter ().any (\e -> e.span () == span) =
    Some whole = inner.iter ().find (\e -> e.span () == span) else return String::new ()
    return spelled_call text whole calls
  local = respelled text $ inner.as_slice ()
  shift = local.len () as isize - text.len () as isize
  end   = (span.1 as isize + shift) as usize
  local[span.0..end].to_string ()

atomic : &Expr -> bool
atomic (Expr::Ident _ or Expr::Path { .. } or Expr::Num { .. } or Expr::StrLit { .. } or Expr::StrInterp { .. } or Expr::Char { .. } or Expr::Bool { .. } or Expr::Unit { .. } or Expr::Paren { .. } or Expr::Tuple { .. } or Expr::MacroVerbatim { .. }) = true
atomic (Expr::Field { recv, .. }) = atomic $ recv.as_ref ()
atomic (Expr::MacroCall { args, .. }) = args.is_empty ()
atomic _ = false
```
