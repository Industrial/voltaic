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
line or only its last argument runs below it, and it is not Rust's newline-less `print!`,
whose 4.0 spelling `std.print` writes the path `std::print!` and so a different Rust line.
Everything else keeps its 3.x spelling, which the window still reads, and the dry run names
it: a verbatim body, a `print!`, and a macro the file neither defines nor marks.

```voltaic
import voltaic_ast.Span

import crate.macro_names.{MacroScope, call_sites, is_macro}
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub MACRO_CALL : Rewrite = Rewrite
  name: "macro_call"
  ticket: 510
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
pass text = 'done
  Ok parsed = voltaic_parser.parse_source text else break 'done Err (Refusal
    line: None
    reason: "the file does not parse, so its macro calls cannot be found".to_string!)
  program          = parsed
  sites            = call_sites $ &mut program
  calls : Vec Expr = Vec.new!
  it = sites.iter!
  loop
    Some pair = it.next! else break
    it1 = pair.1.iter!
    loop
      Some e = it1.next! else break
      | respellable (&pair.0) e text = calls.push e.clone!
  Ok $ respelled text $ calls.as_slice!
```

`respellable` is the test above, for one macro call. `arrowed` says the source spells it
`name!` followed by its arguments, and `laid_out` that every argument before the last
starts on the call's line; the last may run onto the lines below. One that starts beneath
the call, the indented block of `loud! \->`, is `below`, and is written after `$`, which
takes the block on the next line (`loud $`); one that only continues there, a braced
construction, is bracketed like any argument that is not an atom.

```voltaic
respellable : &MacroScope -> &Expr -> &str -> bool
respellable scope e text = 'done
  Expr::MacroCall {
    name,
    args,
    span,
  } = e else break 'done false
  not args.is_empty! and name.as_str! != "print" and arrowed text name (*span) and laid_out text args.as_slice! (*span) and is_macro scope name (*span)

arrowed : &str -> &str -> Span -> bool
arrowed text name span =
  | text.get (span.0..span.1) is Some spelled = (spelled.strip_prefix name).is_some_and (rest -> rest.starts_with "! ")
  | _                                         = false

laid_out : &str -> &[Expr] -> Span -> bool
laid_out text args span =
  | args.last! is Some last = (text.get (span.0..last.span!.0)).is_some_and (head -> not head.trim_end!.contains '\n')
  | _                       = false

below : &str -> &Expr -> bool
below text arg =
  before = text[0..arg.span!.0].trim_end_matches ' '
  before.ends_with '\n' or (text.get (arg.span!.0..arg.span!.1)).is_some_and (s -> (s.trim_start_matches ' ').starts_with '\n')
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
  outer : Vec (&Expr) = (calls.iter!.filter (e -> not calls.iter!.any (o -> strictly_inside e.span! $ o.span!))).collect!
  sorted = outer
  sorted.sort_by_key (e -> std.cmp.Reverse (e.span!.0))
  out = text.to_string!
  it = sorted.into_iter!
  loop
    Some e = it.next! else break
    span = e.span!
    out.replace_range (span.0..span.1) (&spelled_call text e calls)
  out

strictly_inside : Span -> Span -> bool
strictly_inside inner outer = outer.0 <= inner.0 and inner.1 <= outer.1 and inner != outer

spelled_call : &str -> &Expr -> &[Expr] -> String
spelled_call text e calls = 'done
  Expr::MacroCall {
    name,
    args,
    ..
  } = e else break 'done String.new!
  out =
    | name.as_str! == "println" = "print".to_string!
    | _                         = name.clone!
  it = args.iter!
  loop
    Some arg = it.next! else break
    inner = spelled_within text arg.span! calls
    gap   = &text[text[0..arg.span!.0].trim_end!.len!..arg.span!.0]
    | below text arg = out.push_str (&format " ${gap}{inner}")
    | atomic arg     = out.push_str (&format " {inner}")
    | _              = out.push_str (&format " ({inner})")
  out

spelled_within : &str -> Span -> &[Expr] -> String
spelled_within text span calls =
  inner : Vec Expr = (calls.iter!.filter (e -> strictly_inside e.span! span or e.span! == span)).cloned!.collect!
  | inner.iter!.any (e -> e.span! == span) =
    | inner.iter!.find (e -> e.span! == span) is Some whole = spelled_call text whole calls
    | _                                                     = String.new!
  | _                                      =
    local = respelled text $ inner.as_slice!
    shift = local.len! as isize - text.len! as isize
    end   = (span.1 as isize + shift) as usize
    local[span.0..end].to_string!

atomic : &Expr -> bool
atomic (Expr.Ident _ or Expr.Path { .. } or Expr.Num { .. } or Expr.StrLit { .. } or Expr.StrInterp { .. } or Expr.Char { .. } or Expr.Bool { .. } or Expr.Unit { .. } or Expr.Paren { .. } or Expr.Tuple { .. } or Expr.MacroVerbatim { .. }) = true
atomic (Expr.Field { recv, .. }) = atomic $ recv.as_ref!
atomic (Expr.MacroCall { args, .. }) = args.is_empty!
atomic _ = false
```
