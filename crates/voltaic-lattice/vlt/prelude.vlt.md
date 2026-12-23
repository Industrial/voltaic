# The prelude's constructors

`Some`, `None`, `Ok` and `Err` are in scope in every file without a declaration. This page
gives each one its type scheme so that constraint generation can type a use of it, and says
whether a file asks for implicit propagation with `@!voltaic::propagate`, which changes how
much of that typing it needs
([doc 105 §2.2](<../../../docs/105 - 107 - Inferred Error Unions.md#22-typing->)).

```voltaic
@!voltaic::propagate

import voltaic_ast::Program

import crate::scheme::Scheme
import crate::store::Store
import crate::ty::Ty
import crate::variable::Variable
import crate::variant::declares_constructor
```

`prelude_constructors` builds `Option` and `Result` over a value variable and an error
variable and returns the generalised scheme of each constructor the file does not declare for
itself. In the deep solve the variables are fresh holes from the store; otherwise they are two
fixed variables at the top of the numbering. A file under implicit propagation gets the
constructors only in the deep solve. `generate` calls it while it builds the scope.

```voltaic
pub(crate) prelude_constructors : &Program -> bool -> &mut Store -> Vec (String, Scheme)
prelude_constructors program deep store =
  value =
    | deep = store.fresh_hole ()
    | _    = Ty::hole $ Variable::new $ u32::MAX - 1
  error =
    | deep = store.fresh_hole ()
    | _    = Ty::hole $ Variable::new u32::MAX
  option    = Ty::applied "Option" (vec! \-> value.clone ())
  result    = Ty::applied "Result" (vec! \-> value.clone () \-> error.clone ())
  typed     = [("Some", Ty::arrow (value.clone ()) (option.clone ())), ("None", option), ("Ok", Ty::arrow value (result.clone ())), ("Err", Ty::arrow error result)]
  mut found = Vec::new ()
  mut it = typed.into_iter ()
  loop
    Some pair = it.next () else break
    | !declares_constructor program pair.0 && (deep || !propagates program) = found.push (pair.0.to_string (), crate::scheme::generalise (&pair.1) (&[]))
  found
```

`propagates` is true when any item carries the attribute `voltaic::propagate`, inner or
outer.

```voltaic
pub(crate) propagates : &Program -> bool
propagates program = program.items.iter ().any (\item -> (voltaic_ast::leading item).iter ().any (\t -> (t.kind == voltaic_ast::TriviaKind::Attribute || t.kind == voltaic_ast::TriviaKind::InnerAttribute) && t.text.trim () == "voltaic::propagate"))
```
