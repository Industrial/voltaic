# Help for what the inferences could not see

Where Voltaic could not see a fact, it writes the source as it is and rustc's error is the
verdict ([doc 141 §2](<../../../docs/140 - 141 - What Is Implicit.md#2-the-shape-every-inference-takes>)).
`mode_help` adds the sentence that names the escape hatch, on a diagnostic rustc reported
without help of its own:

- `E0308` on a bare name passed to a callee this file does not sign: the parameter type
  was not visible, so the argument was passed as written (doc 141 §6.5);
- `E0382` on a name an earlier call took by value: the call is named, with the borrow or
  the `@clone` that keeps the value, never a clone inserted (§6.2);
- `E0596` on a method call whose receiver had to be mutable: the method's receiver mode
  was not visible, so no `mut` was inferred (§4.2); and `E0384` on an assignment to a
  binding not made `mut`;
- `E0373` on a closure that outlives a capture it borrows: Voltaic could not see that the
  callee keeps it, so no `move` was inferred, and `x@owned` makes the closure own the capture
  (§8.2).

`argument_at` finds the call with a bare name as an argument at the diagnostic's span,
`moved_by` the first call before it that passes the moved name bare, and `receiver_at`
the method called on a name at the span, and `keeper_at` the callee of a call with an
argument at the span.

```voltaic
import voltaic_ast::Span

pub mode_help : &Program -> voltaic_diag::Diagnostic -> voltaic_diag::Diagnostic
mode_help program found =
  | found.help.is_some () =
    return found
  code      = found.code.text ()
  calls     = crate::borrow::calls_of program
  mut shown = found
  | code == "E0308" && shown.message.contains "expected `&" && argument_at (calls.as_slice ()) shown.span is Some pair && !signed_here program (&pair.0) = shown.help := Some $ format! \-> "Voltaic could not see `{pair.0}`'s parameter type, so `{pair.1}` is passed as written; write `&{pair.1}`"
  | code == "E0382" && quoted (&shown.message) is Some name && moved_by (calls.as_slice ()) (&name) shown.span.0 is Some callee                          = shown.help := Some $ format! \-> "`{callee}` takes `{name}` by value; pass `&{name}` if `{callee}` can take a borrow, or `{name}@clone` to copy it"
  | code == "E0596" && quoted (&shown.message) is Some name && receiver_at (calls.as_slice ()) (&name) shown.span is Some method                         = shown.help := Some $ format! \-> "Voltaic could not see that `{method}` mutates `{name}`; write `{name}@unique.{method}!`, or import the method's signature"
  | code == "E0373" && quoted (&shown.message) is Some name && keeper_at (calls.as_slice ()) shown.span is Some callee                                   = shown.help := Some $ format! \-> "Voltaic could not see that `{callee}` keeps this closure; mark a capture `{name}@owned`, or import `{callee}`'s signature"
  | code == "E0373" && quoted (&shown.message) is Some name                                                                                              = shown.help := Some $ format! \-> "mark a capture `{name}@owned` to make this closure own it"
  | code == "E0384" && quoted (&shown.message) is Some name                                                                                              = shown.help := Some $ format! \-> "Voltaic did not see this assignment make `{name}` mutable; write `{name}@unique` where it is mutated, or rebind it with a new name"
  | _                                                                                                                                                    = ()
  shown

quoted : &str -> Option String
quoted message =
  after = (message.split_once '`')? .1
  Some $ (after.split_once '`')? .0.to_string ()

argument_at : &[Expr] -> Span -> Option (String, String)
argument_at calls at =
  mut it = calls.iter ()
  loop
    Some call = it.next () else break
    Expr::Call {
      callee,
      args,
      ..
    } = call else continue
    Expr::Ident named = callee.as_ref () else continue
    mut each = args.iter ()
    loop
      Some arg = each.next () else break
      | arg is Expr::Ident id && crate::borrow::within at (arg.span ()) =
        return Some (named.text.clone (), id.text.clone ())
  None

signed_here : &Program -> &str -> bool
signed_here program name = program.items.iter ().any (\item -> signs item name)

signs : &Item -> &str -> bool
signs (Item::Fn f) name = f.owner.is_none () && f.name.text == name && f.sig.params.iter ().all (\p -> p.ty.is_some ())
signs _ _ = false

moved_by : &[Expr] -> &str -> usize -> Option String
moved_by calls name before =
  mut it = calls.iter ()
  loop
    Some call = it.next () else break
    Expr::Call {
      callee,
      args,
      span,
      ..
    } = call else continue
    Expr::Ident named = callee.as_ref () else continue
    | span.1 <= before && args.iter ().any (\a -> names a name) =
      return Some $ named.text.clone ()
  None

keeper_at : &[Expr] -> Span -> Option String
keeper_at calls at =
  mut it = calls.iter ()
  loop
    Some call = it.next () else break
    Expr::Call {
      callee,
      args,
      ..
    } = call else continue
    name =
      | callee.as_ref () is Expr::Ident id          = id.text.clone ()
      | callee.as_ref () is Expr::Path { text, .. } = text.clone ()
      | _                                           =
        continue
    | args.iter ().any (\a -> crate::borrow::within at $ a.span ()) =
      return Some name
  None

names : &Expr -> &str -> bool
names (Expr::Ident id) name = id.text == name
names _ _ = false

receiver_at : &[Expr] -> &str -> Span -> Option String
receiver_at calls name at =
  mut it = calls.iter ()
  loop
    Some call = it.next () else break
    Expr::Dot {
      recv,
      name = method,
      span,
      ..
    } = call else continue
    | recv.as_ref () is Expr::Ident id && id.text == name && (crate::borrow::within at (*span) || crate::borrow::within (*span) at) =
      return Some $ method.text.clone ()
  None
```

