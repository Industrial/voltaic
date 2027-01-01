# Written types

Lattice reads types from text and writes them back as text. A signature's written types
arrive as source text, so this module parses them into `Ty`; the emitter needs every
inferred type spelled as Rust, so it also prints a `Ty` the way Rust writes it, or refuses
when there is no single spelling ([doc 86 §6.6](<../../../docs/86 - Voltaic 2.md#66-the-output-carries-everything>)).

```voltaic
import crate.ty.Ty
```

`write_type` spells a type as Rust: unit as `()`, a tuple with its trailing comma when it
has one element, a reference with its `&` or `&mut `, and an application with angle
brackets, an `impl Trait<Assoc = T>` bound included. It answers `None` for a hole, an
unsolved application and an arrow, since Rust has three spellings of a function type and
Lattice picks none; implicit propagation makes any refusal inside refuse the whole type.

```voltaic
pub write_type : &Ty -> Option String
write_type t =
  | t is Ty.Nil                    = Some $ "()".to_string!
  | t is Ty.Hole _                 = None
  | t is Ty.Apply { .. }           = None
  | t is Ty.Con { name, args, .. } =
    | name == crate.ty.ARROW                             = None
    | name == crate.ty.TUPLE                             =
      mut parts = Vec.new!
      it = args.iter!
      loop
        Some a = it.next! else break
        parts.push (write_type a)
      | parts.len! == 1 = Some $ format "({parts[0]},)"
      | _               = Some $ format "({(.join ", " (.as_slice parts))})"
    | args.is_empty!                                     = Some $ name.clone!
    | (name == "&" or name == "&mut") and args.len! == 1 =
      inner = write_type $ &args[0]
      separator =
        | name == "&mut" = " "
        | _              = ""
      Some $ format "{name}{separator}{inner}"
    | _                                                  =
      mut shown = Vec.new!
      it = args.iter!
      loop
        Some a = it.next! else break
        shown.push (write_type a)
      | args.len! == 1 and impl_bound name is Some bound = Some $ format "{bound.0}<{bound.1} = {shown[0]}>"
      | _                                                = Some $ format "{name}<{(.join ", " (.as_slice shown))}>"
```

`type_variables` lists a signature's type parameters: the generics it declares, without
lifetimes, and the names a `given` clause introduces at its top level.

```voltaic
pub type_variables : &voltaic_ast.Signature -> Vec String
type_variables sig =
  found : Vec String   = (sig.generics.iter!.filter (g -> not g.starts_with '\'')).cloned!.collect!
  depth : i32          = 0
  name : Option String = None
  previous             = ' '
  it = (sig.r#given.as_deref!.unwrap_or "").chars!
  loop
    Some c = it.next! else break
    | c.is_alphanumeric! or c == '_'                                         =
      | name.as_mut! is Some held = held.push c
    | not (c.is_whitespace! and name.as_ref!.is_some_and (n -> n.is_empty!)) =
      | name.take! is Some held and not held.is_empty! and held != "const" = found.push held

      | c == '<' or c == '(' or c == '[' =
        depth += 1

      | c == '>' and previous != '-' or c == ')' or c == ']' =
        depth -= 1

      | depth == 1 and (c == '<' or c == ',') =
        name = Some $ String.new!
    previous = c
  found
```

`with_owner` replaces `Self` with the owning type's name throughout. `has_wildcard`
finds a `_` anywhere in a type, `holed_signature` asks whether any written parameter or
result has one, and `opened` replaces each `_` with a fresh hole, so a partly written
signature is solved from its body
([doc 92 §11](<../../../docs/92 - 94 - The Lattice Crate.md#11-holes-in-written-signatures-industrialvoltaic46-split-a-2026-12-19>)).

```voltaic
pub with_owner : &Ty -> &str -> Ty
with_owner t owner =
  | t is Ty.Con { name, args, .. }   =
    resolved =
      | name == "Self" = owner
      | _              = name
    Ty.applied resolved (args.iter!.map (a -> with_owner a owner)).collect!
  | t is Ty.Apply { head, args, .. } = Ty.apply (*head) (args.iter!.map (a -> with_owner a owner)).collect!
  | _                                = t.clone!

pub has_wildcard : &Ty -> bool
has_wildcard (Ty.Con { name, args, .. }) = name == "_" and args.is_empty! or args.iter!.any has_wildcard
has_wildcard (Ty.Apply { args, .. }) = args.iter!.any has_wildcard
has_wildcard _ = false

pub holed_signature : &voltaic_ast.Signature -> bool
holed_signature sig = sig.params.iter!.any (p -> p.ty.as_ref!.is_some_and (t -> has_wildcard $ &read t)) or sig.ret.as_ref!.is_some_and (t -> has_wildcard $ &read t)

pub opened : &Ty -> &mut crate.store.Store -> Ty
opened t store =
  | t is Ty.Con { name, args, .. } and name == "_" and args.is_empty! = store.fresh_hole!
  | t is Ty.Con { name, args, .. }                                    = Ty.applied name (args.iter!.map (a -> opened a store)).collect!
  | t is Ty.Apply { head, args, .. }                                  = Ty.apply (*head) (args.iter!.map (a -> opened a store)).collect!
  | _                                                                 = t.clone!
```

`read` and `read_under` parse a written `TypeExpr`, and `from_text` and `from_text_under`
parse text. The `_under` forms take the constructor variables in scope, so `M<u8>` with
`M` a variable reads as an application of it. The parser takes, in order: unit; a
top-level arrow, right-associated, with an `impl Fn(A, B) -> R` read as the curried arrow
it is called as; a parenthesised tuple or arrow; a reference, dropping any lifetime; and an
application, reading `impl Trait<Assoc = T>` as the trait applied to `T`. Anything else is
a nullary name.

```voltaic
pub read : &TypeExpr -> Ty
read written = from_text $ written.text.trim!

pub read_under : &TypeExpr -> &[(String, Variable)] -> Ty
read_under written constructors = from_text_under written.text.trim! constructors

pub from_text : &str -> Ty
from_text text =
  trimmed = text.trim!
  from_text_under trimmed $ &[]

pub from_text_under : &str -> &[(String, Variable)] -> Ty
from_text_under text constructors = 'done
  trimmed = text.trim!
  | trimmed.is_empty! or trimmed == "()" = Ty.unit!
  | _                                    =
    | split_arrow trimmed is Some at =
      right = from_text_under trimmed[at + 2..trimmed.len!].trim! constructors
      | closure_arguments trimmed[0..at].trim! is Some inner =
        built = right
        it = (split_arguments inner constructors).into_iter!.rev!
        loop
          Some a = it.next! else break
          built = Ty.arrow a built
        built
      | _                                                    =
        left = from_text_under trimmed[0..at].trim! constructors
        Ty.arrow left right
    | _                              =
      | trimmed.starts_with '(' and trimmed.ends_with ')' =
        inner = trimmed[1..trimmed.len! - 1].trim!
        | balanced inner and has_top_comma inner and not inner.contains '\'' =
          break 'done Ty.tuple $ split_arguments inner constructors

        | balanced inner and (split_arrow inner).is_some! =
          break 'done ~from_text_under inner constructors

      | trimmed.starts_with '&'                                 =
        inner = without_lifetime $ trimmed[1..trimmed.len!].trim!
        | inner.starts_with "mut " = Ty.applied "&mut" (vec $ from_text_under inner[4..inner.len!].trim! constructors)
        | _                        = Ty.applied "&" (vec $ from_text_under inner constructors)
      | trimmed.ends_with '>' and trimmed.find '<' is Some open =
        head = trimmed[0..open].trim!
        body = trimmed[open + 1..trimmed.len! - 1].trim!
        | head.starts_with "impl " and associated body is Some bound = Ty.applied (&format "{head}<{bound.0}>") (vec $ from_text_under bound.1 constructors)
        | _                                                          =
          args = split_arguments body constructors
          | constructors.iter!.find (c -> c.0 == head) is Some found = Ty.apply found.1 args
          | _                                                        = Ty.applied head args
      | _                                                       = Ty.named trimmed
```

The rest are the scanner's helpers. `associated` reads a single `Name = T` binding and
`impl_bound` splits `impl Trait<Assoc>` back into its two halves for printing.
`closure_arguments` finds the argument list of an `impl Fn`, `FnMut` or `FnOnce`, or of a `fn` pointer.
`balanced`, `split_arrow`, `split_arguments` and `has_top_comma` scan by bracket depth, so
a comma or arrow inside brackets is not taken as a top-level one, and `closes` says
whether a byte closes a bracket, a `>` counting only when it is not part of `->`.
`without_lifetime` drops a leading lifetime, since Lattice does not infer lifetimes
([doc 94 §1.3](<../../../docs/94 - 96 - Mode Inference.md#13-lattice-does-not-infer-lifetimes>)).

```voltaic
associated : &str -> Option (&str, &str)
associated body =
  | has_top_comma body = None
  | _                  =
    pair = body.split_once '='
    name = pair.0.trim!
    | name.is_empty! or not name.chars!.all (c -> c.is_alphanumeric! or c == '_') or pair.1.starts_with '>' = None
    | _                                                                                                     = Some (name, pair.1.trim!)

pub impl_bound : &str -> Option (&str, &str)
impl_bound name =
  | not name.starts_with "impl " or not name.ends_with '>' = None
  | _                                                      =
    open = name.find '<'
    Some (name[0..open].trim!, name[open + 1..name.len! - 1].trim!)

closure_arguments : &str -> Option (&str)
closure_arguments text = 'done
  it = ["impl Fn(", "impl FnMut(", "impl FnOnce(", "fn("].into_iter!
  loop
    Some head = it.next! else break
    | text.starts_with head and text.ends_with ')' =
      inner = text[head.len!..text.len! - 1].trim!
      | inner.is_empty! or not balanced inner =
        break 'done None
      break 'done Some inner
  None

balanced : &str -> bool
balanced text =
  depth = 0
  'done
    it = text.as_bytes!.iter!
    loop
      Some byte = it.next! else break
      | *byte == b'(' =
        depth += 1

      | *byte == b')' =
        | depth == 0 =
          break 'done false
        depth -= 1
    depth == 0

without_lifetime : &str -> &str
without_lifetime text =
  | not text.starts_with '\'' = text
  | _                         =
    | text.find ' ' is Some at = text[at + 1..text.len!].trim!
    | _                        = text

split_arrow : &str -> Option usize
split_arrow text =
  depth = 0
  index = 0
  bytes = text.as_bytes!
  'done
    loop
      | not (index + 1 < bytes.len!) =
        break
      byte = bytes[index]
      | byte == b'<' or byte == b'(' or byte == b'[' =
        depth += 1

      | byte == b'>' and index > 0 and bytes[index - 1] != b'-' =
        depth -= 1

      | byte == b')' or byte == b']' =
        depth -= 1

      | depth == 0 and byte == b'-' and bytes[index + 1] == b'>' =
        break 'done Some index
      index += 1
    None

split_arguments : &str -> &[(String, Variable)] -> Vec Ty
split_arguments body constructors =
  parts = Vec.new!
  depth = 0
  start = 0
  index = 0
  bytes = body.as_bytes!
  loop
    | not (index < bytes.len!) =
      break
    byte = bytes[index]
    | byte == b'<' or byte == b'(' or byte == b'[' =
      depth += 1

    | closes bytes index =
      depth -= 1

    | depth == 0 and byte == b',' =
      parts.push (from_text_under body[start..index].trim! constructors)
      start = index + 1
    index += 1
  | start < bytes.len! = parts.push (from_text_under body[start..bytes.len!].trim! constructors)
  parts

has_top_comma : &str -> bool
has_top_comma text =
  depth = 0
  index = 0
  bytes = text.as_bytes!
  'done
    loop
      | not (index < bytes.len!) =
        break
      byte = bytes[index]
      | byte == b'<' or byte == b'(' or byte == b'[' =
        depth += 1

      | closes bytes index =
        depth -= 1

      | depth == 0 and byte == b',' =
        break 'done true
      index += 1
    false

closes : &[u8] -> usize -> bool
closes bytes index =
  | bytes[index] is b')' or b']' = true
  | bytes[index] is b'>'         = index == 0 or bytes[index - 1] != b'-'
  | _                            = false

test "a nullary constructor writes as its name"
  assert_eq (write_type $ &Ty.named "u64") (Some $ "u64".to_string!)

test "unit writes as unit"
  assert_eq (write_type $ &Ty.unit!) (Some $ "()".to_string!)

test "a hole has no Rust spelling, so writing it refuses"
  assert_eq (write_type $ &Ty.hole (crate.variable.Variable.new 0)) None

test "an arrow refuses, because Rust has three spellings and Lattice picks none"
  arrow = Ty.arrow (Ty.named "u64") (Ty.named "bool")
  assert_eq (write_type $ &arrow) None "`impl Fn`, `fn` and `&dyn Fn` are not interchangeable"

test "a reference writes the way Rust writes it"
  assert_eq (write_type $ &Ty.applied "&" (vec $ Ty.named "Point")) (Some $ "&Point".to_string!)
  assert_eq (write_type $ &Ty.applied "&mut" (vec $ Ty.named "Cursor")) (Some $ "&mut Cursor".to_string!)

test "an applied type writes with angle brackets"
  held = Ty.applied "Vec" (vec $ Ty.named "u8")
  assert_eq (write_type $ &held) (Some $ "Vec<u8>".to_string!)

test "a refusal anywhere inside refuses the whole type"
  nested = Ty.applied "Vec" (vec $ Ty.hole $ crate.variable.Variable.new 1)
  assert_eq (write_type $ &nested) None "a partly written type would not compile"

test "Self resolves to the owner, at the top level and nested"
  assert_eq (with_owner (&Ty.named "Self") "Mode") (Ty.named "Mode")
  nested = Ty.applied "Result" (vec (Ty.named "Self") (Ty.named "String"))
  assert_eq (with_owner (&nested) "Lexer").to_string! "Result<Lexer, String>"

test "a name that merely contains Self is left alone"
  assert_eq (with_owner (&Ty.named "SelfRef") "Mode") (Ty.named "SelfRef")

test "with_owner leaves a hole untouched"
  held = Ty.hole $ crate.variable.Variable.new 3
  assert_eq (with_owner (&held) "Mode") held

test "a bare name reads as a nullary constructor"
  assert_eq (from_text "u64") (Ty.named "u64")

test "the unit type reads as nil"
  assert_eq (from_text "()") Ty.unit!
  assert_eq (from_text "") Ty.unit!

test "an applied type reads its arguments"
  assert_eq (from_text "Option<char>") (Ty.applied "Option" (vec $ Ty.named "char"))

test "an applied type with two arguments splits at the comma"
  read_back = from_text "Result<i32, String>"
  assert_eq read_back.to_string! "Result<i32, String>"

test "a nested application does not split on the inner comma"
  read_back = from_text "Result<Vec<u8, A>, String>"
  assert_eq read_back.to_string! "Result<Vec<u8, A>, String>"

test "an arrow reads right-associated"
  assert_eq (from_text "u64 -> bool -> char").to_string! "u64 -> bool -> char"

test "an arrow inside an application is not a top-level arrow"
  read_back = from_text "Option<u64 -> bool>"
  assert_eq read_back.to_string! "Option<u64 -> bool>"

test "a shared reference reads as an application of &"
  assert_eq (from_text "&str").to_string! "&str"

test "a unique reference reads as an application of &mut"
  assert_eq (from_text "&mut Cursor").to_string! "&mut Cursor"

test "a reference to an applied type keeps both layers"
  assert_eq (from_text "&Vec<u8>").to_string! "&Vec<u8>"

test "reading a written annotation goes through the same path"
  written = TypeExpr text: "Option<char>".to_string! span: (0, 12)
  assert_eq (read $ &written) (from_text "Option<char>")

test "a lifetime is dropped, because Lattice does not infer lifetimes"
  assert_eq (from_text "&'static str").to_string! "&str"
  assert_eq (from_text "&'a str") (from_text "&str")

test "an application of a named constructor variable reads as an application"
  m     = crate.variable.Variable.new 0
  under = vec ("M".to_string!, m)
  assert_eq (from_text_under "M<(A, B)>" $ under.as_slice!) (Ty.apply m (vec $ Ty.tuple $ vec (Ty.named "A") (Ty.named "B")))
  assert_eq (from_text_under "A -> M<B>" $ under.as_slice!) (Ty.arrow (Ty.named "A") (Ty.apply m (vec $ Ty.named "B")))
  assert_eq (from_text_under "Vec<M<u8>>" $ under.as_slice!) (Ty.applied "Vec" (vec $ Ty.apply m (vec $ Ty.named "u8")))

test "a name that is not a constructor variable still reads as a constructor"
  under = vec ("M".to_string!, crate.variable.Variable.new 0)
  assert_eq (from_text_under "Option<M>" $ under.as_slice!) (Ty.applied "Option" (vec $ Ty.named "M"))
  assert_eq (from_text_under "Option<u8>" $ under.as_slice!) (from_text "Option<u8>")

test "an application has no Rust spelling until its head is bound"
  applied = Ty.apply (crate.variable.Variable.new 0) (vec $ Ty.named "u8")
  assert_eq (write_type $ &applied) None

test "an impl Fn with arguments reads as the arrow it is called as"
  m     = crate.variable.Variable.new 0
  under = vec ("M".to_string!, m)
  assert_eq (from_text_under "impl Fn(u8) -> M<u8>" $ under.as_slice!) (Ty.arrow (Ty.named "u8") (Ty.apply m (vec $ Ty.named "u8")))
  assert_eq (from_text "impl FnOnce(A) -> Option<B>").to_string! "A -> Option<B>"
  assert_eq (from_text "impl FnMut(u8, &str) -> bool").to_string! "u8 -> &str -> bool"
  assert_eq (from_text "impl Fn((u8, u8)) -> bool").to_string! "(u8, u8) -> bool"

test "a fn pointer reads as the arrow it is called as"
  assert_eq (from_text "fn(u8) -> bool") (from_text "(u8 -> bool)")
  assert_eq (from_text "fn(u8, char) -> bool").to_string! "u8 -> char -> bool"

test "a parenthesised arrow reads as the arrow, so a printed type reads back"
  printed = (from_text "(impl Fn(char) -> bool) -> Span").to_string!
  assert_eq printed "(char -> bool) -> Span"
  assert_eq (from_text "impl Fn(char) -> bool") (from_text "(char -> bool)")
  assert_eq (from_text $ printed.as_str!) (Ty.arrow (from_text "char -> bool") (Ty.named "Span"))
  assert_eq (from_text "(u8, u8)") (Ty.tuple $ vec (Ty.named "u8") (Ty.named "u8"))

test "a tuple reads element by element and writes back the way Rust spells it"
  pair = from_text "(u32, Option<(bool, char)>)"
  assert_eq pair (Ty.tuple $ vec (Ty.named "u32") (Ty.applied "Option" (vec $ Ty.tuple $ vec (Ty.named "bool") (Ty.named "char"))))
  assert_eq (write_type $ &pair) (Some $ "(u32, Option<(bool, char)>)".to_string!)
  assert_eq pair.to_string! "(u32, Option<(bool, char)>)"

test "a one-element tuple keeps its trailing comma"
  single = from_text "(u8,)"
  assert_eq single (Ty.tuple $ vec $ Ty.named "u8")
  assert_eq (write_type $ &single) (Some $ "(u8,)".to_string!)

test "an arrow inside a tuple element does not end the element early"
  assert_eq (from_text "(impl Fn(u8) -> u8, bool)") (Ty.tuple $ vec (Ty.arrow (Ty.named "u8") (Ty.named "u8")) (Ty.named "bool"))

test "a tuple that names a lifetime keeps its written text, which reading a reference would drop"
  assert_eq (from_text "(&'static str, String)") (Ty.named "(&'static str, String)")

test "a tuple with a hole in it has no Rust spelling yet"
  open = Ty.tuple $ vec (Ty.named "u8") (Ty.hole $ crate.variable.Variable.new 0)
  assert_eq (write_type $ &open) None

test "an impl trait with one associated type reads as that trait applied to it, and prints back as written"
  read = from_text "impl Iterator<Item = (u8, char)>"
  assert_eq read (Ty.applied "impl Iterator<Item>" (vec $ Ty.tuple $ vec (Ty.named "u8") (Ty.named "char")))
  assert_eq read.to_string! "impl Iterator<Item = (u8, char)>"
  assert_eq (write_type $ &read) (Some $ "impl Iterator<Item = (u8, char)>".to_string!)
  assert_eq (from_text "impl Into<String>") (Ty.applied "impl Into" (vec $ Ty.named "String"))

test "an impl Fn with no arguments, or no return, keeps its old reading"
  assert_eq (from_text "impl Fn() -> u8") (Ty.arrow (Ty.named "impl Fn()") (Ty.named "u8"))
  assert_eq (from_text "impl Fn(u8)") (Ty.named "impl Fn(u8)")
  assert_eq (from_text "&dyn Fn(u8) -> u8") (Ty.arrow (Ty.applied "&" (vec $ Ty.named "dyn Fn(u8)")) (Ty.named "u8"))

test "an arrow is not found inside a generic bound's >"
  assert $ (from_text "Vec<u8> -> bool").is_arrow!

test "a `_` in a written type is a wildcard, wherever it sits"
  assert $ has_wildcard $ &from_text "_"
  assert $ has_wildcard $ &from_text "Result<u32, _>"
  assert $ not (has_wildcard $ &from_text "Result<u32, String>")

test "a hole in a written signature is solved from the body, and the definition counts as unwritten"
  program = (voltaic_parser.parse_source "twice : u32 -> (u32, _)\ntwice n = (n, true)\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  twice   = (found.find "twice").expect "twice"
  assert_eq (twice.judged (&outcome)).to_string! "u32 -> (u32, bool)"
  assert twice.written.is_none!
```
