# The implied subject

A refinement on a field may name the refined value's own members bare: `len > 0` means
`self.len > 0`. `imply_subject` rewrites the bare member names into fields of the subject,
for the parser, and `elide_subject` does the reverse, for the formatter, so the formatter
prints the short form. `is_member` decides what counts as a member name: a lowercase name
that is not `self` and not bound locally.
[Doc 95 §10.6](<../../../docs/95 - 97 - Refinements.md#106-the-surface-and-the-stage>)
is the design.

```voltaic
import crate::{Expr, Ident}

pub imply_subject : &Ident -> &[String] -> &mut Expr -> ()
imply_subject subject bound e = rewritten subject bound true e

pub elide_subject : &Ident -> &[String] -> &mut Expr -> ()
elide_subject subject bound e = rewritten subject bound false e

pub is_member : &str -> &[String] -> bool
is_member name bound = name.chars ().next ().is_some_and (\c -> c.is_ascii_lowercase ()) && name != "self" && !bound.iter ().any (\b -> b == name)
```

`rewritten` is the walk both use, descending through calls, method calls, operators,
indexing, fields, prefix operators and parentheses. A call's callee is left alone when it
is a plain name, so a function call is not turned into a field.

```voltaic
names_subject : &Expr -> &Ident -> bool
names_subject (Expr::Ident name) subject = name.text == subject.text
names_subject _ _ = false

is_name : &Expr -> bool
is_name (Expr::Ident _) = true
is_name _ = false

rewritten : &Ident -> &[String] -> bool -> &mut Expr -> ()
rewritten subject bound forward e =
  | forward && e is Expr::Ident name && is_member (&name.text) bound                                                          =
    member = name.clone ()
    *e := Expr::Field {
      recv = Box::new $ Expr::Ident (Ident {
        text = subject.text.clone (),
        span = member.span,
      }),
      span = member.span,
      name = member,
    }
    ()
  | !forward && e is Expr::Field { recv, name, .. } && names_subject (recv.as_ref ()) subject && is_member (&name.text) bound =
    member = name.clone ()
    *e := Expr::Ident member
    ()
  | e is Expr::Call { callee, args, .. }                                                                                      =
    | !is_name (callee.as_ref ()) = rewritten subject bound forward callee
    mut it = args.iter_mut ()
    loop
      Some arg = it.next () else break
      rewritten subject bound forward arg
    ()
  | e is Expr::Dot { recv, args, .. }                                                                                         =
    rewritten subject bound forward recv
    mut it = args.iter_mut ()
    loop
      Some arg = it.next () else break
      rewritten subject bound forward arg
    ()
  | e is Expr::Binary { lhs, rhs, .. }                                                                                        =
    rewritten subject bound forward lhs
    rewritten subject bound forward rhs
  | e is Expr::Index { recv, index, .. }                                                                                      =
    rewritten subject bound forward recv
    rewritten subject bound forward index
  | e is Expr::Field { recv, .. }                                                                                             = rewritten subject bound forward recv
  | e is Expr::Unary { operand, .. }                                                                                          = rewritten subject bound forward operand
  | e is Expr::Paren { inner, .. }                                                                                            = rewritten subject bound forward inner
  | _                                                                                                                         = ()
  ()
```
