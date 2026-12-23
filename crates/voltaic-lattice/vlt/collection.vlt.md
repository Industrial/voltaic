# Vector literals

A vector built from a list of elements has the type `Vec T`, where `T` is the one type
every element shares. This module recognises the two spellings of such a vector and
gives it that type; the rule is
[doc 92 §14](<../../../docs/92 - 94 - The Lattice Crate.md#14-constructor-and-vector-results-industrialvoltaic585-2026-12-21>).

```voltaic
import voltaic_ast::Expr

import crate::constraint::Obligation
import crate::reason::Reason
import crate::scope::Scope
import crate::store::Store
import crate::ty::Ty
```

`vector_source` returns the elements of a vector literal: the arguments of a `vec!`
call, or the list passed to `Vec::from`, read through `listed`, which looks through
parentheses to a list literal. Any other expression is not a vector literal.

```voltaic
pub(crate) vector_source : &Expr -> Option (&[Expr])
vector_source e =
  | e is Expr::MacroCall { name, args, .. } && name.trim_end_matches '!' == "vec"                                                  = Some $ args.as_slice ()
  | e is Expr::Call { callee, args, .. } && args.len () == 1 && callee.as_ref () is Expr::Path { text, .. } && text == "Vec::from" = listed $ &args[0]
  | _                                                                                                                              = None

listed : &Expr -> Option (&[Expr])
listed (Expr::Paren { inner, .. }) = listed inner
listed (Expr::List { items, .. }) = Some $ items.as_slice ()
listed _ = None
```

`vector_type` takes a fresh hole for the element type, generates the type of each
element and requires it to unify with that hole, with the element's span and the reason
`ElementOf`, and answers `Vec` applied to the hole.

```voltaic
pub(crate) vector_type : &[Expr] -> &mut Store -> &Scope -> Ty
vector_type items store env =
  element = store.fresh_hole ()
  mut it = items.iter ()
  loop
    Some item = it.next () else break
    seen = crate::generate::expr_type item store env
    store.require (Obligation::Unify {
      left = element.clone (),
      right = seen,
    }) (item.span ()) Reason::ElementOf
  Ty::applied "Vec" (vec! \-> element)
```
