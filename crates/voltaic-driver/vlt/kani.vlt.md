# Harnesses for Kani

`voltaic build --kani` exports a program's contracts to the Kani model checker. For
each public function that states a contract, this pass emits a proof harness that calls
the function on arbitrary arguments, assuming its refinements and asserting what it
ensures. [doc 123, Verifier Export](<../../../docs/123 - 125 - Verifier Export.md>) is the design.

`kani` visits the exported functions. One whose parameters cannot be made arbitrary is
refused. For the rest it rewrites the contract into checks, builds a harness, and
finally appends a `#[cfg(kani)]` module holding the harnesses and adds a conditional
`kani::Arbitrary` derive to the data types the harnesses use.

```voltaic
import voltaic_ast.{ConstructorFields, DataDecl, Expr, FnDecl, Ident, InlineRust, Item, Pattern, Program, Span, UnaryOp, Visibility}
import voltaic_diag.Code
import voltaic_lexer.{Trivia, TriviaKind}

import crate.annotate.Unresolved
import crate.assertion.{RESULT_BINDER, runtime, runtime_with}

pub KANI_BOUND : usize = 4

HARNESSES : &str = "__vlt_kani"
DERIVE : &str = "cfg_attr(kani, derive(kani::Arbitrary))"
WIDTH : usize = 100
ARBITRARY : &[&str] = &["i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize", "bool", "char"]

pub kani : &mut Program -> usize -> Vec Unresolved
kani program bound =
  datas = arbitrary_data program
  known : Vec String = (datas.iter!.map (d -> d.0.clone!)).collect!
  used : Vec String = Vec.new!
  open = Vec.new!
  harnesses : Vec String = Vec.new!
  first : Option Span = None
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Fn f =
      | not exported f                            = ()
      | refusal f known.as_slice! is Some refused =
        open.push refused
        ()
      | _                                         =
        contract f
        harnesses.push $ harness f known.as_slice! bound
        each = f.sig.params.iter!
        loop
          Some p = each.next! else break
          | &p.ty is Some t = used.extend (named (&t.text) $ known.as_slice!)
        | first.is_none! =
          first = Some f.span
  | first is Some span =
    | not open.is_empty! = open
    | _                  =
      derive program datas.as_slice! used
      program.items.push (Item.InlineRust (InlineRust
        code: module_of $ harnesses.as_slice!
        span: span
        leading: vec (spacer span) (attribute (String.from "cfg(kani)") span)))
      open
  | _                  = open
```

A function is exported when it is public and has a refinement or an `ensures`.
`refusal` names the first parameter the harness could not construct.

```voltaic
exported : &FnDecl -> bool
exported f = f.visibility == Visibility.Public and (f.sig.ensures.is_some! or f.clauses.iter!.any (c -> not c.refinements.is_empty!))

refusal : &FnDecl -> &[String] -> Option Unresolved
refusal f datas = 'done
  name = &f.name.text
  | f.owner.is_some! or f.member                            = Some $ refused f (format "`{name}` is a method with a refinement, and `--kani` exports only top-level functions: a harness calls the function by its path, and a method needs a receiver built first") Code.KaniShape
  | f.clauses.len! != 1                                     =
    count = f.clauses.len!
    Some $ refused f (format "`{name}` has {count} clauses, and Kani's contract is one per function: write it as one clause with a guard ladder to export it with `--kani`") Code.KaniShape
  | f.clauses[0].patterns.iter!.any (p -> not bound_name p) = Some $ refused f (format "a parameter of `{name}` is a pattern, not a name, and the contract `--kani` writes names every parameter: bind each one to a name, and match in the body") Code.KaniShape
  | not f.sig.generics.is_empty!                            = Some $ refused f (format "`{name}` is generic, and the harness `--kani` writes calls it with an arbitrary value for each parameter, which needs one concrete type") Code.KaniParameter
  | _                                                       =
    it = f.sig.params.iter!.zip f.clauses[0].patterns.iter!
    loop
      Some pair = it.next! else break
      | not arbitrary pair.0 datas =
        shown =
          | pair.1 is Pattern.Binding bound = bound.text.clone!
          | _                               = String.from "_"
        written = pair.0.ty.as_ref!.map_or (String.from "?") (t -> t.text.trim!.to_string!)
        break 'done Some $ refused f (format "the parameter `{shown}` of `{name}` is a `{written}`, for which `--kani` has no arbitrary value, so it cannot write the harness that checks the contract: a parameter is an integer, `bool`, `char`, a tuple, `Option`, array or plain `data` of those, a `Vec` or slice of them, or a reference to one") Code.KaniParameter
    None

bound_name : &Pattern -> bool
bound_name (Pattern.Binding _) = true
bound_name _ = false

arbitrary : &voltaic_ast.Param -> &[String] -> bool
arbitrary p datas = p.ty.as_ref!.is_some_and (t -> (harness_value (&t.text) datas KANI_BOUND).is_some!)
```

`arbitrary_data` lists the program's data types whose fields are all types Kani can
generate, and `derive` attaches the derive to the ones used.

```voltaic
arbitrary_data : &Program -> Vec (String, Vec String)
arbitrary_data program =
  kept : Vec (String, Vec String) = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Data d and plain d = kept.push (d.name.text.clone!, field_types d)
  loop
    names : Vec String = (kept.iter!.map (k -> k.0.clone!)).collect!
    before             = kept.len!
    kept.retain (k -> k.1.iter!.all (t -> admissible t $ names.as_slice!))
    | kept.len! == before =
      break
  kept

plain : &DataDecl -> bool
plain d = d.generics.is_empty! and d.params.is_empty! and d.refinement.is_none! and d.range.is_none! and not d.is_union and not d.is_states!

field_types : &DataDecl -> Vec String
field_types d =
  found = Vec.new!
  it = d.constructors.iter!
  loop
    Some c = it.next! else break
    | &c.fields is ConstructorFields.Tuple types   = found.extend (types.iter!.map (t -> t.text.clone!))
    | &c.fields is ConstructorFields.Record fields = found.extend (fields.iter!.map (f -> f.ty.text.clone!))
    | _                                            = ()
  found

named : &str -> &[String] -> Vec String
named written datas =
  found = Vec.new!
  it = written.split ((c : char) -> not (c.is_alphanumeric! or c == '_'))
  loop
    Some word = it.next! else break
    | datas.iter!.any (d -> d == word) = found.push word.to_string!
  found

derive : &mut Program -> &[(String, Vec String)] -> Vec String -> ()
derive program datas used =
  names : Vec String = (datas.iter!.map (d -> d.0.clone!)).collect!
  wanted : Vec String = Vec.new!
  queue = used
  loop
    Some next = queue.pop! else break
    | wanted.contains (&next) = ()
    | _                       =
      | datas.iter!.find (d -> d.0 == next) is Some d =
        it = d.1.iter!
        loop
          Some t = it.next! else break
          queue.extend (named t $ names.as_slice!)
      wanted.push next
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Data d and wanted.contains (&d.name.text) = d.leading.push (attribute DERIVE.to_string! d.span)
```

Which types are admissible, read off a type's text: the primitive integers, `bool` and
`char`, the listed data types, and tuples, arrays, options and references of those.
`harness_value` gives the expression that builds an arbitrary value of a type, with
collections bounded by the given length.

```voltaic
grouped : &str -> char -> char -> Option (&str)
grouped t open close = 'done
  | not t.starts_with open or not t.ends_with close or t.len! < 2 = None
  | _                                                             =
    depth : i32 = 0
    it = t.char_indices!
    loop
      Some pair = it.next! else break
      | pair.1 == '(' or pair.1 == '[' or pair.1 == '<' = depth += 1
      | pair.1 == ')' or pair.1 == ']' or pair.1 == '>' = depth -= 1
      closed = depth == 0 and pair.0 + 1 < t.len!
      | closed =
        break 'done None
    Some $ &t[1..t.len! - 1]

parts_of : &str -> Vec String
parts_of text =
  found       = Vec.new!
  current     = String.new!
  depth : i32 = 0
  it = text.chars!
  loop
    Some c = it.next! else break
    | c == ',' and depth == 0 = found.push (std.mem.take $ &mut current)
    | _                       =
      | c == '(' or c == '[' or c == '<' = depth += 1
      | c == ')' or c == ']' or c == '>' = depth -= 1
      current.push c
  | not current.trim!.is_empty! = found.push current
  found

admissible : &str -> &[String] -> bool
admissible written datas =
  t = written.trim!
  | ARBITRARY.contains (&t) or datas.iter!.any (d -> d == t)                   = true
  | (t.strip_prefix "Option<").and_then (r -> r.strip_suffix '>') is Some rest = admissible rest datas
  | grouped t '(' ')' is Some inner                                            = (parts_of inner).iter!.all (p -> admissible p datas)
  | grouped t '[' ']' is Some inner                                            = (inner.rsplit_once ';').is_some_and (p -> admissible p.0 datas)
  | _                                                                          = false

harness_value : &str -> &[String] -> usize -> Option (String, bool)
harness_value written datas bound =
  t = written.trim!
  | t.strip_prefix "&mut " is Some rest = borrowed rest datas bound true
  | t.strip_prefix '&' is Some rest     = borrowed rest datas bound false
  | _                                   = owned t datas bound

owned : &str -> &[String] -> usize -> Option (String, bool)
owned t datas bound =
  | (t.strip_prefix "Vec<").and_then (r -> r.strip_suffix '>') is Some item and admissible item datas = Some (format "kani::vec::any_vec::<_, {bound}>()", true)
  | admissible t datas                                                                                = Some (String.from "kani::any()", false)
  | _                                                                                                 = None

borrowed : &str -> &[String] -> usize -> bool -> Option (String, bool)
borrowed rest datas bound unique =
  t = rest.trim!
  mark =
    | unique = "&mut "
    | _      = "&"
  maker =
    | unique = "any_slice_of_array_mut"
    | _      = "any_slice_of_array"
  | grouped t '[' ']' is Some inner and not inner.contains ';' and admissible inner datas = Some (format "kani::slice::{maker}({mark}kani::any::<[_; {bound}]>())", true)
  | _                                                                                     = (owned t datas bound).map (made -> (format "{mark}{made.0}", made.1))
```

`contract` turns a function's refinements and its `ensures` into runtime checks
through [`assertion`](assertion.vlt.md).

```voltaic
refused : &FnDecl -> String -> Code -> Unresolved
refused f shown code = Unresolved name: f.name.text.clone! shown: shown span: f.name.span code: code related: Vec.new!

contract : &mut FnDecl -> ()
contract f =
  span = f.name.span
  written : Vec String = Vec.new!
  it = f.clauses[0].refinements.iter!
  loop
    Some r = it.next! else break
    shown = voltaic_emit.emit_expr (&runtime (&r.predicate)) 0
    written.push (format "cfg_attr(kani, kani::requires({shown}))")
  pairs = f.sig.params.iter!.zip f.clauses[0].patterns.iter!
  loop
    Some pair = pairs.next! else break
    | pair.1 is Pattern.Binding bound and pair.0.ty.as_ref!.is_some_and (t -> t.text.trim!.starts_with "&mut ") =
      target = voltaic_ast.rust_word $ &bound.text
      written.push (format "cfg_attr(kani, kani::modifies({target}))")
  | &f.sig.ensures is Some stated =
    shown = voltaic_emit.emit_expr (&runtime_with (&stated.predicate) (&dereferenced span)) 0
    written.push (format "cfg_attr(kani, kani::ensures(|{RESULT_BINDER}| {shown}))")
  each = written.into_iter!
  loop
    Some text = each.next! else break
    f.leading.push (attribute text span)

dereferenced : Span -> Expr
dereferenced span = Expr.Paren
  inner: Box.new (Expr.Unary
    op: UnaryOp.Deref
    operand: Box.new $ Expr.Ident (Ident text: RESULT_BINDER.to_string! span: span)
    span: span)
  span: span
```

`harness` prints one proof function and `module_of` the module around them all.

```voltaic
harness : &FnDecl -> &[String] -> usize -> String
harness f datas bound =
  name = voltaic_ast.rust_word $ &f.name.text
  made : Vec (String, bool) = (f.sig.params.iter!.map (p -> (p.ty.as_ref!.and_then (t -> harness_value (&t.text) datas bound)).unwrap_or (String.from "kani::any()", false))).collect!
  args : Vec String = (made.iter!.map (m -> m.0.clone!)).collect!
  depth = bound + 1
  unwind =
    | made.iter!.any (m -> m.1) = format "    \#[kani::unwind({depth})]\n"
    | _                         = String.new!
  joined = args.join ", "
  call =
    | joined.len! + name.len! + 24 <= WIDTH = format "        let _ = super::{name}({joined});\n"
    | _                                     =
      rows = args.join ",\n            "
      format "        let _ = super::{name}(\n            {rows},\n        );\n"
  format "    \#[kani::proof_for_contract(super::{name})]\n{unwind}    fn {name}() {{\n{call}    }}\n"

module_of : &[String] -> String
module_of harnesses =
  body = harnesses.join "\n"
  format "mod {HARNESSES} {{\n{body}}}\n"

attribute : String -> Span -> Trivia
attribute text span = Trivia kind: TriviaKind.Attribute text: text span: span

spacer : Span -> Trivia
spacer span = Trivia kind: TriviaKind.BlankLines text: String.new! span: span

test "a parameter's arbitrary value follows its written type"
  datas = vec $ String.from "Account"
  made  = (t : &str) -> (harness_value t datas.as_slice! 4).map (m -> m.0)
  assert_eq (made "u64") (Some $ String.from "kani::any()")
  assert_eq (made "&Account") (Some $ String.from "&kani::any()")
  assert_eq (made "(u8, Option<bool>)") (Some $ String.from "kani::any()")
  assert_eq (made "[u8; 16]") (Some $ String.from "kani::any()")
  assert_eq (made "&[i64]") (Some $ String.from "kani::slice::any_slice_of_array(&kani::any::<[_; 4]>())")
  assert_eq (made "&mut [i64]") (Some $ String.from "kani::slice::any_slice_of_array_mut(&mut kani::any::<[_; 4]>())")
  assert_eq (made "&Vec<u8>") (Some $ String.from "&kani::vec::any_vec::<_, 4>()")
  assert_eq (made "&str") None
  assert_eq (made "String") None
  assert_eq (made "Box<Account>") None
  assert_eq (made "&'a u8") None

test "a group is one bracketed run, not two side by side"
  assert_eq (grouped "(u8, bool)" '(' ')') (Some "u8, bool")
  assert_eq (grouped "[u8; 4]" '[' ']') (Some "u8; 4")
  assert_eq (grouped "(u8)(u8)" '(' ')') None
  assert_eq (grouped "(u8) -> (u8)" '(' ')') None
```
