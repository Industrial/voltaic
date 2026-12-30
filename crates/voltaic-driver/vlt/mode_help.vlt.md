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
import voltaic_ast.Span

pub mode_help : &Program -> voltaic_diag.Diagnostic -> voltaic_diag.Diagnostic
mode_help program found =
  | found.help.is_some! = found
  | _                   =
    code  = found.code.text!
    calls = crate.borrow.calls_of program
    shown = found
    | code == "E0308" and shown.message.contains "expected `&" and argument_at calls.as_slice! shown.span is Some pair and not signed_here program (&pair.0) =
      shown.help = Some $ format "Voltaic could not see `{pair.0}`'s parameter type, so `{pair.1}` is passed as written; write `&{pair.1}`"
    | code == "E0382" and quoted (&shown.message) is Some name and moved_by calls.as_slice! (&name) shown.span.0 is Some callee                              =
      shown.help = Some $ format "`{callee}` takes `{name}` by value; pass `&{name}` if `{callee}` can take a borrow, or `{name}@clone` to copy it"
    | code == "E0596" and quoted (&shown.message) is Some name and receiver_at calls.as_slice! (&name) shown.span is Some method                             =
      shown.help = Some $ format "Voltaic could not see that `{method}` mutates `{name}`; write `{name}@unique.{method}!`, or import the method's signature"
    | code == "E0373" and quoted (&shown.message) is Some name and keeper_at calls.as_slice! shown.span is Some callee                                       =
      shown.help = Some $ format "Voltaic could not see that `{callee}` keeps this closure; mark a capture `{name}@owned`, or import `{callee}`'s signature"
    | code == "E0373" and quoted (&shown.message) is Some name                                                                                               =
      shown.help = Some $ format "mark a capture `{name}@owned` to make this closure own it"
    | code == "E0384" and quoted (&shown.message) is Some name                                                                                               =
      shown.help = Some $ format "Voltaic did not see this assignment make `{name}` mutable; write `{name}@unique` where it is mutated, or rebind it with a new name"
    | _                                                                                                                                                      = ()
    shown

quoted : &str -> Option String
quoted message =
  after = (message.split_once '`').1
  Some $ (after.split_once '`').0.to_string!

argument_at : &[Expr] -> Span -> Option (String, String)
argument_at calls at = 'done
  it = calls.iter!
  loop
    Some call = it.next! else break
    | call is Expr.Call { callee, args, .. } and callee.as_ref! is Expr.Ident named =
      each = args.iter!
      loop
        Some arg = each.next! else break
        | arg is Expr.Ident id and crate.borrow.within at arg.span! =
          break 'done Some (named.text.clone!, id.text.clone!)
  None

signed_here : &Program -> &str -> bool
signed_here program name = program.items.iter!.any (item -> signs item name)

signs : &Item -> &str -> bool
signs (Item.Fn f) name = f.owner.is_none! and f.name.text == name and f.sig.params.iter!.all (p -> p.ty.is_some!)
signs _ _ = false

moved_by : &[Expr] -> &str -> usize -> Option String
moved_by calls name before = 'done
  it = calls.iter!
  loop
    Some call = it.next! else break
    | call is Expr.Call { callee, args, span, .. } and callee.as_ref! is Expr.Ident named and span.1 <= before and args.iter!.any (a -> names a name) =
      break 'done Some $ named.text.clone!
  None

keeper_at : &[Expr] -> Span -> Option String
keeper_at calls at = 'done
  it = calls.iter!
  loop
    Some call = it.next! else break
    | call is Expr.Call { callee, args, .. } =
      name : Option String =
        | callee.as_ref! is Expr.Ident id          = Some id.text.clone!
        | callee.as_ref! is Expr.Path { text, .. } = Some text.clone!
        | _                                        = None
      | name is Some name and args.iter!.any (a -> crate.borrow.within at $ a.span!) =
        break 'done Some name
  None

names : &Expr -> &str -> bool
names (Expr.Ident id) name = id.text == name
names _ _ = false

receiver_at : &[Expr] -> &str -> Span -> Option String
receiver_at calls name at = 'done
  it = calls.iter!
  loop
    Some call = it.next! else break
    | call is Expr.Dot { recv, name = method, span, .. } and recv.as_ref! is Expr.Ident id and id.text == name and (crate.borrow.within at (*span) or crate.borrow.within (*span) at) =
      break 'done Some $ method.text.clone!
  None
```

