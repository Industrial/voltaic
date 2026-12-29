# The prelude's constructors

`Some`, `None`, `Ok` and `Err` are in scope in every file without a declaration. This page
gives each one its type scheme so that constraint generation can type a use of it, and says
whether a file propagates errors implicitly, which changes how much of that typing it needs
([doc 105 §2.2](<../../../docs/105 - 107 - Inferred Error Unions.md#22-typing->)).

```voltaic
import voltaic_ast.Program

import crate.scheme.Scheme
import crate.store.Store
import crate.ty.Ty
import crate.variable.Variable
import crate.variant.declares_constructor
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
    | deep = store.fresh_hole!
    | _    = Ty.hole $ Variable.new $ u32.MAX - 1
  error =
    | deep = store.fresh_hole!
    | _    = Ty.hole $ Variable.new u32.MAX
  option = Ty.applied "Option" (vec $ value.clone!)
  result = Ty.applied "Result" (vec value.clone! error.clone!)
  typed  = [("Some", Ty.arrow value.clone! option.clone!), ("None", option), ("Ok", Ty.arrow value result.clone!), ("Err", Ty.arrow error result)]
  found  = Vec.new!
  mut it = typed.into_iter ()
  loop
    Some pair = it.next () else break
    | not declares_constructor program pair.0 and (deep or not propagates program) = found.push (pair.0.to_string!, crate.scheme.generalise (&pair.1) (&[]))
  found
```

`propagates` is true for every file, since errors propagate by default
([doc 140 §7.1](<../../../docs/140 - 141 - What Is Implicit.md#71-the-40-spelling-q12>)),
except a copy whose `?` the driver has already written: that copy carries `WRITTEN`, a
marker no source can spell, because it is the text of a blank-lines trivia.

`PropagationReading` is 3.x's reading, held for as long as it is held: only a file that
carries `@!voltaic::propagate` propagates. The migrator builds a 3.x file under it, since
that file meant no propagation where it did not carry the attribute
([doc 140 §7.4](<../../../docs/140 - 141 - What Is Implicit.md#74-the-migrator>)). It is
ambient and thread-local for the reason the driver's `ShadowReading` is: the migrator's
build cannot thread a flag through the pipeline it calls, and the suite's parallel tests
must not see each other's. `legacy_reading` says whether it is held, for a rule only 4.0
reads.

```voltaic
pub WRITTEN : &str
WRITTEN = "voltaic::propagated"

pub propagates : &Program -> bool
propagates program =
  | program.items.iter!.any (item -> (voltaic_ast.leading item).iter!.any (t -> t.kind == voltaic_ast.TriviaKind.BlankLines and t.text == WRITTEN)) = false
  | LEGACY_PROPAGATION.get!                                                                                                                         = program.items.iter!.any (item -> (voltaic_ast.leading item).iter!.any (t -> (t.kind == voltaic_ast.TriviaKind.Attribute or t.kind == voltaic_ast.TriviaKind.InnerAttribute) and t.text.trim! == "voltaic::propagate"))
  | _                                                                                                                                               = true

pub legacy_reading : bool
legacy_reading = LEGACY_PROPAGATION.get!

@derive Debug
pub data PropagationReading
  previous bool

pub PropagationReading.enter : Self
PropagationReading.enter = PropagationReading previous: (LEGACY_PROPAGATION.replace true)

instance Drop PropagationReading
  drop : &mut Self -> ()
  drop it = LEGACY_PROPAGATION.set it.previous

rust """
  thread_local! {{
      /// Whether only a file under `@!voltaic::propagate` propagates, as in 3.x.
      static LEGACY_PROPAGATION: std::cell::Cell<bool> = const {{ std::cell::Cell::new(false) }};
  }}
"""
```
