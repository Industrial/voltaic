# State-indexed types

`emit_states` writes a `@states` declaration as one zero-sized struct per state and a
sealed trait they implement, so a type parameter can be bounded by the state set.

```voltaic
import voltaic_ast::{Trivia, TriviaKind}

import crate::datatype::computed_derives
import crate::sink::{RUST_INDENT, emit_trivia, pad}

pub(crate) emit_states : &mut Sink<'_> -> &DataDecl -> usize -> ()
emit_states out d indent =
  out.unmark ()
  kept : Vec Trivia = (d.leading.iter ().filter (\t -> !(t.kind == TriviaKind::Attribute && (t.text.trim () == "states" || t.text.trim ().starts_with "derive(")))).cloned ().collect ()
  emit_trivia out (&kept) indent
  out.mark d.span
  written : Vec String = ((d.leading.iter ().filter (\t -> t.kind == TriviaKind::Attribute && t.text.trim ().starts_with "derive(")).map (\t -> format! \-> "\#[{(.trim t.text)}]")).collect ()
  derives =
    | !written.is_empty () = written
    | _                    =
      computed = computed_derives d
      | computed.is_empty () = Vec::new ()
      | _                    = vec! \-> format! \-> "\#[derive({(.join ", " computed)})]"
  vis = d.visibility.rust_text ()
  name = voltaic_ast::rust_word $ &d.name.text
  sealed = format! \-> "__vlt_{(snake_case (&d.name.text))}"
  states : Vec String = (d.constructors.iter ().map (\c -> voltaic_ast::rust_word $ &c.name.text)).collect ()
  mut walk = d.constructors.iter ()
  loop
    Some c = walk.next () else break
    out.mark c.span
    mut each = derives.iter ()
    loop
      Some line = each.next () else break
      pad out indent
      out.push_str line
      out.push '\n'
    pad out indent
    out.push_str (&format! \-> "{vis}struct {(voltaic_ast::rust_word (&c.name.text))};\n")
  out.mark d.span
  out.push '\n'
  pad out indent
  out.push_str (&format! \-> "mod {sealed} {{\n")
  pad out (indent + RUST_INDENT)
  out.push_str "pub trait Sealed {{}}\n"
  mut each = states.iter ()
  loop
    Some state = each.next () else break
    pad out (indent + RUST_INDENT)
    out.push_str (&format! \-> "impl Sealed for super::{state} {{}}\n")
  pad out indent
  out.push_str "}}\n\n"
  pad out indent
  out.push_str (&format! \-> "{vis}trait {name}: {sealed}::Sealed {{}}\n")
  mut each = states.iter ()
  loop
    Some state = each.next () else break
    pad out indent
    out.push_str (&format! \-> "impl {name} for {state} {{}}\n")
  out.unmark ()
  ()
```

`snake_case` names the sealing module, `bounded_generics` writes a declaration's generics
with their state bounds, and `with_markers` adds the marker fields for phantom parameters.

```voltaic
pub(crate) snake_case : &str -> String
snake_case name =
  mut out = String::new ()
  mut walk = name.chars ()
  loop
    Some c = walk.next () else break
    | c.is_uppercase () && !out.is_empty () = out.push '_'
    out.extend (c.to_lowercase ())
  out

pub(crate) bounded_generics : &DataDecl -> String
bounded_generics d =
  | d.generics.is_empty () =
    return String::new ()
  shown : Vec String = (d.generics.iter ().map (\g ->
    traits : Vec (&str) = ((d.bounds.iter ().filter (\c -> c.var.text.to_uppercase () == *g)).map (\c -> c.trait_name.text.as_str ())).collect ()
    | traits.is_empty () = g.clone ()
    | _                  = format! \-> "{g}: {(.join " + " traits)}")).collect ()
  format! \-> "<{(.join ", " shown)}>"

pub(crate) with_markers : &DataDecl -> Option ConstructorFields
with_markers d =
  phantoms = d.phantoms ()
  | phantoms.is_empty () =
    return None
  mut fields : Vec FieldDecl =
    | d.constructors.first () is Some c && &c.fields is ConstructorFields::Record fs = fs.clone ()
    | _                                                                              = Vec::new ()
  mut walk = phantoms.iter ()
  loop
    Some p = walk.next () else break
    fields.push (FieldDecl {
      name = Ident {
        text = format! \-> "__vlt_{(.to_lowercase p)}",
        span = d.span,
      },
      ty = TypeExpr {
        text = format! \-> "std::marker::PhantomData<{p}>",
        span = d.span,
      },
      visibility = Visibility::Private,
      leading = Vec::new (),
      span = d.span,
    })
  Some $ ConstructorFields::Record fields
```
