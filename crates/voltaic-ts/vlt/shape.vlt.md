# Types and guards

A `Shape` is a TypeScript type and the guard expression that checks it. `Known` is a type
the printer knows it can print, with its arity, and `Scope` the known types and the type
parameters in scope. `SAFE` is the largest integer a JSON number holds exactly, and
`integer` clamps an integer type's range to it.

```voltaic
@!voltaic::propagate

pub const SAFE : i128 = 9007199254740991

@derive Debug Clone PartialEq Eq
pub data Shape
  pub ty    String
  pub guard String

@derive Debug Clone PartialEq Eq
pub data Known
  pub name  String
  pub arity usize

@derive Debug Clone PartialEq Eq
pub data Scope
  pub known  (Vec Known)
  pub params (Vec String)
```

`arity` looks a known type up, `within` adds type parameters to a scope, `guard_of` names
a type parameter's guard, and `shape` builds a `Shape`.

```voltaic
pub arity : &Scope -> &str -> Option usize
arity scope name = (scope.known.iter ().find (\k -> k.name == name)).map (\k -> k.arity)

pub within : &Scope -> &[String] -> Scope
within scope params = Scope {
  known = scope.known.clone (),
  params = params.to_vec (),
}

pub guard_of : &str -> String
guard_of param = format! \-> "__vlt_{param}"

pub shape : &str -> &str -> Shape
shape ty guard = Shape {
  ty = ty.to_string (),
  guard = guard.to_string (),
}

pub integer : i128 -> i128 -> Shape
integer low high =
  least = low.max (-SAFE)
  most  = high.min SAFE
  shape "number" $ &format! \-> "__vlt_int({least}, {most})"
```

`shape_of` maps a Rust type, as text, to its shape. It strips references, reads `()`,
tuples of two or more, slices, `Vec`, `Option`, maps and generic applications, and ends at
`atom`, which maps each primitive to its JSON shape and a name to a known type or a type
parameter. Function types, `impl` and `dyn` types, fixed-size arrays and unknown names are
refused.

```voltaic
pub shape_of : &str -> &Scope -> Result Shape String
shape_of text known =
  trimmed = text.trim ()
  | trimmed.strip_prefix '&' is Some rest = ~referent (rest.trim ()) known
  | trimmed.strip_prefix '&' is None      = ~owned trimmed known

referent : &str -> &Scope -> Result Shape String
referent text known =
  | text.starts_with "mut " =
    return Err $ String::from "a `&mut` reference is not printed"

  | text.starts_with '\'' =
    after = (text.split_once ' ').map_or "" (\pair -> pair.1)
    return shape_of after known
  ~shape_of text known

owned : &str -> &Scope -> Result Shape String
owned text known =
  | text == "()" =
    return Ok $ shape "null" "__vlt_unit"

  | text.contains "->" || text.starts_with "impl " || text.starts_with "dyn " =
    return Err $ format! \-> "type `{text}` is not printed"

  | (text.strip_prefix '(').and_then (\rest -> rest.strip_suffix ')') is Some inner =
    return product inner known

  | (text.strip_prefix '[').and_then (\rest -> rest.strip_suffix ']') is Some inner =
    return sequence inner known

  | text.split_once '<' is Some pair = ~generic (pair.0.trim ()) (pair.1.strip_suffix '>') known
  | text.split_once '<' is None      = ~atom text known

product : &str -> &Scope -> Result Shape String
product inner known =
  mut types : Vec String  = Vec::new ()
  mut guards : Vec String = Vec::new ()
  mut it = (split_top inner).into_iter ()
  loop
    Some piece = it.next () else break
    part = shape_of (&piece) known
    types.push part.ty
    guards.push part.guard
  | types.len () < 2 =
    return Err $ String::from "a tuple of fewer than two types is not printed"
  Ok (Shape {
    ty = format! \-> "[{(.join ", " types)}]",
    guard = format! \-> "__vlt_tuple({(.join ", " guards)})",
  })

sequence : &str -> &Scope -> Result Shape String
sequence inner known =
  | inner.contains ';' =
    return Err $ String::from "a fixed-size array is not printed"
  ~array inner known

array : &str -> &Scope -> Result Shape String
array inner known =
  element = shape_of inner known
  Ok (Shape {
    ty = format! \-> "Array<{element.ty}>",
    guard = format! \-> "__vlt_array({element.guard})",
  })

generic : &str -> Option (&str) -> &Scope -> Result Shape String
generic head inside known =
  held  = inside.ok_or (format! \-> "type `{head}` is not closed")
  parts = split_top held
  | arity known head is Some count && count == parts.len () && count > 0 = ~applied head (&parts) known
  | arity known head is Some count                                       = Err $ format! \-> "type `{head}` takes {count} arguments, and {(.len parts)} are given"
  | (head == "HashMap" || head == "BTreeMap") && parts.len () == 2       = ~map (&parts[0]) (&parts[1]) known
  | parts.len () != 1                                                    = Err $ format! \-> "type `{head}` with {(.len parts)} arguments is not printed"
  | head == "Option"                                                     = ~optional (&parts[0]) known
  | head == "Vec"                                                        = ~array (&parts[0]) known
  | head == "Box"                                                        = ~shape_of (&parts[0]) known
  | _                                                                    = Err $ format! \-> "generic type `{head}` is not printed"

applied : &str -> &[String] -> &Scope -> Result Shape String
applied head parts known =
  mut types : Vec String  = Vec::new ()
  mut guards : Vec String = Vec::new ()
  mut it = parts.into_iter ()
  loop
    Some piece = it.next () else break
    part = shape_of piece known
    types.push part.ty
    guards.push part.guard
  Ok (Shape {
    ty = format! \-> "{head}<{(.join ", " types)}>",
    guard = format! \-> "((value: unknown) => is{head}(value, {(.join ", " guards)}))",
  })

optional : &str -> &Scope -> Result Shape String
optional inner known =
  | inner.trim ().starts_with "Option<" =
    return Err $ String::from "an `Option` inside an `Option` is not printed: serde encodes `Some(None)` and `None` alike"
  held = shape_of inner known
  Ok (Shape {
    ty = format! \-> "{held.ty} | null",
    guard = format! \-> "__vlt_option({held.guard})",
  })

map : &str -> &str -> &Scope -> Result Shape String
map key entry known =
  | key.trim () != "String" =
    return Err $ String::from "a map whose key is not a `String` is not printed"
  held = shape_of entry known
  Ok (Shape {
    ty = format! \-> "{{ [key: string]: {held.ty} }}",
    guard = format! \-> "__vlt_map({held.guard})",
  })

atom : &str -> &Scope -> Result Shape String
atom text known =
  | text is "u8"                                               = Ok $ integer 0 255
  | text is "u16"                                              = Ok $ integer 0 65535
  | text is "u32"                                              = Ok $ integer 0 4294967295
  | text is "u64" or "u128" or "usize"                         = Ok $ integer 0 SAFE
  | text is "i8"                                               = Ok $ integer (-128) 127
  | text is "i16"                                              = Ok $ integer (-32768) 32767
  | text is "i32"                                              = Ok $ integer (-2147483648) 2147483647
  | text is "i64" or "i128" or "isize"                         = Ok $ integer (-SAFE) SAFE
  | text is "f32" or "f64"                                     = Ok $ shape "number" "__vlt_number"
  | text is "bool"                                             = Ok $ shape "boolean" "__vlt_bool"
  | text is "String" or "str"                                  = Ok $ shape "string" "__vlt_string"
  | text is "char"                                             = Ok $ shape "string" "__vlt_char"
  | text is name && known.params.iter ().any (\p -> p == name) = Ok $ shape (&name.to_uppercase ()) $ &guard_of (&name.to_uppercase ())
  | text is name && arity known name == Some 0                 = Ok $ shape name $ &format! \-> "is{name}"
  | text is name && (arity known name).is_some ()              = Err $ format! \-> "generic type `{name}` is used without its arguments"
  | text is name                                               = Err $ format! \-> "type `{name}` is not printed"
```

`split_top` splits a type's arguments at the commas outside brackets.

```voltaic
pub split_top : &str -> Vec String
split_top text =
  mut parts : Vec String = Vec::new ()
  mut current            = String::new ()
  mut depth : usize      = 0
  mut it = text.chars ()
  loop
    Some c = it.next () else break
    | c is '<' or '(' or '[' =
      depth += 1
      current.push c
    | c is '>' or ')' or ']' =
      depth := depth.saturating_sub 1
      current.push c
    | c is ',' && depth == 0 =
      parts.push (String::from $ current.trim ())
      current := String::new ()
    | c is other             = current.push other
  | !current.trim ().is_empty () = parts.push (String::from $ current.trim ())
  parts

test "splits at commas outside brackets only"
  assert_eq! \-> split_top "A, Vec<(B, C)>, D" \-> vec! \-> String::from "A" \-> String::from "Vec<(B, C)>" \-> String::from "D"

test "clamps a wide integer to the safe range"
  assert_eq! \-> (integer 0 SAFE).guard \-> "__vlt_int(0, 9007199254740991)"
```
