# Path hypotheses

A refinement obligation at some point in a function is proved from what is known there:
the parameters' refinements and ranges, the conditions of every `if`, guard and `case`
arm taken to reach the point, the conditions of the branches that exited before it, and
the facts that bindings and calls establish. This module walks a function body down to
an offset and collects those facts as hypotheses for the solver. Path constraints are
[doc 95 leaf 4](<../../../docs/95 - 97 - Refinements.md#leaf-4--path-constraints>).
A fact about a name that may change on the way is dropped, which can only lose a proof,
never make a false one
([§10.4](<../../../docs/95 - 97 - Refinements.md#104-leaf-4-path-constraints-and-why-a-missing-hypothesis-is-the-safe-error>)).

```voltaic
@!voltaic::propagate

import voltaic_ast::Span

import crate::contract::Checked
import crate::fragment::{no_arguments, read, term_of}
import crate::predicate::{LEN, integer_kind}
import crate::promise::{Ensured, is_checked}
import crate::solver::{highest, lowest}
```

`hypotheses_known` finds the clause holding the offset and starts from its parameters:
the range a ranged type grants, and each refinement, held to the parameters' integer
kinds under `@checked` and trusted otherwise. It then walks the clause body to the
offset. The hypotheses come back typed by the kinds of the parameters that stay
unchanged. `hypotheses` and `hypotheses_checked` are the same with no refinement types
or postconditions in view.

```voltaic
pub hypotheses : &FnDecl -> usize -> Vec Predicate
hypotheses declaration at = hypotheses_checked declaration at $ &[]

pub hypotheses_checked : &FnDecl -> usize -> &[Checked] -> Vec Predicate
hypotheses_checked declaration at checks = hypotheses_known declaration at checks $ &[]

pub hypotheses_known : &FnDecl -> usize -> &[Checked] -> &[Ensured] -> Vec Predicate
hypotheses_known declaration at checks ensured =
  mut it = declaration.clauses.iter ()
  loop
    Some clause = it.next () else break
    steady   = steady_in declaration clause checks
    written  = kinds declaration clause
    typing   = (written.iter ().filter (\k -> steady.contains (&k.0))).cloned ().collect () : Vec (String, String)
    weak     = is_checked declaration
    mut held = Vec::new ()
    mut it1 = declaration.sig.params.iter ().zip (clause.patterns.iter ())
    loop
      Some pair = it1.next () else break
      | &pair.0.ty is Some written && pair.1 is Pattern::Binding name && ranged_of checks (&written.text) is Some one = spread (one.granted $ &name.text) $ &mut held
    mut it1 = clause.refinements.iter ()
    loop
      Some refined = it1.next () else break
      | weak && admitted (&refined.predicate) is Some p = spread (p.typed $ written.as_slice ()) $ &mut held
      | admitted (&refined.predicate) is Some p         = spread (p.trusted ()) $ &mut held
    found =
      | &clause.body is ClauseBody::Plain block  = in_block block at (&mut held) (&steady) checks ensured
      | &clause.body is ClauseBody::Guarded rows = in_rows rows at (&mut held) (&steady) checks ensured
    | found =
      return (held.iter ().map (\p -> p.typed $ typing.as_slice ())).collect ()
  Vec::new ()
```

`kinds` lists a clause's parameters whose written type is an integer kind, and
`kinds_at` those of them that stay unchanged at an offset. `ranges_at` gives each such
parameter its kind's bounds, and a collection parameter a length of at least zero,
bounded by `isize::MAX` when it is a sequence; `collection` and `sequence` read the
written type.

```voltaic
pub kinds : &FnDecl -> &Clause -> Vec (String, String)
kinds declaration clause =
  mut found = Vec::new ()
  mut it = declaration.sig.params.iter ().zip (clause.patterns.iter ())
  loop
    Some pair = it.next () else break
    | &pair.0.ty is Some written && integer_kind (&written.text) && pair.1 is Pattern::Binding name = found.push (name.text.clone (), written.text.trim ().to_string ())
  found

clause_at : &FnDecl -> usize -> Option (&Clause)
clause_at declaration at = declaration.clauses.iter ().find (\c -> contains c.span at)

pub kinds_at : &FnDecl -> usize -> &[Checked] -> Vec (String, String)
kinds_at declaration at checks =
  Some clause = clause_at declaration at else return Vec::new ()
  steady = steady_in declaration clause checks
  ((kinds declaration clause).into_iter ().filter (\k -> steady.contains (&k.0))).collect ()

pub ranges_at : &FnDecl -> usize -> &[Checked] -> Vec Predicate
ranges_at declaration at checks =
  Some clause = clause_at declaration at else return Vec::new ()
  steady    = steady_in declaration clause checks
  mut found = Vec::new ()
  mut it = declaration.sig.params.iter ().zip (clause.patterns.iter ())
  loop
    Some pair = it.next () else break
    Some written = &pair.0.ty else continue
    Pattern::Binding name = pair.1 else continue
    | !steady.contains (&name.text) =
      continue

    | integer_kind $ &written.text =
      kind = written.text.trim ()
      found.push (Predicate::compare (Term::variable $ &name.text) Comparison::AtLeast (lowest kind))
      found.push (Predicate::compare (Term::variable $ &name.text) Comparison::AtMost (highest kind))

    | collection $ &written.text =
      found.push (Predicate::compare (Term::length_of $ &name.text) Comparison::AtLeast (Term::literal 0))
      | sequence $ &written.text = found.push (Predicate::compare (Term::length_of $ &name.text) Comparison::AtMost (highest "isize"))
  found

collection : &str -> bool
collection text =
  bare = (text.trim ().trim_start_matches '&').trim_start ()
  bare == "str" || bare == "String" || bare.starts_with '[' || bare.starts_with "Vec " || bare.starts_with "Vec<"

sequence : &str -> bool
sequence text =
  bare = (text.trim ().trim_start_matches '&').trim_start ()
  | bare == "str" || bare == "String" =
    return true
  listed  = (bare.strip_prefix '[').map (\rest -> (rest.split ([';', ']'])).next ().unwrap_or "")
  vector  = (bare.strip_prefix "Vec ").or_else (\-> (bare.strip_prefix "Vec<").map (\rest -> rest.trim_end_matches '>'))
  element = (listed.or vector).unwrap_or ""
  integer_kind element || ["bool", "char", "f32", "f64"].contains (&element.trim ())
```

A steady name is a parameter whose value does not change in the clause: its written
type is a plain integer, `bool`, `char`, a shared reference or a ranged type, and the
body never writes it. `steady_in` computes them and answers none when the body holds an
expression it cannot account for
([doc 95 §10.11](<../../../docs/95 - 97 - Refinements.md#1011-a-name-a-call-cannot-change-is-not-forgotten-248>)).
`kept` says whether an expression is a steady name, and `admitted` reads a condition as
a predicate when it lies in the fragment, through `!`, `&&` and `||`.

```voltaic
pub steady_names : &FnDecl -> &Clause -> &[Checked] -> Vec String
steady_names declaration clause checks = steady_in declaration clause checks

ranged_of : &'a [Checked] -> &str -> Option (&'a Checked)
ranged_of checks written = checks.iter ().find (\c -> c.ranged && c.type_name == written.trim ())

steady_in : &FnDecl -> &Clause -> &[Checked] -> Vec String
steady_in declaration clause checks =
  mut found = Vec::new ()
  mut it = declaration.sig.params.iter ().zip (clause.patterns.iter ())
  loop
    Some pair = it.next () else break
    | &pair.0.ty is Some written && (unchanging (&written.text) || (ranged_of checks $ &written.text).is_some ()) && pair.1 is Pattern::Binding name = found.push (name.text.clone ())
  mut names      = Vec::new ()
  mut understood = clause.wheres.iter ().all (\s -> touch (&s.expr) (&mut names) $ &found)
  | &clause.body is ClauseBody::Plain block  =
    understood := understood && touch_block block (&mut names) (&found)
  | &clause.body is ClauseBody::Guarded rows =
    understood := understood && touch_rows rows (&mut names) (&found)

  | !understood =
    return Vec::new ()
  found.retain (\n -> !names.contains n)
  found

unchanging : &str -> bool
unchanging text =
  trimmed = text.trim ()
  | ["i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize", "bool", "char"].contains (&trimmed) =
    return true
  Some rest = trimmed.strip_prefix '&' else return false
  mut body = rest.trim_start ()
  | body.starts_with "'" =
    Some pair = body.split_once ' ' else return false
    body := pair.1.trim_start ()

  | body.strip_prefix "mut" is Some after && !after.chars ().next ().is_some_and (\c -> c.is_alphanumeric () || c == '_') =
    return false
  !body.is_empty ()

kept : &Expr -> &[String] -> bool
kept e steady =
  | e is Expr::Ident name =
    return steady.contains (&name.text)

  | e is Expr::Paren { inner, .. } =
    return kept inner steady
  false

pub admitted : &Expr -> Option Predicate
admitted e =
  | e is Expr::Paren { inner, .. }                                                          = ~admitted inner
  | e is Expr::Unary { op, operand, .. } && *op == UnaryOp::Not                             = Some $ (admitted operand).negated ()
  | e is Expr::Binary { op, lhs, rhs, .. } && (*op == BinaryOp::And || *op == BinaryOp::Or) =
    pair = vec! \-> admitted lhs \-> admitted rhs
    | *op == BinaryOp::And =
      return Some $ Predicate::All pair
    Some $ Predicate::Any pair
  | _                                                                                       = ~(read e).ok ()
```

The walk works on spans. `in_block` passes each statement before the offset, forgetting
what it may change and adding what it establishes, and descends into the one that holds
the offset. The facts a statement establishes:

- `after_check`: a `let … else` whose pattern is a constructor of its subject, or
  `Some x` or `Ok x` from a refinement type's check function, vouches for its binder;
- `after_binding`: a binding of a list literal has its length, a binding of a
  constructed value equals it, a binding of a call to a function with a postcondition
  takes the postcondition, and a binding with a collection type has a length of at least
  zero;
- `after_exit`: an `if` with no `else` whose body exits leaves its condition refuted.

```voltaic
contains : Span -> usize -> bool
contains span at = span.0 <= at && at < span.1

holds : &Block -> usize -> bool
holds block at = block.stmts.iter ().any (\s -> contains (s.expr.span ()) at)

source_of : &ConditionOperand -> &Expr
source_of operand =
  | operand is ConditionOperand::Expr held              = held
  | operand is ConditionOperand::Pattern { source, .. } = source

within : &Condition -> usize -> bool
within condition at = condition.operands.iter ().any (\o -> contains ((source_of o).span ()) at)

in_block : &Block -> usize -> &mut Vec Predicate -> &[String] -> &[Checked] -> &[Ensured] -> bool
in_block block at held steady checks ensured =
  mut it = block.stmts.iter ()
  loop
    Some stmt = it.next () else break
    | contains (stmt.expr.span ()) at =
      return in_expr (&stmt.expr) at held steady checks ensured
    forget held (&stmt.expr) steady
    after_exit (&stmt.expr) held steady
    after_binding (&stmt.expr) held ensured
    after_check (&stmt.expr) held checks
  false

after_check : &Expr -> &mut Vec Predicate -> &[Checked] -> ()
after_check e held checks =
  | e is Expr::Binding b && b.r#otherwise.is_some () && vouched (&b.pattern) (&b.value) checks is Some p = spread p held
  ()

vouched : &Pattern -> &Expr -> &[Checked] -> Option Predicate
vouched pattern source checks =
  | constructed pattern source is Some p =
    return Some p

  | pattern is Pattern::Apply { path, args, .. } && (path == "Some" || path == "Ok") && args.as_slice () is [Pattern::Binding name] =
    callee = called source
    found  = checks.iter ().find (\c -> c.check == callee)
    return Some $ found.granted $ &name.text
  None

constructed : &Pattern -> &Expr -> Option Predicate
constructed pattern source =
  | term_of source is Ok subject && sole_name (&subject) is Some root =
    | pattern is Pattern::Binding name && is_constructor (&name.text) =
      return Some $ Predicate::compare subject Comparison::Same (Term::variable $ &name.text)

    | pattern is Pattern::Apply { path, args, .. } && is_constructor path =
      mut terms = Vec::new ()
      mut it = args.iter ().enumerate ()
      loop
        Some pair = it.next () else break
        terms.push (field_term pair.1 (&root) pair.0)
      return Some $ Predicate::compare subject Comparison::Same (Term::application path terms)
  None

field_term : &Pattern -> &str -> usize -> Term
field_term pattern root index =
  | pattern is Pattern::Binding name                                      = Term::variable $ &name.text
  | pattern is Pattern::Literal { text, .. } && number text is Some value = Term::literal value
  | _                                                                     = Term::variable $ &format! \-> "{root}.{index}"

sole_name : &Term -> Option String
sole_name term =
  | term.constant != 0 || !term.applied.is_empty () || term.weights.len () != 1 =
    return None
  pair = term.weights.iter ().next ()?
  | *pair.1 != 1 =
    return None
  Some $ pair.0.clone ()

pub is_constructor : &str -> bool
is_constructor name = name.chars ().next ().is_some_and (\c -> c.is_uppercase ()) && !name.contains ':' && !["Some", "None", "Ok", "Err"].contains (&name)

called : &Expr -> Option String
called e =
  | e is Expr::Paren { inner, .. }                                                = ~called inner
  | e is Expr::Call { callee, .. } && callee.as_ref () is Expr::Ident name        = Some $ name.text.clone ()
  | e is Expr::Call { callee, .. } && callee.as_ref () is Expr::Path { text, .. } = Some $ text.clone ()
  | _                                                                             = None

after_binding : &Expr -> &mut Vec Predicate -> &[Ensured] -> ()
after_binding e held ensured =
  | e is Expr::Binding b && b.r#otherwise.is_none () && &b.pattern is Pattern::Binding name && listed (&b.value) is Some n                         = held.push (Predicate::compare (Term::length_of $ &name.text) Comparison::Same (Term::literal n))
  | e is Expr::Binding b && b.r#otherwise.is_none () && &b.pattern is Pattern::Binding name && built (&b.value) is Some value                      = held.push (Predicate::compare (Term::variable $ &name.text) Comparison::Same value)
  | e is Expr::Binding b && b.r#otherwise.is_none () && &b.pattern is Pattern::Binding name && promised (&b.value) (&name.text) ensured is Some p  = spread p held
  | e is Expr::Binding b && b.r#otherwise.is_none () && &b.pattern is Pattern::Binding name && &b.ty is Some written && collection (&written.text) = held.push (Predicate::compare (Term::length_of $ &name.text) Comparison::AtLeast (Term::literal 0))
  | _                                                                                                                                              = ()
  ()

promised : &Expr -> &str -> &[Ensured] -> Option Predicate
promised value binder ensured =
  Expr::Call {
    callee,
    args,
    ..
  } = value else return None
  Expr::Ident name = callee.as_ref () else return None
  found = (ensured.iter ().find (\e -> e.function == name.text))?
  ~found.at_call binder args

built : &Expr -> Option Term
built value =
  Ok term = term_of value else return None
  | term.applied.keys ().any (\call -> is_constructor $ &call.function) || (sole_name $ &term).is_some_and (\name -> is_constructor $ &name) =
    return Some term
  None

listed : &Expr -> Option i64
listed (Expr::List { items, .. }) = ~(i64::try_from $ items.len ()).ok ()
listed (Expr::Paren { inner, .. } or Expr::Ascribe { inner, .. }) = ~listed inner
listed _ = None

after_exit : &Expr -> &mut Vec Predicate -> &[String] -> ()
after_exit e held steady =
  | e is Expr::If { condition, then_block, r#otherwise, .. } && r#otherwise.is_none () && leaves then_block = refute condition held steady
  | _                                                                                                       = ()
  ()

leaves : &Block -> bool
leaves block =
  | block.stmts.last () is Some stmt =
    return exits $ &stmt.expr
  false

exits : &Expr -> bool
exits (Expr::Return { .. } or Expr::Break { .. } or Expr::Continue { .. }) = true
exits _ = false

number : &str -> Option i64
number text =
  parsed = (text.replace "_" "").parse () : Result i64 std::num::ParseIntError
  ~parsed.ok ()
```

`matched` reads a literal or range pattern as a predicate on the scrutinee, and
`skip_arm` refutes an arm passed over on the way to a later one. `range_of` reads a
`for` loop's range as bounds on its binder, `counted` makes the binder steady when the
body does not write it, and `bounds_of` adds the bounds when nothing they mention
changes.

```voltaic
matched : &Pattern -> &Term -> Option Predicate
matched pattern subject =
  | pattern is Pattern::Literal { text, .. }            =
    value = number text
    Some $ Predicate::compare (subject.clone ()) Comparison::Same (Term::literal value)
  | pattern is Pattern::Range { lo, hi, inclusive, .. } =
    low     = number lo
    high    = number hi
    mut top = Comparison::Below
    | *inclusive =
      top := Comparison::AtMost
    Some $ Predicate::All $ vec! \-> Predicate::compare (subject.clone ()) Comparison::AtLeast (Term::literal low) \-> Predicate::compare (subject.clone ()) top (Term::literal high)
  | _                                                   = None

skip_arm : &CaseArm -> Option (&Term) -> &mut Vec Predicate -> &[String] -> ()
skip_arm arm subject held steady =
  | &arm.r#guard is Some condition =
    | arm.pattern is Pattern::Wildcard _ = refute condition held steady
    | _                                  = forget_condition held condition steady
    return ()

  | subject is Some t && matched (&arm.pattern) t is Some p = spread (p.negated ()) held
  | subject is Some t && nullary (&arm.pattern) t is Some p = spread (p.negated ()) held
  | _                                                       = ()
  ()

nullary : &Pattern -> &Term -> Option Predicate
nullary pattern subject =
  | pattern is Pattern::Binding name && is_constructor (&name.text) && (sole_name subject).is_some () =
    return Some $ Predicate::compare (subject.clone ()) Comparison::Same (Term::variable $ &name.text)
  None

range_of : &str -> &Expr -> Option Predicate
range_of binder source =
  | source is Expr::Paren { inner, .. }                                                                        = ~range_of binder inner
  | source is Expr::Binary { op, lhs, rhs, .. } && (*op == BinaryOp::Range || *op == BinaryOp::RangeInclusive) =
    low    = (term_of lhs).ok ()
    high   = (term_of rhs).ok ()
    shared = (Predicate::compare (low.clone ()) Comparison::Same (high.clone ())).mentions ()
    | shared.iter ().any (\m -> root_of m == binder) =
      return None
    mut top = Comparison::Below
    | *op == BinaryOp::RangeInclusive =
      top := Comparison::AtMost
    item = Term::variable binder
    Some $ Predicate::All $ vec! \-> Predicate::compare low Comparison::AtMost (item.clone ()) \-> Predicate::compare item top high
  | _                                                                                                          = None

counted : &str -> &Expr -> &Block -> &[String] -> Vec String
counted binder source body steady =
  mut inner = steady.to_vec ()
  | (range_of binder source).is_none () =
    return inner
  inner.push (binder.to_string ())
  mut names = Vec::new ()
  | touch_block body (&mut names) (&inner) && !names.iter ().any (\n -> n == binder) =
    return inner
  steady.to_vec ()

bounds_of binder source body held steady =
  | range_of binder source is Some bounds =
    mut names = Vec::new ()
    | touch_block body (&mut names) steady && !bounds.mentions ().iter ().any (\m -> root_of m != binder && names.contains (&root_of m)) = spread bounds held
  ()
```

`in_rows`, `in_condition` and `in_arm` descend into guards, conditions and arms,
assuming the conditions taken and refuting the ones passed. `in_expr` descends into the
expression that holds the offset: the branch of an `if`, the arm of a `case`, a loop
body after forgetting what the loop changes, a lambda's body, or the operand of a plain
expression. An expression it has no rule for clears every hypothesis.

```voltaic
in_rows : &[Guard] -> usize -> &mut Vec Predicate -> &[String] -> &[Checked] -> &[Ensured] -> bool
in_rows rows at held steady checks ensured =
  mut it = rows.iter ()
  loop
    Some row = it.next () else break
    inside = holds (&row.body) at
    | &row.condition is Some condition =
      | within condition at =
        return in_condition condition at held steady checks ensured

      | inside =
        assume condition held steady checks
        return in_block (&row.body) at held steady checks ensured
      refute condition held steady

    | inside =
      return in_block (&row.body) at held steady checks ensured
  false

in_condition : &Condition -> usize -> &mut Vec Predicate -> &[String] -> &[Checked] -> &[Ensured] -> bool
in_condition condition at held steady checks ensured =
  mut it = condition.operands.iter ()
  loop
    Some operand = it.next () else break
    source = source_of operand
    | contains (source.span ()) at =
      return in_expr source at held steady checks ensured
    assume_operand operand held steady checks
  true

in_arm : &CaseArm -> usize -> &mut Vec Predicate -> &[String] -> &[Checked] -> &[Ensured] -> Option Predicate -> bool
in_arm arm at held steady checks ensured granted =
  drop_names held $ &arm.pattern.binders ()
  | granted is Some p              = spread p held
  | &arm.r#guard is Some condition =
    | within condition at =
      return in_condition condition at held steady checks ensured
    assume condition held steady checks
  in_expr (&arm.body) at held steady checks ensured

in_expr e at held steady checks ensured =
  | !contains (e.span ()) at =
    return false

  | e is Expr::If { condition, then_block, r#otherwise, .. }        =
    | within condition at =
      return in_condition condition at held steady checks ensured

    | holds then_block at =
      assume condition held steady checks
      return in_block then_block at held steady checks ensured

    | r#otherwise is Some other && holds other at =
      refute condition held steady
      return in_block other at held steady checks ensured
    true
  | e is Expr::Case { scrutinee, arms, .. }                         =
    | contains (scrutinee.span ()) at =
      return in_expr scrutinee at held steady checks ensured
    forget held scrutinee steady
    subject = (term_of scrutinee).ok ()
    mut it = arms.iter ()
    loop
      Some arm = it.next () else break
      | contains arm.span at =
        | &subject is Some t && matched (&arm.pattern) t is Some p = spread p held
        granted = ~vouched (&arm.pattern) scrutinee checks
        return in_arm arm at held steady checks ensured granted
      skip_arm arm (subject.as_ref ()) held steady
    true
  | e is Expr::Ladder { rows, .. }                                  =
    in_rows rows at held steady checks ensured
    true
  | e is Expr::Block { body, .. } or Expr::UnsafeBlock { body, .. } =
    in_block body at held steady checks ensured
    true
  | e is Expr::For { binder, source, body, .. }                     =
    | contains (source.span ()) at =
      return in_expr source at held steady checks ensured
    forget held source steady
    inner = counted (&binder.text) source body steady
    forget_block held body $ &inner
    drop_names held $ std::slice::from_ref $ &binder.text
    bounds_of (&binder.text) source body held $ &inner
    in_block body at held (&inner) checks ensured
    true
  | e is Expr::Loop { body, .. }                                    =
    forget_block held body steady
    in_block body at held steady checks ensured
    true
  | e is Expr::Lambda { params, body, .. }                          =
    forget held body steady
    names = (params.iter ().map (\p -> p.name.text.clone ())).collect () : Vec String
    drop_names held $ &names
    in_expr body at held steady checks ensured
    true
  | e is Expr::Binding b                                            =
    | contains (b.value.span ()) at =
      return in_expr (&b.value) at held steady checks ensured
    forget held (&b.value) steady
    | &b.r#otherwise is Some other = in_block other at held steady checks ensured
    true
  | _                                                               =
    | e is Expr::Assign { .. } && operands e is Some list =
      mut it = list.iter ()
      loop
        Some child = it.next () else break
        | contains (child.span ()) at =
          mut it1 = list.iter ()
          loop
            Some other = it1.next () else break
            | other.span () != child.span () = forget held other steady
          return in_expr child at held steady checks ensured
      return true

    | operands e is Some list =
      mut it = list.iter ()
      loop
        Some child = it.next () else break
        | contains (child.span ()) at =
          return in_expr child at held steady checks ensured
        forget held child steady
      return true
    held.clear ()
    true
```

`assume` adds a condition's conjuncts and a pattern's vouched fact. `refute` adds the
negation of a condition when all of it is in the fragment. `spread` flattens
conjunctions into separate hypotheses.

```voltaic
assume : &Condition -> &mut Vec Predicate -> &[String] -> &[Checked] -> ()
assume condition held steady checks =
  mut it = condition.operands.iter ()
  loop
    Some operand = it.next () else break
    assume_operand operand held steady checks
  ()

assume_operand : &ConditionOperand -> &mut Vec Predicate -> &[String] -> &[Checked] -> ()
assume_operand operand held steady checks =
  | operand is ConditionOperand::Expr source                 =
    conjuncts source held
    forget held source steady
  | operand is ConditionOperand::Pattern { pattern, source } =
    forget held source steady
    drop_names held $ &pattern.binders ()
    | vouched pattern source checks is Some p = spread p held
  ()

refute condition held steady =
  mut parts = Vec::new ()
  mut whole = true
  mut it = condition.operands.iter ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Expr source    =
      | admitted source is Some p = parts.push p
      | _                         =
        whole := false
    | operand is ConditionOperand::Pattern { .. } =
      whole := false
  | whole = spread ((Predicate::All parts).negated ()) held
  forget_condition held condition steady
  ()

conjuncts e held =
  | e is Expr::Paren { inner, .. }                                 = conjuncts inner held
  | e is Expr::Binary { op, lhs, rhs, .. } && *op == BinaryOp::And =
    conjuncts lhs held
    conjuncts rhs held
  | _                                                              =
    | admitted e is Some p = spread p held
  ()

spread : Predicate -> &mut Vec Predicate -> ()
spread p held =
  | p is Predicate::All parts                      =
    mut it = parts.into_iter ()
    loop
      Some part = it.next () else break
      spread part held
  | p is Predicate::Any parts && parts.len () == 1 =
    mut it = parts.into_iter ()
    loop
      Some part = it.next () else break
      spread part held
  | p is other                                     = held.push other
  ()
```

`forget`, `forget_block` and `forget_condition` drop every hypothesis that mentions a
name an expression may change, or all of them when the expression is not understood.
`operands` lists the subexpressions of a plain expression.

```voltaic
root_of : &str -> String
root_of mention =
  bare = (mention.strip_prefix LEN).unwrap_or mention
  head = (bare.split '.').next ()
  (head.unwrap_or bare).to_string ()

drop_names : &mut Vec Predicate -> &[String] -> ()
drop_names held names =
  held.retain (\p -> !p.mentions ().iter ().any (\m -> names.contains (&root_of m)))
  ()

settle : &mut Vec Predicate -> bool -> &[String] -> ()
settle held understood names =
  | understood = drop_names held names
  | _          = held.clear ()
  ()

forget held e steady =
  mut names  = Vec::new ()
  understood = touch e (&mut names) steady
  settle held understood $ &names
  ()

forget_block held block steady =
  mut names  = Vec::new ()
  understood = touch_block block (&mut names) steady
  settle held understood $ &names
  ()

forget_condition held condition steady =
  mut names  = Vec::new ()
  understood = touch_condition condition (&mut names) steady
  settle held understood $ &names
  ()

operands : &Expr -> Option (Vec (&Expr))
operands e =
  | e is Expr::Ident _ or Expr::Num { .. } or Expr::Bool { .. } or Expr::Char { .. } or Expr::StrLit { .. } or Expr::RawLit { .. } or Expr::Unit { .. } or Expr::Path { .. } or Expr::MethodRef { .. } or Expr::Continue { .. } = Some $ Vec::new ()
  | e is Expr::Paren { inner, .. } or Expr::Is { inner, .. } or Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. } or Expr::ModeAscribe { inner, .. } or Expr::Try { inner, .. }                                           = Some ([inner.as_ref ()] : Vec (&Expr))
  | e is Expr::Field { recv, .. }                                                                                                                                                                                               = Some ([recv.as_ref ()] : Vec (&Expr))
  | e is Expr::Unary { operand, .. }                                                                                                                                                                                            = Some ([operand.as_ref ()] : Vec (&Expr))
  | e is Expr::Binary { lhs, rhs, .. }                                                                                                                                                                                          = Some ([lhs.as_ref (), rhs.as_ref ()] : Vec (&Expr))
  | e is Expr::Index { recv, index, .. }                                                                                                                                                                                        = Some ([recv.as_ref (), index.as_ref ()] : Vec (&Expr))
  | e is Expr::Assign { target, value, .. }                                                                                                                                                                                     = Some ([target.as_ref (), value.as_ref ()] : Vec (&Expr))
  | e is Expr::Call { callee, args, .. }                                                                                                                                                                                        =
    mut out = [callee.as_ref ()] : Vec (&Expr)
    out.extend (args.iter ())
    Some out
  | e is Expr::Dot { recv, args, .. }                                                                                                                                                                                           =
    mut out = [recv.as_ref ()] : Vec (&Expr)
    out.extend (args.iter ())
    Some out
  | e is Expr::Tuple { items, .. } or Expr::List { items, .. }                                                                                                                                                                  = Some $ items.iter ().collect ()
  | e is Expr::MacroCall { args, .. }                                                                                                                                                                                           = Some $ args.iter ().collect ()
  | e is Expr::StrInterp { parts, .. }                                                                                                                                                                                          = Some $ interpolated parts
  | e is Expr::Return { value, .. } or Expr::Break { value, .. }                                                                                                                                                                = Some $ (value.iter ().map (\v -> v.as_ref ())).collect ()
  | _                                                                                                                                                                                                                           = None

interpolated : &[StrInterpPart] -> Vec (&Expr)
interpolated parts =
  mut out = Vec::new ()
  mut it = parts.iter ()
  loop
    Some part = it.next () else break
    | part is StrInterpPart::Interp { expr, .. } = out.push expr
  out
```

`touch` and its siblings collect the names an expression may change: assignment
targets, the roots of `&mut` borrows, the receivers of method calls on names that are
not steady, the callees of calls and the arguments passed by mutable reference, and
every name a pattern, loop or lambda binds. They answer false for an expression whose
effect on names they cannot account for.

```voltaic
name_root : &Expr -> &mut Vec String -> ()
name_root e out =
  | e is Expr::Ident name                                         = out.push (name.text.clone ())
  | e is Expr::Field { recv, .. } or Expr::Index { recv, .. }     = name_root recv out
  | e is Expr::Paren { inner, .. } or Expr::Ascribe { inner, .. } = name_root inner out
  | e is Expr::Unary { op, operand, .. } && *op != UnaryOp::Ref   = name_root operand out
  | _                                                             = ()
  ()

passed : &[Expr] -> &mut Vec String -> &[String] -> bool
passed args out steady =
  mut it = args.iter ()
  loop
    Some arg = it.next () else break
    | !kept arg steady = name_root arg out

    | !touch arg out steady =
      return false
  true

touch_block : &Block -> &mut Vec String -> &[String] -> bool
touch_block block out steady =
  mut it = block.stmts.iter ()
  loop
    Some stmt = it.next () else break
    | !touch (&stmt.expr) out steady =
      return false
  true

touch_condition : &Condition -> &mut Vec String -> &[String] -> bool
touch_condition condition out steady =
  mut it = condition.operands.iter ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Pattern { pattern, .. } = out.extend (pattern.binders ())

    | !touch (source_of operand) out steady =
      return false
  true

touch_rows : &[Guard] -> &mut Vec String -> &[String] -> bool
touch_rows rows out steady =
  mut it = rows.iter ()
  loop
    Some row = it.next () else break
    | &row.condition is Some condition && !touch_condition condition out steady =
      return false

    | !touch_block (&row.body) out steady =
      return false
  true

touch : &Expr -> &mut Vec String -> &[String] -> bool
touch e out steady =
  | e is Expr::Ident _ or Expr::Num { .. } or Expr::Bool { .. } or Expr::Char { .. } or Expr::StrLit { .. } or Expr::RawLit { .. } or Expr::Unit { .. } or Expr::Path { .. } or Expr::MethodRef { .. } or Expr::Continue { .. } = true
  | e is Expr::Paren { inner, .. } or Expr::Is { inner, .. } or Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. } or Expr::ModeAscribe { inner, .. } or Expr::Try { inner, .. }                                           = touch inner out steady
  | e is Expr::Field { recv, .. }                                                                                                                                                                                               = touch recv out steady
  | e is Expr::Unary { op, operand, .. }                                                                                                                                                                                        =
    | *op == UnaryOp::RefMut || *op == UnaryOp::RawMut = name_root operand out
    touch operand out steady
  | e is Expr::Binary { lhs, rhs, .. }                                                                                                                                                                                          = touch lhs out steady && touch rhs out steady
  | e is Expr::Index { recv, index, .. }                                                                                                                                                                                        = touch recv out steady && touch index out steady
  | e is Expr::Call { callee, args, .. }                                                                                                                                                                                        =
    name_root callee out
    touch callee out steady && passed args out steady
  | e is Expr::Dot { recv, name, args, .. } && name.text == "len" && no_arguments args                                                                                                                                          = touch recv out steady
  | e is Expr::Dot { recv, args, .. }                                                                                                                                                                                           =
    | !kept recv steady = name_root recv out
    touch recv out steady && passed args out steady
  | e is Expr::MacroCall { args, .. }                                                                                                                                                                                           = passed args out steady
  | e is Expr::StrInterp { parts, .. }                                                                                                                                                                                          =
    mut it = (interpolated parts).into_iter ()
    loop
      Some inner = it.next () else break
      | !touch inner out steady =
        return false
    true
  | e is Expr::Assign { target, value, .. }                                                                                                                                                                                     =
    name_root target out
    touch target out steady && touch value out steady
  | e is Expr::Tuple { items, .. } or Expr::List { items, .. }                                                                                                                                                                  = passed items out steady
  | e is Expr::Return { value, .. } or Expr::Break { value, .. }                                                                                                                                                                =
    | value is Some inner =
      return touch inner out steady
    true
  | e is Expr::Binding b                                                                                                                                                                                                        =
    out.extend (b.pattern.binders ())
    | &b.r#otherwise is Some other && !touch_block other out steady =
      return false
    touch (&b.value) out steady
  | e is Expr::If { condition, then_block, r#otherwise, .. }                                                                                                                                                                    =
    | !(touch_condition condition out steady && touch_block then_block out steady) =
      return false

    | r#otherwise is Some other =
      return touch_block other out steady
    true
  | e is Expr::Case { scrutinee, arms, .. }                                                                                                                                                                                     =
    | !touch scrutinee out steady =
      return false
    mut it = arms.iter ()
    loop
      Some arm = it.next () else break
      out.extend (arm.pattern.binders ())
      | &arm.r#guard is Some condition && !touch_condition condition out steady =
        return false

      | !touch (&arm.body) out steady =
        return false
    true
  | e is Expr::Ladder { rows, .. }                                                                                                                                                                                              = touch_rows rows out steady
  | e is Expr::Block { body, .. } or Expr::UnsafeBlock { body, .. } or Expr::Loop { body, .. }                                                                                                                                  = touch_block body out steady
  | e is Expr::For { binder, source, body, .. }                                                                                                                                                                                 =
    out.push (binder.text.clone ())
    touch source out steady && touch_block body out steady
  | e is Expr::Lambda { params, body, .. }                                                                                                                                                                                      =
    mut it = params.iter ()
    loop
      Some p = it.next () else break
      out.push (p.name.text.clone ())
    touch body out steady
  | _                                                                                                                                                                                                                           = false
```
