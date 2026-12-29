# Printing a declaration

`data_text` prints a `data` declaration as a TypeScript type and an `is…` guard. It refuses,
with a reason, a type with a lifetime or phantom parameter, a union, a refined type and a
type carrying a `serde` attribute, since each would change the encoding or need more than
a guard. A ranged integer prints as a number guarded by its range. A single constructor
named after its type prints as its payload; several constructors print as a union, a unit
constructor as its name in a string and any other as an object with one key, which is how
serde encodes an enum by default.

```voltaic
import crate.shape.{Scope, Shape, guard_of, integer, shape, shape_of, within}
import crate.value.literal

pub data_text : &DataDecl -> &Scope -> Result String String
data_text decl known =
  | decl.generics.iter!.any (g -> g.starts_with '\'') = Err $ String.from "a type with a lifetime parameter is not printed"
  | not decl.phantoms!.is_empty!                      = Err $ String.from "a type with a phantom parameter is not printed: its Rust carries a marker field"
  | decl.is_union                                     = Err $ String.from "a union is not printed"
  | decl.refinement.is_some!                          = Err $ String.from "a refined type is not printed: its guard would need the predicate"
  | renamed $ &decl.leading                           = Err $ String.from "a `serde` attribute changes the encoding, and the printer reads only serde's default"
  | _                                                 =
    name = plain $ &decl.name.text
    | &decl.range is Some range = ranged name range
    | _                         =
      inner = within known $ &decl.generics
      | decl.constructors.as_slice! is [only] and only.name.text == decl.name.text =
        held =
          | &only.fields is ConstructorFields.Record named = record named (&inner) true
          | _                                              = (payload (&only.fields) $ &inner)?
        Ok $ declared name (&decl.generics) (&held.ty) $ &held.guard
      | _                                                                          =
        | decl.constructors.is_empty! = Err $ String.from "a type with no constructors is not printed"
        | _                           =
          types : Vec String  = Vec.new!
          guards : Vec String = Vec.new!
          it = (&decl.constructors).into_iter!
          loop
            Some constructor = it.next! else break
            held = variant constructor $ &inner
            types.push (format "\n  | {held.ty}")
            guards.push held.guard
          either = format "__vlt_any({(.join ", " guards)})"
          Ok $ declared name (&decl.generics) (&types.concat!) $ either
```

`ranged` prints a ranged integer. `variant` prints one constructor, `payload` its fields,
`positions` a tuple as a fixed-length array, and `record` a record as an object with one
key per field.

```voltaic
ranged : &str -> &IntRange -> Result String String
ranged name range =
  | range.bounds! is Some bounds =
    held = integer bounds.0 bounds.1
    Ok $ declared name (&Vec.new!) (&held.ty) $ &held.guard
  | _                            = Err $ String.from "a range whose bounds are not integer literals is not printed"

variant : &Constructor -> &Scope -> Result Shape String
variant constructor known =
  tag = plain $ &constructor.name.text
  | &constructor.fields is ConstructorFields.Unit =
    ty    = format "\"{tag}\""
    guard = format "__vlt_tag(\"{tag}\")"
    Ok $ shape ty guard
  | _                                             =
    held  = payload (&constructor.fields) known
    ty    = format "{{ {tag}: {held.ty} }}"
    guard = format "__vlt_variant(\"{tag}\", {held.guard})"
    Ok $ shape ty guard

payload : &ConstructorFields -> &Scope -> Result Shape String
payload fields known =
  | fields is ConstructorFields.Unit         = Ok $ shape "null" "__vlt_unit"
  | fields is ConstructorFields.Tuple types  = ~positions types known
  | fields is ConstructorFields.Record named = ~record named known false

positions : &[TypeExpr] -> &Scope -> Result Shape String
positions types known =
  | types.len! == 1 = shape_of (&types[0].text) known
  | _               =
    parts : Vec String  = Vec.new!
    guards : Vec String = Vec.new!
    it = types.into_iter!
    loop
      Some ty = it.next! else break
      held = shape_of (&ty.text) known
      parts.push held.ty
      guards.push held.guard
    ty    = format "[{(.join ", " parts)}]"
    guard = format "__vlt_tuple({(.join ", " guards)})"
    Ok $ shape ty guard

record : &[FieldDecl] -> &Scope -> bool -> Result Shape String
record fields known wide =
  parts : Vec String  = Vec.new!
  guards : Vec String = Vec.new!
  'done
    it = fields.into_iter!
    loop
      Some field = it.next! else break
      | renamed $ &field.leading =
        break 'done Err $ format "field `{field.name.text}` has a `serde` attribute, which changes the encoding"
      held = shape_of (&field.ty.text) known
      key  = plain $ &field.name.text
      parts.push (format "{key}: {held.ty}")
      guards.push (format "{key}: {held.guard}")
    | parts.is_empty! = Ok $ shape "{{}}" "__vlt_record({{}})"
    | wide            =
      lines   = parts.join ";\n  "
      entries = guards.join ",\n    "
      ty      = format "{{\n  {lines};\n}}"
      guard   = format "__vlt_record({{\n    {entries},\n  }})"
      Ok $ shape ty guard
    | _               =
      ty    = format "{{ {(.join "; " parts)} }}"
      guard = format "__vlt_record({{ {(.join ", " guards)} }})"
      Ok $ shape ty guard
```

`alias_text` prints a `type`, and `alias_params` lists its parameters.

```voltaic
pub alias_text : &TypeAlias -> &Scope -> Result String String
alias_text decl known =
  | decl.owner.is_some! = Err $ String.from "an associated type is not printed"
  | _                   =
    params = alias_params decl
    inner = within known $ params
    held = (shape_of (&decl.ty.text) $ &inner)?
    name = plain $ &decl.name.text
    shown : Vec String = (params.iter!.map (word -> word.to_uppercase!)).collect!
    Ok $ declared name shown (&held.ty) $ &held.guard

pub alias_params : &TypeAlias -> Vec String
alias_params decl =
  | &decl.generics is Some text = (text.split_whitespace!.map String.from).collect!
  | &decl.generics is None      = Vec.new!
```

`const_text` prints a `const` as an exported constant whose value is a literal.

```voltaic
pub const_text : &ConstDecl -> &Scope -> Result String String
const_text decl known =
  | decl.owner.is_some! = Err $ String.from "an associated constant is not printed"
  | _                   =
    name = plain $ &decl.name.text
    | reserved $ name                                      = Err $ format "`{name}` is a reserved word in TypeScript"
    | known.known.iter!.any (k -> guards (&k.name) $ name) = Err $ format "`{name}` is the name of a generated guard"
    | _                                                    =
      held  = shape_of (&decl.ty.text) known
      value = literal $ &decl.value
      Ok $ format "export const {name}: {held.ty} = {value};"
```

`declared` writes the type and its guard. A generic type's guard takes one guard per type
parameter. `plain` drops a raw identifier's `r#`, and `reserved` lists the JavaScript words a
constant may not be named.

```voltaic
declared : &str -> &[String] -> &str -> &str -> String
declared name params ty guard =
  shown =
    | ty.starts_with '\n' = ty.to_string!
    | _                   = format " {ty}"
  list = type_list params
  taken : Vec String = (params.iter!.map (param -> taken_guard param)).collect!
  extra = taken.concat!
  format "export type {name}{list} ={shown};\n\nexport function is{name}{list}(value: unknown{extra}): value is {name}{list} {{\n  return {guard}(value);\n}}"

type_list : &[String] -> String
type_list params =
  | params.is_empty! = String.new!
  | _                = format "<{(.join ", " params)}>"

taken_guard : &str -> String
taken_guard param = format ", {(guard_of param)}: (value: unknown) => boolean"

guards : &str -> &str -> bool
guards ty name = name.strip_prefix "is" == Some ty

renamed : &[Trivia] -> bool
renamed leading = leading.iter!.any (t -> t.kind == TriviaKind.Attribute and t.text.contains "serde")

pub plain : &str -> String
plain text = ((text.strip_prefix "r#").unwrap_or text).to_string!

reserved : &str -> bool
reserved name = ["break", "case", "catch", "class", "const", "continue", "debugger", "default", "delete", "do", "else", "enum", "export", "extends", "false", "finally", "for", "function", "if", "import", "in", "instanceof", "new", "null", "return", "super", "switch", "this", "throw", "true", "try", "typeof", "var", "void", "while", "with", "yield", "let", "static", "implements", "interface", "package", "private", "protected", "public", "await", "undefined", "NaN", "Infinity"].contains (&name)

test "a raw identifier loses its prefix"
  assert_eq (plain "r#type") "type"

test "a reserved word is refused as a constant's name"
  assert $ reserved "default"
  assert $ not reserved "LIMIT"
```
