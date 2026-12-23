# The types of macro calls

A macro call has no signature Lattice can read, so the few macros whose result is known
are typed here. Every argument is still walked, so the expressions inside a macro call
are typed like any other.

```voltaic
@!voltaic::propagate

import voltaic_ast::{Expr, Span}

import crate::constraint::Obligation
import crate::generate::expr_type
import crate::generate_nested::str_ref
import crate::reason::Reason
import crate::scope::Scope
import crate::store::Store
import crate::ty::Ty
```

`format!`, `concat!` and `stringify!` are the text macros. `format!` gives a `String`;
the other two give a `&str`, built by `str_ref`.

```voltaic
pub(crate) is_text_macro : &str -> bool
is_text_macro name = name == "format" || name == "concat" || name == "stringify"

pub(crate) text_macro_type : &str -> Ty
text_macro_type name =
  | name == "format" = return Ty::named "String"
  str_ref ()
```

`macro_type` generates the type of each argument first. A text macro then answers its
text type. A `vec!` takes a fresh hole for the element, requires every argument's type
to unify with it, and answers `Vec` of that hole. Any other macro answers a fresh hole,
which the rest of the program may settle.

```voltaic
pub(crate) macro_type : &str -> &[Expr] -> &mut Store -> &Scope -> Ty
macro_type name args store env =
  mut seen : Vec (Ty, Span) = Vec::new ()
  mut it = args.iter ()
  loop
    Some a = it.next () else break
    seen.push (expr_type a store env, a.span ())
  | is_text_macro name = return text_macro_type name
  | name == "vec"      =
    element = store.fresh_hole ()
    mut each_seen = seen.into_iter ()
    loop
      Some pair = each_seen.next () else break
      store.require (Obligation::Unify {
        left = element.clone (),
        right = pair.0,
      }) pair.1 Reason::EquationBody
    return Ty::applied "Vec" (vec! \-> element)
  store.fresh_hole ()
```
