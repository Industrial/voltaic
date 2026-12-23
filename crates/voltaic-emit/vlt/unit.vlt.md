# Units of measure

A unit's dimension is a generic wrapper type, and arithmetic on wrapped values is written as
operator implementations between dimensions
([doc 104](<../../../docs/104 - 106 - Units of Measure.md>)). `emit_unit_decl` writes a
base unit's wrapper, or a derived unit as an alias for its dimension's type.

```voltaic
import voltaic_ast::{Dimension, UnitDecl}

import crate::sink::{emit_trivia, pad}

pub(crate) emit_unit_decl : &mut Sink<'_> -> &UnitDecl -> usize -> ()
emit_unit_decl out decl indent =
  out.unmark ()
  emit_trivia out (&decl.leading) indent
  out.mark decl.span
  | decl.definition.is_none () =
    pad out indent
    out.push_str (&(wrapper $ &decl.dimension))
    return ()
  name      = decl.rust_name ()
  canonical = decl.dimension.rust_name ()
  | decl.dimension.is_dimensionless () || name == canonical =
    return ()
  pad out indent
  vis = decl.visibility.rust_text ()
  out.push_str (&format! \-> "#[allow(dead_code)]\n{vis}type {name}<T> = {canonical}<T>;\n")
  ()
```

`emit_units` writes, after the items, a wrapper for every dimension the program uses and
the operators between them: adding and subtracting within a dimension, and multiplying and
dividing across dimensions into the dimension of the result.

```voltaic
pub(crate) emit_units : &mut Sink<'_> -> &[Dimension] -> ()
emit_units out units =
  | units.is_empty () =
    return ()
  out.unmark ()
  mut it = units.iter ()
  loop
    Some unit = it.next () else break
    | !at_its_declaration unit =
      out.push '\n'
      out.push_str (&wrapper unit)
  mut it = units.iter ()
  loop
    Some unit = it.next () else break
    out.push_str (&same_unit unit)
  mut it = units.iter ()
  loop
    Some left = it.next () else break
    mut it1 = units.iter ()
    loop
      Some right = it1.next () else break
      out.push_str (&across left right units)
  ()

at_its_declaration : &Dimension -> bool
at_its_declaration unit =
  | unit.powers.as_slice () is [only] = only.exponent == 1
  | _                                 = false

wrapper : &Dimension -> String
wrapper unit =
  name = unit.rust_name ()
  format! \-> "#[derive(Debug, Clone, Copy, PartialEq, PartialOrd, Default)]\n#[repr(transparent)]\npub struct {name}<T>(pub T);\n"

same_unit : &Dimension -> String
same_unit unit =
  name    = unit.rust_name ()
  own     = format! \-> "{name}<T>"
  mut out = String::new ()
  out.push_str (&operator "Add" "add" (&name) None (&own) (&format! \-> "{name}(self.0 + rhs.0)"))
  out.push_str (&operator "Sub" "sub" (&name) None (&own) (&format! \-> "{name}(self.0 - rhs.0)"))
  out.push_str (&operator "Mul" "mul" (&name) (Some "T") (&own) (&format! \-> "{name}(self.0 * rhs)"))
  out.push_str (&operator "Div" "div" (&name) (Some "T") (&own) (&format! \-> "{name}(self.0 / rhs)"))
  out.push_str (&operator "Div" "div" (&name) None "T" "self.0 / rhs.0")
  out.push_str (&format! \-> "\nimpl<T: core::ops::Neg<Output = T>> core::ops::Neg for {own} {{\n    type Output = {own};\n    fn neg(self) -> {own} {{\n        {name}(-self.0)\n    }}\n}}\n")
  out.push_str (&assigning "AddAssign" "add_assign" (&name) "+=" true)
  out.push_str (&assigning "SubAssign" "sub_assign" (&name) "-=" true)
  out.push_str (&assigning "MulAssign" "mul_assign" (&name) "*=" false)
  out.push_str (&assigning "DivAssign" "div_assign" (&name) "/=" false)
  out

across : &Dimension -> &Dimension -> &[Dimension] -> String
across left right units =
  mut out = String::new ()
  name    = left.rust_name ()
  other   = format! \-> "{right.rust_name ()}<T>"
  product = left.times right
  | product.is_dimensionless () = out.push_str (&operator "Mul" "mul" (&name) (Some $ other.as_str ()) "T" "self.0 * rhs.0")
  | units.contains (&product)   =
    shown = product.rust_name ()
    out.push_str (&operator "Mul" "mul" (&name) (Some $ other.as_str ()) (&format! \-> "{shown}<T>") (&format! \-> "{shown}(self.0 * rhs.0)"))
  | _                           = ()
  quotient = left.over right
  | left != right && units.contains (&quotient) =
    shown = quotient.rust_name ()
    out.push_str (&operator "Div" "div" (&name) (Some $ other.as_str ()) (&format! \-> "{shown}<T>") (&format! \-> "{shown}(self.0 / rhs.0)"))
  out

operator : &str -> &str -> &str -> Option (&str) -> &str -> &str -> String
operator trait_name method name rhs output body =
  own = format! \-> "{name}<T>"
  argument =
    | rhs is Some held = held.to_string ()
    | _                = own.clone ()
  named =
    | rhs is Some held = format! \-> "<{held}>"
    | _                = String::new ()
  format! \-> "\nimpl<T: core::ops::{trait_name}<Output = T>> core::ops::{trait_name}{named} for {own} {{\n    type Output = {output};\n    fn {method}(self, rhs: {argument}) -> {output} {{\n        {body}\n    }}\n}}\n"

assigning : &str -> &str -> &str -> &str -> bool -> String
assigning trait_name method name spelled same =
  shapes =
    | same = (String::new (), format! \-> "{name}<T>", "rhs.0")
    | _    = ("<T>".to_string (), "T".to_string (), "rhs")
  format! \-> "\nimpl<T: core::ops::{trait_name}> core::ops::{trait_name}{shapes.0} for {name}<T> {{\n    fn {method}(&mut self, rhs: {shapes.1}) {{\n        self.0 {spelled} {shapes.2};\n    }}\n}}\n"
```
