# The implied subject

A refinement on a field may name the refined value's own members bare: `len > 0` means
`self.len > 0`. `imply_subject` rewrites the bare member names into fields of the subject,
for the parser, and `elide_subject` does the reverse, for the formatter, so the formatter
prints the short form. `is_member` decides what counts as a member name: a lowercase name
that is not `self` and not bound locally.
[Doc 95 §10.6](<../../../docs/95 - 97 - Refinements.md#106-the-surface-and-the-stage>)
is the design.

```voltaic
import crate.{Expr, Ident}

pub imply_subject : &Ident -> &[String] -> &mut Expr -> ()
imply_subject subject bound e = rewritten subject bound true e

pub elide_subject : &Ident -> &[String] -> &mut Expr -> ()
elide_subject subject bound e = rewritten subject bound false e

pub is_member : &str -> &[String] -> bool
is_member name bound = name.chars!.next!.is_some_and (c -> c.is_ascii_lowercase!) and name != "self" and not bound.iter!.any (b -> b == name)
```

`rewritten` is the walk both use, descending through calls, method calls, operators,
indexing, fields, prefix operators and parentheses. A call's callee is left alone when it
is a plain name, so a function call is not turned into a field. A bare `len!`, which the
parser reads as a macro call with nothing after it, is the no-argument call of a member,
`self.len!`, and `bang_unit` is how the way back knows a method call was spelled with `!`
(Q7 of [doc 138 §6.2](<../../../docs/138 - Voltaic 4 Plan of Plans.md#62-surface-batch-0-a>)).

```voltaic
names_subject : &Expr -> &Ident -> bool
names_subject (Expr.Ident name) subject = name.text == subject.text
names_subject _ _ = false

is_name : &Expr -> bool
is_name (Expr.Ident _) = true
is_name _ = false

bang_unit : &[Expr] -> bool
bang_unit args =
  | args is [Expr.Unit { span }] = span.1 == span.0 + 1
  | _                            = false

rewritten : &Ident -> &[String] -> bool -> &mut Expr -> ()
rewritten subject bound forward e =
  | forward and e is Expr.Ident name and is_member (&name.text) bound                                                                                   =
    member = name.clone!
    *e = Expr.Field
      recv: Box.new $ Expr.Ident (Ident text: subject.text.clone! span: member.span)
      span: member.span
      name: member
    ()
  | not forward and e is Expr.Field { recv, name, .. } and names_subject recv.as_ref! subject and is_member (&name.text) bound                          =
    member = name.clone!
    *e = Expr.Ident member
    ()
  | forward and e is Expr.MacroCall { name, args, span } and args.is_empty! and is_member name bound                                                    =
    at = *span
    *e = Expr.Dot
      recv: Box.new $ Expr.Ident (Ident text: subject.text.clone! span: at)
      name: Ident text: name.clone! span: (at.0, at.1 - 1)
      args: vec (Expr.Unit span: (at.1 - 1, at.1))
      span: at
    ()
  | not forward and e is Expr.Dot { recv, name, args, span } and names_subject recv.as_ref! subject and is_member (&name.text) bound and bang_unit args =
    *e = Expr.MacroCall
      name: name.text.clone!
      args: Vec.new!
      span: *span
    ()
  | e is Expr.Call { callee, args, .. }                                                                                                                 =
    | not is_name callee.as_ref! = rewritten subject bound forward callee
    it = args.iter_mut!
    loop
      Some arg = it.next! else break
      rewritten subject bound forward arg
    ()
  | e is Expr.Dot { recv, args, .. }                                                                                                                    =
    rewritten subject bound forward recv
    it = args.iter_mut!
    loop
      Some arg = it.next! else break
      rewritten subject bound forward arg
    ()
  | e is Expr.Binary { lhs, rhs, .. }                                                                                                                   =
    rewritten subject bound forward lhs
    rewritten subject bound forward rhs
  | e is Expr.Index { recv, index, .. }                                                                                                                 =
    rewritten subject bound forward recv
    rewritten subject bound forward index
  | e is Expr.Field { recv, .. }                                                                                                                        = rewritten subject bound forward recv
  | e is Expr.Unary { operand, .. }                                                                                                                     = rewritten subject bound forward operand
  | e is Expr.Paren { inner, .. }                                                                                                                       = rewritten subject bound forward inner
  | _                                                                                                                                                   = ()
```
