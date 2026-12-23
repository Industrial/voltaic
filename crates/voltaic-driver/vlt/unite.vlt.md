# Declaring inferred error unions

A function with no written signature may raise several error types, and Lattice then
infers a union of them as its error. That union has to exist as a type. `unite`
inserts an `errors` declaration for each generated union directly before the function
it belongs to, with a variant per member, and `fallible_unions` records each such
function as fallible so its callers are judged accordingly. [doc 105, Inferred Error Unions](<../../../docs/105 - 107 - Inferred Error Unions.md>) is the
design.

```voltaic
import voltaic_ast::{ErrorVariant, ErrorsDecl, Ident, Item, Program, TypeExpr}
import voltaic_lattice::{Declarations, ErrorUnion}

pub(crate) fallible_unions : &[ErrorUnion] -> &mut Declarations -> ()
fallible_unions unions known =
  mut it = unions.iter ()
  loop
    Some held = it.next () else break
    | !known.fallible.iter ().any (\k -> k.0 == held.function) = known.fallible.push (held.function.clone (), 1)
  ()

pub(crate) unite : &mut Program -> &[ErrorUnion] -> ()
unite program unions =
  mut it = unions.iter ()
  loop
    Some held = it.next () else break
    | !held.is_generated () =
      continue
    Some at = program.items.iter ().position (\i -> unsigned i $ &held.function) else continue
    Item::Fn f = &program.items[at] else continue
    span = f.span
    made = ErrorsDecl {
      name = Ident {
        text = held.name.clone (),
        span,
      },
      variants = (held.members.iter ().map (\m -> variant m span)).collect (),
      visibility = f.visibility.clone (),
      inferred = true,
      span,
      leading = Vec::new (),
    }
    program.items.insert at (Item::Errors made)
  ()

unsigned : &Item -> &str -> bool
unsigned (Item::Fn f) name = f.name.text == name && f.sig.ret.is_none ()
unsigned _ _ = false

variant : &(String, voltaic_lattice::Ty) -> voltaic_ast::Span -> ErrorVariant
variant member span = ErrorVariant {
  name = Ident {
    text = member.0.clone (),
    span,
  },
  fields = vec! \-> TypeExpr {
    text = member.1.to_string (),
    span,
  },
  from = true,
  message = "{{0}}".to_string (),
  leading = Vec::new (),
  span,
}
```
