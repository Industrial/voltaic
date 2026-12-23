# Kinds

A kind here is an arity: how many arguments a type constructor takes. Lattice reads it from
how a constructor variable is written, never from a declaration, and admits constructors of
one and of two arguments ([doc 115 §2](<../../../docs/115 - 117 - Kinds Beyond One Argument.md#2-kinds-are-still-arity-and-they-are-read-from-use>),
[doc 103 §2.1](<../../../docs/103 - 105 - Specialised Classes.md#21-kinds-are-arity-and-only-----is-admitted>)).
This page decides which classes are higher-kinded and at what arity, and reports every
written type that applies a constructor variable inconsistently.

```voltaic
import std::fmt::{Display, Formatter, Result}

import voltaic_ast::Span
```

`KindFault` names each way a use can be wrong, and a `KindError` is one fault with the name
and span it concerns. `new` builds one, and each fault displays as the sentence the
diagnostic prints.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data KindFault
  = Arity
  | ArityTwo
  | Bare
  | Beyond
  | FieldEscape
  | ReceiverMember
  | ManyParameters
  | Undecided

@derive Debug Clone PartialEq Eq
pub data KindError
  pub fault KindFault
  pub name  String
  pub span  Span

KindError::new : KindFault -> &str -> Span -> Self
KindError::new fault name span = KindError {
  fault,
  name = name.to_string (),
  span,
}

instance Display KindError
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f =
    | it.fault is KindFault::Arity          = write! \-> f \-> "`{it.name}` is a type constructor of one argument, and is applied here to more than one"
    | it.fault is KindFault::ArityTwo       = write! \-> f \-> "`{it.name}` is a type constructor of two arguments, and is applied here to another number"
    | it.fault is KindFault::Bare           = write! \-> f \-> "`{it.name}` is a type constructor, not a type, and needs its argument"
    | it.fault is KindFault::Beyond         = write! \-> f \-> "`{it.name}` is applied to more than two arguments, and a constructor variable takes one argument or two"
    | it.fault is KindFault::FieldEscape    = write! \-> f \-> "a field cannot hold the type constructor `{it.name}`"
    | it.fault is KindFault::ReceiverMember = write! \-> f \-> "`{it.name}` takes a receiver, so its class cannot apply its parameter"
    | it.fault is KindFault::ManyParameters = write! \-> f \-> "`{it.name}` applies a parameter but has more than one, and a higher-kinded class has exactly one"
    | it.fault is KindFault::Undecided      = write! \-> f \-> "the kind of `{it.name}` is not settled: it is applied to one argument in one place and to two in another, and a use that settles it writes the same number everywhere"
```

`is_higher_kinded` is true for a class with one parameter that some member applies to
arguments and whose members take no receiver
([doc 103 §2.2](<../../../docs/103 - 105 - Specialised Classes.md#22-what-makes-a-class-higher-kinded-is-syntactic>)).
`class_arity` is the one arity its members apply the parameter at, and
`constructor_variables` lists a signature's type variables bounded by a higher-kinded
class.

```voltaic
pub is_higher_kinded : &ClassDecl -> bool
is_higher_kinded declared =
  | declared.params.len () != 1 =
    return false
  parameter = TypeApp::rust_name $ &declared.params[0].text
  applies declared (&parameter) && !(methods_of declared).iter ().any (\f -> takes_receiver f)

pub class_arity : &ClassDecl -> Option usize
class_arity declared =
  | declared.params.len () != 1 =
    return None
  parameter = TypeApp::rust_name $ &declared.params[0].text
  arities   = applied_arities declared $ &parameter
  | arities.len () == 1 =
    return Some arities[0]
  None

pub constructor_variables : &Signature -> &[String] -> Vec String
constructor_variables sig kinded =
  mut found = Vec::new ()
  mut it = sig.bounds.iter ()
  loop
    Some bound = it.next () else break
    | kinded.contains (&bound.1) && !found.contains (&bound.0) = found.push (bound.0.clone ())
  found
```

`check` is the entry point. It checks each class, records the higher-kinded ones with their
arity, then checks every function signature against those and every data declaration's
fields.

```voltaic
pub check : &Program -> Vec KindError
check program =
  mut found  = Vec::new ()
  mut kinded = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Class declared =
      found.extend (check_class declared)
      | is_higher_kinded declared && class_arity declared is Some arity = kinded.push (declared.name.text.clone (), arity)
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f = found.extend (check_signature (&f.sig) $ kinded.as_slice ())

    | item is Item::Data held = found.extend (check_fields held)
  found
```

`check_class` refuses a class that applies its parameter while having more than one
parameter or a member with a receiver, applies it at two arities, or at more than two, and
otherwise checks each member's written types against the arity. `check_signature` does the
same for the constructor variables of a function, taking each arity from its bounds with
`bound_arities`. `applied_arities` lists the arities a class's members apply a parameter at.

```voltaic
check_class : &ClassDecl -> Vec KindError
check_class declared =
  parameters : Vec String = (declared.params.iter ().map (\p -> TypeApp::rust_name $ &p.text)).collect ()
  | !parameters.iter ().any (\p -> applies declared p) =
    return Vec::new ()

  | parameters.len () != 1 =
    return vec! \-> KindError::new KindFault::ManyParameters (&declared.name.text) declared.name.span
  mut found = Vec::new ()
  mut it = (methods_of declared).into_iter ()
  loop
    Some f = it.next () else break
    | takes_receiver f = found.push (KindError::new KindFault::ReceiverMember (&f.name.text) f.name.span)
  | !found.is_empty () =
    return found
  parameter = &parameters[0]
  arities   = applied_arities declared parameter
  | arities.len () > 1 =
    return vec! \-> KindError::new KindFault::Undecided parameter declared.name.span

  | arities[0] > 2 =
    return vec! \-> KindError::new KindFault::Beyond parameter declared.name.span
  mut it = (methods_of declared).into_iter ()
  loop
    Some f = it.next () else break
    found.extend (check_uses ((written_types $ &f.sig).as_slice ()) parameter arities[0])
  found

check_signature : &Signature -> &[(String, usize)] -> Vec KindError
check_signature sig kinded =
  written            = written_types sig
  names : Vec String = (kinded.iter ().map (\k -> k.0.clone ())).collect ()
  mut found          = Vec::new ()
  mut it = (constructor_variables sig $ names.as_slice ()).into_iter ()
  loop
    Some name = it.next () else break
    arities = bound_arities sig (&name) kinded
    | arities.len () > 1 =
      at = (written.iter ().find (\t -> is_applied (&t.text) $ &name)).map_or sig.span (\t -> t.span)
      found.push (KindError::new KindFault::Undecided (&name) at)
      continue

    | arities.first () is Some arity = found.extend (check_uses (written.as_slice ()) (&name) $ *arity)
  found

bound_arities : &Signature -> &str -> &[(String, usize)] -> Vec usize
bound_arities sig name kinded =
  mut found = Vec::new ()
  mut it = sig.bounds.iter ()
  loop
    Some bound = it.next () else break
    | bound.0 == name && kinded.iter ().find (\k -> k.0 == bound.1) is Some held && !found.contains (&held.1) = found.push held.1
  found

applied_arities : &ClassDecl -> &str -> Vec usize
applied_arities declared parameter =
  mut found = Vec::new ()
  mut it = (methods_of declared).into_iter ()
  loop
    Some f = it.next () else break
    mut it1 = (written_types $ &f.sig).into_iter ()
    loop
      Some t = it1.next () else break
      mut it2 = (uses (&t.text) parameter).into_iter ()
      loop
        Some one = it2.next () else break
        | one is Some n && !found.contains (&n) = found.push n
  found
```

`check_fields` checks a data declaration's generic parameters against its fields. A record
of one constructor may hold a parameter applied to one argument, which makes it
higher-kinded data ([doc 115 §5.1](<../../../docs/115 - 117 - Kinds Beyond One Argument.md#51-what-is-admitted>));
anywhere else an applied parameter escapes into a field. `is_record` tests that shape,
`wraps_data` asks whether a file declares such data, and `wrapped_parameters` lists the
parameters a record applies.

```voltaic
check_fields : &DataDecl -> Vec KindError
check_fields held =
  mut written = Vec::new ()
  mut it = held.constructors.iter ()
  loop
    Some constructor = it.next () else break
    | &constructor.fields is ConstructorFields::Record fields =
      mut it1 = fields.iter ()
      loop
        Some field = it1.next () else break
        written.push (&field.ty)
      ()
    | &constructor.fields is ConstructorFields::Tuple every   =
      mut it1 = every.iter ()
      loop
        Some t = it1.next () else break
        written.push t
      ()
    | &constructor.fields is ConstructorFields::Unit          = ()
  mut found = Vec::new ()
  mut it = held.generics.iter ()
  loop
    Some generic = it.next () else break
    mut seen : Vec (&TypeExpr, Option usize) = Vec::new ()
    mut it1 = written.iter ()
    loop
      Some t = it1.next () else break
      mut it2 = (uses (&t.text) generic).into_iter ()
      loop
        Some one = it2.next () else break
        seen.push (*t, one)
    | !seen.iter ().any (\s -> s.1.is_some ()) =
      continue
    once = is_record held && seen.iter ().any (\s -> s.1 == Some 1)
    mut it1 = seen.iter ()
    loop
      Some s = it1.next () else break
      | !once && s.1.is_some () = found.push (KindError::new KindFault::FieldEscape generic s.0.span)
      | once && s.1.is_none ()  = found.push (KindError::new KindFault::Bare generic s.0.span)
      | once && s.1 != Some 1   = found.push (KindError::new KindFault::Undecided generic s.0.span)
  found

is_record : &DataDecl -> bool
is_record held =
  [only] = held.constructors.as_slice () else return false
  | &only.fields is ConstructorFields::Record _ = true
  | _                                           = false

pub(crate) wraps_data : &Program -> bool
wraps_data program =
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Data held && !(wrapped_parameters held).is_empty () =
      return true
  false

pub wrapped_parameters : &DataDecl -> Vec String
wrapped_parameters held =
  mut found = Vec::new ()
  | !is_record held =
    return found
  mut it = held.generics.iter ()
  loop
    Some generic = it.next () else break
    mut it1 = held.constructors.iter ()
    loop
      Some constructor = it1.next () else break
      | &constructor.fields is ConstructorFields::Record fields && fields.iter ().any (\f -> is_applied (&f.ty.text) generic) && !found.contains generic = found.push (generic.clone ())
      | &constructor.fields is ConstructorFields::Tuple every && every.iter ().any (\t -> is_applied (&t.text) generic) && !found.contains generic       = found.push (generic.clone ())
      | _                                                                                                                                                = ()
  found
```

`check_uses` reports each written use of a name that is bare or applied at the wrong arity.
`applies`, `methods_of`, `takes_receiver` and `written_types` read a class's members and a
signature's written types.

```voltaic
check_uses : &[&TypeExpr] -> &str -> usize -> Vec KindError
check_uses written name arity =
  fault =
    | arity == 1 = KindFault::Arity
    | _          = KindFault::ArityTwo
  mut found = Vec::new ()
  mut it = written.iter ()
  loop
    Some t = it.next () else break
    mut it1 = (uses (&t.text) name).into_iter ()
    loop
      Some one = it1.next () else break
      | one.is_none ()    = found.push (KindError::new KindFault::Bare name t.span)
      | one != Some arity = found.push (KindError::new fault name t.span)
  found

applies : &ClassDecl -> &str -> bool
applies declared parameter =
  mut it = (methods_of declared).into_iter ()
  loop
    Some f = it.next () else break
    mut it1 = (written_types $ &f.sig).into_iter ()
    loop
      Some t = it1.next () else break
      | is_applied (&t.text) parameter =
        return true
  false

methods_of : &ClassDecl -> Vec (&FnDecl)
methods_of declared =
  mut found = Vec::new ()
  mut it = declared.members.iter ()
  loop
    Some member = it.next () else break
    | member is ClassMember::Method f = found.push f
  found

takes_receiver : &FnDecl -> bool
takes_receiver f = f.sig.params.iter ().any (\p -> (crate::mode::Mode::of_receiver $ &p.name.text).is_some ())

written_types : &Signature -> Vec (&TypeExpr)
written_types sig =
  mut found = Vec::new ()
  mut it = sig.params.iter ()
  loop
    Some p = it.next () else break
    | p.ty.as_ref () is Some written = found.push written
  | sig.ret.as_ref () is Some written = found.push written
  found
```

`is_applied` and `uses` scan the text of a written type for a name as a whole word that is
not a path segment, and record each use as bare or with its argument count, which
`arity_at` counts at the top level of the angle brackets, stepping over an arrow's `>`. The
tests check that scan.

```voltaic
is_applied : &str -> &str -> bool
is_applied text name = (uses text name).iter ().any (\one -> one.is_some ())

uses : &str -> &str -> Vec (Option usize)
uses text name =
  chars : Vec char = text.chars ().collect ()
  n = chars.len ()
  mut found = Vec::new ()
  mut i = 0
  loop
    | !(i < n) =
      break

    | !is_word chars[i] =
      i += 1
      continue
    start = i
    loop
      | !(i < n && is_word chars[i]) =
        break
      i += 1
    word : String = chars[start..i].iter ().collect ()
    after_colons  = start >= 2 && chars[start - 2] == ':' && chars[start - 1] == ':'
    | word != name || after_colons =
      continue

    | i < n && chars[i] == '<' = found.push (Some $ arity_at (chars.as_slice ()) i)
    | _                        = found.push None
  found

arity_at : &[char] -> usize -> usize
arity_at chars open =
  mut depth = 0
  mut count = 1
  mut i     = open + 1
  loop
    | !(i < chars.len ()) =
      break
    c = chars[i]
    | c == '<' || c == '(' || c == '[' =
      depth += 1
    | c == '>' && chars[i - 1] != '-'  =
      | depth == 0 =
        return count
      depth -= 1
    | c == ')' || c == ']'             =
      depth -= 1
    | c == ',' && depth == 0           =
      count += 1
    i += 1
  count

is_word c = c.is_alphanumeric () || c == '_'

test "a use followed by angle brackets counts its top-level arguments"
  assert_eq! \-> uses "M<A>" "M" \-> vec! \-> Some 1
  assert_eq! \-> uses "M<Vec<A, B>, C>" "M" \-> vec! \-> Some 2
  assert_eq! \-> uses "A -> M<B>" "M" \-> vec! \-> Some 1

test "a use with no angle brackets is bare"
  assert_eq! \-> uses "M" "M" \-> vec! \-> None
  assert_eq! \-> uses "Option<M>" "M" \-> vec! \-> None

test "a longer name or a path segment is not a use"
  assert! \-> (uses "MM<A>" "M").is_empty ()
  assert! \-> (uses "std::M<A>" "M").is_empty ()

test "an arrow inside the brackets does not close them"
  assert_eq! \-> uses "M<impl Fn(A) -> B>" "M" \-> vec! \-> Some 1
```
