# Rust a verifier can follow

`voltaic build` for a verifier emits the same program in a plainer shape. `verifiable`
makes two changes to every function: iterator chains become loops
([`unchain`](unchain.vlt.md)), and each `?` becomes an explicit `match` that returns
early, since the `?` operator's desugaring is harder on a model checker.
[doc 123, Verifier Export](<../../../docs/123 - 125 - Verifier Export.md>) is the design.

A `Flavour` says which `match` to write, from the function's return type.

```voltaic
import voltaic_ast::Span

import crate::visit::rewrite_fn

const HELD : &str = "__vlt_held"
const FAILED : &str = "__vlt_failed"

@derive Debug Clone Copy PartialEq Eq
pub data Flavour
  = Optional
  | Fallible
```

`lower_fn` rewrites one function, and only when its return type is written as an
`Option` or a `Result`.

```voltaic
pub verifiable : &mut Program -> ()
verifiable program =
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f           = lower_fn f
    | item is Item::Instance block =
      mut it1 = block.members.iter_mut ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f = lower_fn f
      ()
    | _                            = ()
  ()

lower_fn : &mut FnDecl -> ()
lower_fn f =
  crate::unchain::unchain_fn f
  Some flavour = flavour_of f else return ()
  rewrite_fn f (Pass::Verifiable flavour)
  ()

pub(crate) flavour_of : &FnDecl -> Option Flavour
flavour_of f =
  ret  = f.sig.ret.as_ref ()?
  text = ret.text.trim ()
  | text.starts_with "Option<" =
    return Some Flavour::Optional

  | text.starts_with "Result<" =
    return Some Flavour::Fallible
  None
```

`is_boundary` names the expressions a `?` does not propagate out of, which the
traversal does not enter. `lower_try` replaces one `?`: `option_match` returns `None`
on absence and `result_match` returns the error converted with `From`.

```voltaic
pub(crate) is_boundary : &Expr -> bool
is_boundary (Expr::Lambda { .. } or Expr::TryBlock { .. } or Expr::AsyncBlock { .. } or Expr::Item { .. }) = true
is_boundary (Expr::BindBlock { .. } or Expr::Do { .. } or Expr::Comprehension { .. } or Expr::Section { .. }) = true
is_boundary _ = false

pub(crate) lower_try : &mut Expr -> Flavour -> ()
lower_try e flavour =
  Expr::Try {
    inner,
    span,
  } = e else return ()
  at = *span
  held = std::mem::replace (inner.as_mut ()) (Expr::Unit {
    span = at,
  })
  *e :=
    | flavour is Flavour::Optional = option_match held at
    | flavour is Flavour::Fallible = result_match held at
  ()

option_match : Expr -> Span -> Expr
option_match held at =
  kept = arm (applied "Some" HELD at) (named HELD at) at
  left = arm (Pattern::Binding $ ident "None" at) (returned (named "None" at) at) at
  arms : Vec CaseArm = vec! \-> kept \-> left
  Expr::Case {
    scrutinee = Box::new held,
    arms,
    span = at,
  }

result_match : Expr -> Span -> Expr
result_match held at =
  converted = call (Expr::Path {
    text = "From::from".to_string (),
    span = at,
  }) (named FAILED at) at
  kept = arm (applied "Ok" HELD at) (named HELD at) at
  left = arm (applied "Err" FAILED at) (returned (call (named "Err" at) converted at) at) at
  arms : Vec CaseArm = vec! \-> kept \-> left
  Expr::Case {
    scrutinee = Box::new held,
    arms,
    span = at,
  }
```

Syntax builders.

```voltaic
ident : &str -> Span -> Ident
ident text at = Ident {
  text = text.to_string (),
  span = at,
}

named : &str -> Span -> Expr
named text at = Expr::Ident $ ident text at

call : Expr -> Expr -> Span -> Expr
call callee argument at =
  args : Vec Expr = vec! \-> argument
  Expr::Call {
    callee = Box::new callee,
    args,
    is_dollar = false,
    span = at,
  }

returned : Expr -> Span -> Expr
returned value at = Expr::Return {
  value = Some $ Box::new value,
  span = at,
}

applied : &str -> &str -> Span -> Pattern
applied constructor binder at =
  args : Vec Pattern = vec! \-> Pattern::Binding $ ident binder at
  Pattern::Apply {
    path = constructor.to_string (),
    args,
    span = at,
  }

arm : Pattern -> Expr -> Span -> CaseArm
arm pattern body at = CaseArm {
  pattern,
  ty = None,
  r#guard = None,
  body,
  span = at,
  leading = Vec::new (),
  trailing = None,
}
```
