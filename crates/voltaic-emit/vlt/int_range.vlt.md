# Ranged integers

A ranged integer `data Percent = 0..=100` is a newtype over its representation
([doc 111](<../../../docs/111 - 113 - Ranged Integers.md>)). `emit_int_range` writes its
checked constructor `new`, which answers `None` outside the range, the accessor `get`, and
the conversion back to the representation.

```voltaic
import voltaic_ast.{DataDecl, width_limits}

import crate.sink.{RUST_INDENT, pad}

pub(crate) emit_int_range : &mut Sink<'_> -> &DataDecl -> usize -> ()
emit_int_range out d indent =
  | &d.range is Some found =
    | found.width! is Some width =
      | found.bounds! is Some bounds =
        name = voltaic_ast.rust_word $ &d.name.text
        vis = d.visibility.rust_text!
        built = format "Some({name}(value))"
        whole = width_limits (&width) == Some bounds
        rows : Vec (usize, String) = Vec.new!
        | vis.is_empty! = rows.push (0, "\#[allow(dead_code)]".to_string!)
        rows.push (0, format "impl {name} {{")
        rows.push (1, format "{vis}const fn new(value: {width}) -> Option<{name}> {{")
        | whole = rows.push (2, built)
        | _     =
          rows.push (2, "match value {{".to_string!)
          rows.push (3, format "{bounds.0}..={bounds.1} => {built},")
          rows.push (3, "_ => None,".to_string!)
          rows.push (2, "}}".to_string!)
        rows.push (1, "}}".to_string!)
        rows.push (0, String.new!)
        rows.push (1, format "{vis}const fn get(self) -> {width} {{")
        rows.push (2, "self.0".to_string!)
        rows.push (1, "}}".to_string!)
        rows.push (0, "}}".to_string!)
        rows.push (0, String.new!)
        rows.push (0, format "impl From<{name}> for {width} {{")
        rows.push (1, format "fn from(value: {name}) -> {width} {{")
        rows.push (2, "value.0".to_string!)
        rows.push (1, "}}".to_string!)
        rows.push (0, "}}".to_string!)
        | (checked_deserialize d).is_some! =
          rows.push (0, String.new!)
          rows.push (0, format "impl TryFrom<{width}> for {name} {{")
          rows.push (1, "type Error = String;".to_string!)
          rows.push (1, format "fn try_from(value: {width}) -> Result<{name}, String> {{")
          rows.push (2, format "{name}::new(value).ok_or_else(|| format!(\"{{value}} is outside {bounds.0}..={bounds.1}\"))")
          rows.push (1, "}}".to_string!)
          rows.push (0, "}}".to_string!)
        out.push '\n'
        it = rows.iter!
        loop
          Some row = it.next! else break
          | not row.1.is_empty! =
            pad out (indent + RUST_INDENT * row.0)
            out.push_str (&row.1)
          out.push '\n'
        ()
      | _                            = ()
      ()
    | _                          = ()
    ()
  | _                      = ()
```

`checked_deserialize` answers the representation type when the declaration derives
`Deserialize`, so deserialising goes through the range check and a value read from
outside cannot be out of range.

```voltaic
pub(crate) checked_deserialize : &DataDecl -> Option String
checked_deserialize d =
  found   = d.range.as_ref!
  bounded = found.and_then (r -> r.bounds!)
  width   = found.and_then (r -> r.width!)
  derived = d.derives.iter!.any (i -> (i.text.rsplit "::").next! == Some "Deserialize") or crate.datatype.writes_derive d "Deserialize"
  | derived and bounded.is_some! = width.map (w -> w.to_string!)
  | _                            = None
```
