# Refined types and measures

This module reads the two declarations that give the refinement solver facts about a
`data` type. A refined type states a predicate on its one field and names the checking
constructor that enforces it where a value enters the program; a measure is a function
over a `data`, one equation per constructor, that predicates may call
([doc 95 §1.3](<../../../docs/95 - 97 - Refinements.md#13-the-fragment>),
[§10.13](<../../../docs/95 - 97 - Refinements.md#1013-refinements-at-the-boundary-the-one-exception-to-erasure-52>),
[§10.16](<../../../docs/95 - 97 - Refinements.md#1016-measures-structural-recursion-without-a-quantifier-134>)).
Each reader answers either the fact or a `Problem` the driver reports.

```voltaic
import voltaic_ast::Span

import crate::fragment::{read, term_of}
import crate::hypothesis::is_constructor
import crate::predicate::{LEN, integer_kind}
import crate::solver::{highest, lowest}
```

A predicate about a refined type's field names it as `SUBJECT`, `it.0`.

```voltaic
pub const SUBJECT : &str = "it.0"
```

A `Checked` is one refined type: its name, its constructor, the checking function, the
predicate and whether it came from a ranged declaration. `granted` restates the predicate
about a binder that holds such a value, which is what a function receiving one may assume;
`demanded` restates it about a name, which is what passing one must prove. A `Problem` is a
refusal with its span and whether it is the decidable fragment that refused.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Checked
  pub type_name   String
  pub constructor String
  pub check       String
  pub predicate   Predicate
  pub span        Span
  pub ranged      bool

  pub granted : &Self -> &str -> Predicate
  granted binder = renamed (&predicate) SUBJECT $ &format! \-> "{binder}.0"

  pub demanded : &Self -> &str -> Predicate
  demanded name = renamed (&predicate) SUBJECT name

@derive Debug Clone PartialEq Eq
pub data Problem
  pub message  String
  pub span     Span
  pub fragment bool
```

A `Measure` is a name, its equations, its span and the kind it returns; an `Equation` is a
constructor, the names it binds for the constructor's fields and the body as a linear term.
`instances` turns a measure into the facts a query needs. If no predicate calls the
measure it adds nothing. Otherwise it gives each nullary constructor its value, and for
each application of a constructor that appears in the predicates it states the measure of
that value as the equation's body with the arguments substituted. `ranged` adds the bounds
of an integer result to each measured value, so the solver knows the integer's range.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Equation
  pub constructor String
  pub fields      (Vec String)
  pub body        Term

@derive Debug Clone PartialEq Eq
pub data Measure
  pub name      String
  pub equations (Vec Equation)
  pub span      Span
  pub kind      String

  ranged : &Self -> Term -> &mut Vec Predicate -> ()
  ranged subject found =
    | !integer_kind (&kind) =
      return ()
    low  = Predicate::compare (subject.clone ()) Comparison::AtLeast (lowest $ &kind)
    high = Predicate::compare subject Comparison::AtMost (highest $ &kind)
    | found.contains (&low) =
      return ()
    found.push low
    found.push high
    ()

  pub instances : &Self -> &[Predicate] -> Vec Predicate
  instances among =
    | !among.iter ().any (\p -> p.functions ().iter ().any (\f -> f.0 == name)) =
      return Vec::new ()
    mut built = Vec::new ()
    mut each = among.iter ()
    loop
      Some p = each.next () else break
      mut calls = p.applications ().into_iter ()
      loop
        Some call = calls.next () else break
        | !built.contains (&call) = built.push call
    mut found = Vec::new ()
    mut each = equations.iter ()
    loop
      Some equation = each.next () else break
      constant = vec! \-> Term::variable $ &equation.constructor
      | equation.fields.is_empty () = found.push (Predicate::compare (Term::application (&name) constant) Comparison::Same (equation.body.clone ()))
    mut each = built.iter ()
    loop
      Some call = each.next () else break
      Some equation = equations.iter ().find (\e -> e.constructor == call.function && !e.fields.is_empty () && e.fields.len () == call.args.len ()) else continue
      mut map = BTreeMap::new ()
      mut pairs = equation.fields.iter ().zip (call.args.iter ())
      loop
        Some pair = pairs.next () else break
        map.insert (pair.0.clone ()) (pair.1.clone ())
      value    = Term::application (&call.function) (call.args.clone ())
      measured = Term::application (&name) (vec! \-> value)
      it.ranged (measured.clone ()) (&mut found)
      found.push (Predicate::compare measured Comparison::Same (equation.body.substituted $ &map))
    mut each = built.iter ()
    loop
      Some call = each.next () else break
      | call.function == name = it.ranged (Term::application (&call.function) (call.args.clone ())) (&mut found)
    found
```

`measures` finds every function marked `@voltaic::measure` and reads each with
`measure_of`, which refuses anything but one parameter of a `data` declared in the same
file and a result that is an integer or `bool`, reads each clause with `equation_of`, and
requires exactly one equation per constructor. `data_named` finds the declaration.

```voltaic
pub measures : &Program -> Vec (String, Result Measure Problem)
measures program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && f.leading.iter ().any (\t -> t.kind == voltaic_ast::TriviaKind::Attribute && t.text.trim () == "voltaic::measure") = found.push (f.name.text.clone (), measure_of f program)
    | _                                                                                                                                        = ()
  found

const INTEGERS : [&str; 12] = ["i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize"]

measure_of : &FnDecl -> &Program -> Result Measure Problem
measure_of f program =
  name = &f.name.text
  | f.sig.params.len () != 1 =
    return Err $ problem (format! \-> "the measure `{name}` must take exactly one parameter, a value of a `data` declared in this file") f.name.span true
  Some written = &f.sig.params[0].ty else return Err $ problem (format! \-> "the measure `{name}` must write its parameter's type, a `data` declared in this file") f.name.span true
  Some ret = &f.sig.ret else return Err $ problem (format! \-> "the measure `{name}` must write its result type, an integer type or `bool`") f.name.span true
  result  = ret.text.trim ()
  boolean = result == "bool"
  | !boolean && !INTEGERS.contains (&result) =
    return Err $ problem (format! \-> "the measure `{name}` must return an integer type or `bool`, not `{result}`") ret.span true
  type_name = (written.text.trim ().trim_start_matches '&').trim ()
  Some d = data_named program type_name else return Err $ problem (format! \-> "the measure `{name}` must take a `data` declared in this file, and `{type_name}` is not one") written.span true
  mut equations : Vec Equation = Vec::new ()
  mut it = f.clauses.iter ()
  loop
    Some clause = it.next () else break
    equation = (equation_of name clause d boolean result)?
    | equations.iter ().any (\e -> e.constructor == equation.constructor) =
      return Err $ problem (format! \-> "the measure `{name}` has two equations for `{equation.constructor}`: a measure has exactly one per constructor") clause.span true
    equations.push equation
  mut it = d.constructors.iter ()
  loop
    Some constructor = it.next () else break
    | !equations.iter ().any (\e -> e.constructor == constructor.name.text) =
      return Err $ problem (format! \-> "the measure `{name}` has no equation for `{constructor.name.text}`: a measure has exactly one per constructor of `{type_name}`") f.name.span true
  Ok (Measure {
    name = name.clone (),
    equations,
    span = f.span,
    kind = result.to_string (),
  })

data_named : &'a Program -> &str -> Option (&'a DataDecl)
data_named program name =
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Data d && d.name.text == name =
      return Some d
    | _                                           = ()
  None
```

`equation_of` accepts a clause with one constructor pattern, one expression and no guard.
`constructor_of` reads the pattern's constructor and the names it binds, naming a `_`
field `__vlt_f` and its position, and `field_count` checks the pattern binds every field.
`body_of` reads the body as a term, or as 0 or 1 for a `bool` measure, refusing anything
outside the fragment. `stray_in` refuses a body that names something other than the bound
fields or that recurses on anything but one of them, and `sub_term` is that test.

```voltaic
equation_of : &str -> &Clause -> &DataDecl -> bool -> &str -> Result Equation Problem
equation_of name clause d boolean kind =
  shape = format! \-> "each equation of the measure `{name}` must match one constructor of `{d.name.text}`, naming each field or writing `_`, and be one expression with no guard"
  | clause.patterns.as_slice () is [pattern] && &clause.body is ClauseBody::Plain block && block.stmts.len () == 1 && clause.wheres.is_empty () =
    Some pair = constructor_of pattern else return Err $ problem shape clause.span true
    Some declared = d.constructors.iter ().find (\c -> c.name.text == pair.0) else return Err $ problem shape clause.span true
    | field_count declared != Some (pair.1.len ()) =
      return Err $ problem shape clause.span true
    body = (body_of name (&block.stmts[0].expr) boolean kind)?
    | stray_in name (&body) (&pair.1) is Some subterm =
      return Err $ problem (format! \-> "the measure `{name}` may name only the fields its equation binds, and recurse only on one of them, a direct sub-term of the value it matches: `{subterm}` is neither") (block.stmts[0].expr.span ()) true
    return Ok (Equation {
      constructor = pair.0,
      fields = pair.1,
      body,
    })
  Err $ problem shape clause.span true

constructor_of : &Pattern -> Option (String, Vec String)
constructor_of pattern =
  | pattern is Pattern::Binding name =
    return Some (name.text.clone (), Vec::new ())

  | pattern is Pattern::Apply { path, args, .. } =
    mut fields = Vec::new ()
    mut it = args.iter ().enumerate ()
    loop
      Some pair = it.next () else break
      | pair.1 is Pattern::Binding field && !is_constructor (&field.text) = fields.push (field.text.clone ())
      | pair.1 is Pattern::Wildcard _                                     = fields.push (format! \-> "__vlt_f{pair.0}")
      | _                                                                 =
        return None
    return Some (path.clone (), fields)
  None

field_count : &Constructor -> Option usize
field_count constructor =
  | &constructor.fields is ConstructorFields::Unit         = Some 0
  | &constructor.fields is ConstructorFields::Tuple fields = Some $ fields.len ()
  | _                                                      = None

body_of : &str -> &Expr -> bool -> &str -> Result Term Problem
body_of name e boolean kind =
  | boolean && e is Expr::Bool { value, .. } =
    | *value =
      return Ok $ Term::literal 1
    return Ok $ Term::literal 0

  | boolean                  =
    return Err $ problem (format! \-> "each equation of the `bool` measure `{name}` must be `true` or `false`") (e.span ()) true
  | term_of e is Err refusal =
    return Err $ problem (format! \-> "the measure `{name}` is outside the decidable fragment at `{refusal.subterm}`: {refusal.rule}") refusal.span true
  Ok $ (term_of e).unwrap_or_default ().typed (&[]) kind

stray_in : &str -> &Term -> &[String] -> Option String
stray_in name body fields =
  | body.weights.keys ().find (\w -> !fields.contains w) is Some w =
    return Some $ w.clone ()
  mut it = body.applied.keys ()
  loop
    Some call = it.next () else break
    | call.function != name || call.args.len () != 1 || !sub_term (&call.args[0]) fields =
      return Some $ call.to_string ()
  None

sub_term : &Term -> &[String] -> bool
sub_term arg fields = arg.constant == 0 && arg.applied.is_empty () && arg.weights.len () == 1 && arg.weights.iter ().all (\w -> *w.1 == 1 && fields.contains w.0)
```

A `Schema` is what a predicate translates to where a refined type crosses a boundary:
JSON Schema keywords with their values, and the conjuncts no keyword expresses.

```voltaic
@derive Debug Clone Default PartialEq Eq
pub data Schema
  pub keywords (Vec (String, i64))
  pub unmapped (Vec String)
```

`checked_types` reads every refined declaration in a program. `checked_type` answers
`None` for a plain `data`, takes the ranged path through `ranged_check` for a declaration
with a range, and otherwise requires both a predicate and a `@voltaic::refine check = …`
hook, a single unnamed field, a predicate inside the fragment that mentions only the field
or its length and calls no function or bit operation, and a checking constructor in the
file whose result is `Option` or `Result` of the type.

```voltaic
pub checked_types : &Program -> Vec (Result Checked Problem)
checked_types program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Data d && checked_type d program is Some one = found.push one
  found

checked_type : &DataDecl -> &Program -> Option (Result Checked Problem)
checked_type d program =
  name = &d.name.text
  | d.range.is_some () =
    return (ranged_check d).map Ok
  hook = d.leading.iter ().find (\t -> t.is_refine_hook ())
  | d.refinement.is_none () && hook.is_none () =
    return None
  Some refined = &d.refinement else return Some $ Err $ problem (format! \-> "`{name}` names a checking constructor but states no predicate: write `where` and the predicate after its field, as in `data {name} u16 where it.0 >= 1`") (hook.map_or d.span (\t -> t.span)) false
  Some hooked = hook else return Some $ Err $ problem (format! \-> "`{name}` states a refinement but names no checking constructor: write `@voltaic::refine check = {name}::parse` above it, naming the function that checks a value where it enters the program") d.name.span false
  Some check = hooked.refine_check () else return Some $ Err $ problem ("`@voltaic::refine` takes one argument, `check = Type::function`, naming the checking constructor".to_string ()) hooked.span false
  | !single_field d =
    return Some $ Err $ problem (format! \-> "only a type with one constructor and one unnamed field can be refined, because the predicate is about that field, `it.0`, and `{name}` is not one") d.name.span false
  constructor = d.constructors[0].name.text.clone ()
  | read (&refined.predicate) is Err refusal =
    return Some $ Err $ problem (format! \-> "the refinement on `{name}` is outside the decidable fragment at `{refusal.subterm}`: {refusal.rule}") refusal.span true
  predicate = ((read $ &refined.predicate).unwrap_or_else (\_ -> Predicate::always ())).trusted ()
  stray     = predicate.mentions ().into_iter ().find (\m -> m != SUBJECT && *m != (format! \-> "{LEN}{SUBJECT}"))
  | stray is Some m =
    return Some $ Err $ problem (format! \-> "the refinement on `{name}` is outside the decidable fragment at `{m}`: a type's refinement may mention only its field, `{SUBJECT}`") (refined.predicate.span ()) true

  | predicate.functions ().first () is Some called =
    return Some $ Err $ problem (format! \-> "the refinement on `{name}` is outside the decidable fragment at `{called.0}`: a type's refinement may not name a function") (refined.predicate.span ()) true

  | predicate.is_bitwise () =
    return Some $ Err $ problem (format! \-> "the refinement on `{name}` is outside the decidable fragment: a type's refinement may not use a bit operation yet") (refined.predicate.span ()) true
  Some f = checker program check else return Some $ Err $ problem (format! \-> "`{check}`, the checking constructor `{name}` names, is not a function in this file") hooked.span false
  | !returns_checked (&f.sig) name =
    return Some $ Err $ problem (format! \-> "`{check}` must return `Option {name}` or `Result {name} _`, so that a value it refuses never becomes a `{name}`") f.name.span false
  Some $ Ok (Checked {
    type_name = name.clone (),
    constructor,
    check = check.to_string (),
    predicate,
    span = d.span,
    ranged = false,
  })
```

`ranged_check` restates a ranged type's bounds as a predicate, so a ranged type is checked
like any other refined type. `single_field` tests the one-constructor, one-field shape, and
`problem` builds a refusal.

```voltaic
ranged_check : &DataDecl -> Option Checked
ranged_check d =
  one        = (crate::ranged::ranged_type d)?
  mut bounds = Vec::new ()
  bounds.extend ((i64::try_from one.low).ok ().map (\n -> Predicate::compare (Term::variable SUBJECT) Comparison::AtLeast (Term::literal n)))
  bounds.extend ((i64::try_from one.high).ok ().map (\n -> Predicate::compare (Term::variable SUBJECT) Comparison::AtMost (Term::literal n)))
  Some (Checked {
    type_name = one.name.clone (),
    constructor = one.name.clone (),
    check = format! \-> "{one.name}::new",
    predicate = Predicate::All bounds,
    span = d.span,
    ranged = true,
  })

single_field : &DataDecl -> bool
single_field d =
  | d.constructors.as_slice () is [only] && &only.fields is ConstructorFields::Tuple fields =
    return fields.len () == 1
  false

problem : String -> Span -> bool -> Problem
problem message span fragment = Problem {
  message,
  span,
  fragment,
}
```

`checker` finds the checking constructor by its qualified name, as a free function or a
method of an inherent `instance`, which `inherent` searches. `qualified` spells a
function's owner and name, and `returns_checked` reads whether a written result type is
`Option T` or `Result T _`.

```voltaic
checker : &'a Program -> &str -> Option (&'a FnDecl)
checker program check =
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && qualified f == check                                                 =
      return Some f
    | item is Item::Instance block && block.r#class.is_none () && inherent block check is Some f =
      return Some f
    | _                                                                                          = ()
  None

inherent : &'a InstanceDecl -> &str -> Option (&'a FnDecl)
inherent block check =
  halves = (check.rsplit_once "::")?
  | block.target.head.text != halves.0 =
    return None
  mut it = block.members.iter ()
  loop
    Some member = it.next () else break
    | member is ClassMember::Method f && f.name.text == halves.1 =
      return Some f
    | _                                                          = ()
  None

qualified : &FnDecl -> String
qualified f =
  | &f.owner is Some owner =
    return format! \-> "{owner.text}::{f.name.text}"
  f.name.text.clone ()

returns_checked : &Signature -> &str -> bool
returns_checked sig name =
  Some ret = &sig.ret else return false
  spaced = ((((ret.text.replace "<" " ").replace ">" " ").replace "," " ").replace "(" " ").replace ")" " "
  words  = spaced.split_whitespace ().collect () : Vec (&str)
  | words.as_slice () is ["Option", inner]     = *inner == name
  | words.as_slice () is ["Result", inner, ..] = *inner == name
  | _                                          = false
```

`renamed` substitutes a name and its length for the subject and its length. `schema_of`
maps a predicate to schema keywords: `collect_schema` splits conjunctions, `bound` reads a
comparison of the subject or its length against a constant, and `keyword_of` names the
keyword for it, turning a strict bound into an inclusive one when no exclusive keyword
exists. A conjunct it cannot map is listed as unmapped. `mirrored` flips a comparison when
the subject is on the right.

```voltaic
renamed : &Predicate -> &str -> &str -> Predicate
renamed predicate from to =
  mut map = BTreeMap::new ()
  map.insert (from.to_string ()) (Term::variable to)
  map.insert (format! \-> "{LEN}{from}") (Term::length_of to)
  predicate.substituted $ &map

pub schema_of : &Predicate -> &str -> Schema
schema_of predicate subject =
  mut out = Schema::default ()
  collect_schema predicate subject $ &mut out
  out

collect_schema : &Predicate -> &str -> &mut Schema -> ()
collect_schema predicate subject out =
  | predicate is Predicate::All every       =
    mut it = every.iter ()
    loop
      Some p = it.next () else break
      collect_schema p subject out
    return ()
  | bound predicate subject is Some keyword =
    out.keywords.push keyword
    return ()
  out.unmapped.push (predicate.to_string ())
  ()

bound : &Predicate -> &str -> Option (String, i64)
bound predicate subject =
  Predicate::Compare {
    left,
    op,
    right,
  } = predicate else return None
  difference = left.minus right
  | difference.weights.len () != 1 || !difference.applied.is_empty () =
    return None
  pair   = difference.weights.iter ().next ()?
  weight = *pair.1
  | weight != 1 && weight != -1 =
    return None
  relation =
    | weight == 1 = *op
    | _           = mirrored $ *op
  value =
    | weight == 1 = -difference.constant
    | _           = difference.constant
  length = format! \-> "{LEN}{subject}"
  | pair.0.as_str () == subject =
    return keyword_of relation value "minimum" "exclusiveMinimum" "maximum" "exclusiveMaximum"
  | *pair.0 == length           =
    return keyword_of relation value "minLength" "" "maxLength" ""
  None

keyword_of : Comparison -> i64 -> &str -> &str -> &str -> &str -> Option (String, i64)
keyword_of relation value least above most below =
  | relation is Comparison::AtLeast                     = Some (least.to_string (), value)
  | relation is Comparison::AtMost                      = Some (most.to_string (), value)
  | relation is Comparison::Above && !above.is_empty () = Some (above.to_string (), value)
  | relation is Comparison::Above                       = Some (least.to_string (), value + 1)
  | relation is Comparison::Below && !below.is_empty () = Some (below.to_string (), value)
  | relation is Comparison::Below                       = Some (most.to_string (), value - 1)
  | relation is Comparison::Same && !above.is_empty ()  = Some ("const".to_string (), value)
  | _                                                   = None

mirrored : Comparison -> Comparison
mirrored (Comparison::Below) = Comparison::Above
mirrored (Comparison::AtMost) = Comparison::AtLeast
mirrored (Comparison::AtLeast) = Comparison::AtMost
mirrored (Comparison::Above) = Comparison::Below
mirrored other = other
```
