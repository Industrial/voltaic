# Contracts as runtime assertions

A function marked as checked states refinements on its parameters and may state what it
`ensures` of its result. What the solver proves needs no code. What it does not prove is
asserted when the program runs: on entry for the parameters, and around each exit for the
result. This module finds the exits, builds the assertions and asks the solver about each
exit. [doc 95, Refinements](<../../../docs/95 - 97 - Refinements.md>) is the design of refinements and [doc 123, Verifier Export](<../../../docs/123 - 125 - Verifier Export.md>) of what is exported to a
verifier.

`Assertions` is the plan: the names of the functions whose entry is asserted, and the
exits to wrap, each a function name and the span of the exit expression.

```voltaic
import std::cell::RefCell
import std::collections::BTreeMap
import std::path::Path

import voltaic_ast::{Binding, Block, Clause, ClauseBody, Expr, FnDecl, Ident, Item, Pattern, Program, Span, Stmt}
import voltaic_diag::Code
import voltaic_lattice::{Checked, Comparison, Ensured, Predicate, RESULT, Session, Term, Verdict, hypotheses_known, is_checked, kinds_at, mention_root, parameter_at, promise_of, query, ranges_at, steady_names}

import crate::annotate::Unresolved
import crate::refine::{Queries, admits, argument, placeholder, refuted_why, remembered_verdict, reroot, substituted, unnamed}
import crate::visit::{Pass, rewrite_block, rewrite_guard}

pub const RESULT_BINDER : &str = "__vlt_result"
pub const DIVERGING : &[&str] = &["panic", "unreachable", "todo", "unimplemented"]

@derive Debug Clone Default PartialEq Eq
pub data Assertions
  pub entries (Vec String)
  pub exits   (Vec (String, Span))

  pub is_empty : bool
  is_empty = entries.is_empty () && exits.is_empty ()
```

`Exits` is the state of one walk over a clause. It either collects the `return`
expressions it meets into `found`, or wraps the ones whose spans are in `wrap` with
`check`.

```voltaic
@derive Debug PartialEq Eq
pub data Exits
  pub found (RefCell (Vec Expr))
  pub wrap  (Vec Span)
  pub check (Option Expr)
```

`exits_of` lists every expression a clause can leave through: the tail of each block,
followed into the branches of an `if` or a `case`, and every `return`.

```voltaic
pub exits_of : &Clause -> Vec Expr
exits_of clause =
  mut found = Vec::new ()
  | &clause.body is ClauseBody::Plain block  = tails_of_block block $ &mut found
  | &clause.body is ClauseBody::Guarded rows =
    mut it = rows.iter ()
    loop
      Some row = it.next () else break
      tails_of_block (&row.body) $ &mut found
  watch = Exits {
    found = RefCell::new $ Vec::new (),
    wrap = Vec::new (),
    check = None,
  }
  mut copy = clause.clone ()
  walk_returns (&mut copy) $ &watch
  found.extend (watch.found.into_inner ())
  found

walk_returns : &mut Clause -> &Exits -> ()
walk_returns clause watch =
  | &mut clause.body is ClauseBody::Plain block  = rewrite_block block (Pass::Exits watch)
  | &mut clause.body is ClauseBody::Guarded rows =
    mut it = rows.iter_mut ()
    loop
      Some row = it.next () else break
      rewrite_guard row (Pass::Exits watch)
    ()
  ()

tails_of_block : &Block -> &mut Vec Expr -> ()
tails_of_block block found =
  | block.stmts.last () is Some last = tails_of (&last.expr) found
  ()

tails_of : &Expr -> &mut Vec Expr -> ()
tails_of e found =
  | e is Expr::Paren { inner, .. }                                            = tails_of inner found
  | e is Expr::If { then_block, r#otherwise, .. }                             =
    | r#otherwise is Some other =
      tails_of_block then_block found
      tails_of_block other found
    ()
  | e is Expr::Case { arms, .. }                                              =
    mut it = arms.iter ()
    loop
      Some arm = it.next () else break
      tails_of (&arm.body) found
    ()
  | e is Expr::Ladder { rows, .. }                                            =
    mut it = rows.iter ()
    loop
      Some row = it.next () else break
      tails_of_block (&row.body) found
    ()
  | e is Expr::Block { label = None, body, .. }                               = tails_of_block body found
  | e is Expr::UnsafeBlock { body, .. }                                       = tails_of_block body found
  | e is Expr::Return { .. } or Expr::Break { .. } or Expr::Continue { .. }   = ()
  | e is Expr::MacroCall { name, .. } && DIVERGING.contains (&name.as_str ()) = ()
  | _                                                                         = found.push (e.clone ())
  ()
```

`exit_site` is the hook [`visit`](visit.vlt.md) calls. `wrap_tails` rewrites a tail
expression in place, and `asserted` builds the replacement: a block that binds the value
to `__vlt_result`, asserts the predicate, and yields the binding. An exit that diverges
is left alone.

```voltaic
pub(crate) exit_site : &mut Expr -> &Exits -> ()
exit_site e watch =
  Expr::Return {
    value = Some held,
    ..
  } = e else return ()
  | &watch.check is Some check =
    | watch.wrap.contains (&held.span ()) =
      **held := asserted (held.as_ref ().clone ()) check
    return ()
  watch.found.borrow_mut ().push (held.as_ref ().clone ())
  ()

wrap_tails_block : &mut Block -> &[Span] -> &Expr -> ()
wrap_tails_block block wrap check =
  | block.stmts.last_mut () is Some last = wrap_tails (&mut last.expr) wrap check
  ()

wrap_tails : &mut Expr -> &[Span] -> &Expr -> ()
wrap_tails e wrap check =
  | wrap.contains (&e.span ())                    = *e := asserted (e.clone ()) check
  | e is Expr::Paren { inner, .. }                = wrap_tails inner wrap check
  | e is Expr::If { then_block, r#otherwise, .. } =
    wrap_tails_block then_block wrap check
    | r#otherwise is Some other = wrap_tails_block other wrap check
    ()
  | e is Expr::Case { arms, .. }                  =
    mut it = arms.iter_mut ()
    loop
      Some arm = it.next () else break
      wrap_tails (&mut arm.body) wrap check
    ()
  | e is Expr::Ladder { rows, .. }                =
    mut it = rows.iter_mut ()
    loop
      Some row = it.next () else break
      wrap_tails_block (&mut row.body) wrap check
    ()
  | e is Expr::Block { label = None, body, .. }   = wrap_tails_block body wrap check
  | e is Expr::UnsafeBlock { body, .. }           = wrap_tails_block body wrap check
  | _                                             = ()
  ()

asserted : Expr -> &Expr -> Expr
asserted value check =
  span = value.span ()
  binder = Ident {
    text = RESULT_BINDER.to_string (),
    span,
  }
  bound = Expr::Binding $ Box::new (Binding {
    pattern = Pattern::Binding $ binder.clone (),
    ty = None,
    value,
    is_mut = false,
    r#otherwise = None,
    span,
  })
  stmts = vec! \-> statement bound \-> statement $ assertion check span \-> statement $ Expr::Ident binder
  Expr::Block {
    label = None,
    body = Block {
      stmts,
      span,
    },
    span,
  }

statement : Expr -> Stmt
statement expr =
  span = expr.span ()
  Stmt {
    expr,
    span,
    leading = Vec::new (),
    trailing = None,
  }

assertion : &Expr -> Span -> Expr
assertion check span = Expr::MacroCall {
  name = "assert".to_string (),
  args = vec! \-> check.clone (),
  span,
}
```

`runtime` turns a predicate written in the source into the expression that is asserted.

```voltaic
pub(crate) runtime : &Expr -> Expr
runtime e = runtime_with e $ &Expr::Ident (Ident {
  text = RESULT_BINDER.to_string (),
  span = e.span (),
})

pub(crate) runtime_with : &Expr -> &Expr -> Expr
runtime_with e result =
  | e is Expr::Paren { inner, span }                            = Expr::Paren {
    inner = Box::new $ runtime_with inner result,
    span = *span,
  }
  | e is Expr::Unary { op, operand, span }                      = Expr::Unary {
    op = *op,
    operand = Box::new $ runtime_with operand result,
    span = *span,
  }
  | e is Expr::Binary { op, lhs, rhs, span }                    = Expr::Binary {
    op = *op,
    lhs = Box::new $ runtime_with lhs result,
    rhs = Box::new $ runtime_with rhs result,
    span = *span,
  }
  | e is Expr::Field { recv, name, span } && name.text == "len" = Expr::Dot {
    recv = Box::new $ runtime_with recv result,
    name = name.clone (),
    args = Vec::new (),
    span = *span,
  }
  | e is Expr::Field { recv, name, span }                       = Expr::Field {
    recv = Box::new $ runtime_with recv result,
    name = name.clone (),
    span = *span,
  }
  | e is Expr::Ident name && name.text == RESULT                = result.clone ()
  | _                                                           = e.clone ()
```

`everything` is the plan that asserts every contract in the program. It is used when the
solver is not consulted.

```voltaic
pub everything : &Program -> Assertions
everything program =
  mut found = Assertions::default ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Fn f = item else continue
    | !is_checked f =
      continue

    | f.clauses.iter ().any (\c -> !c.refinements.is_empty ()) = found.entries.push (f.name.text.clone ())

    | f.sig.ensures.is_some () =
      mut it1 = f.clauses.iter ()
      loop
        Some clause = it1.next () else break
        mut it2 = (exits_of clause).into_iter ()
        loop
          Some exit = it2.next () else break
          found.exits.push (f.name.text.clone (), exit.span ())
  found
```

`assert_contracts` applies a plan: `assert_in` wraps the planned exits of one function
and `entered` puts the parameter assertions at the top of each clause.

```voltaic
pub assert_contracts : &mut Program -> &Assertions -> ()
assert_contracts program plan =
  | plan.is_empty () =
    return ()
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f = assert_in f plan
  ()

assert_in : &mut FnDecl -> &Assertions -> ()
assert_in f plan =
  name            = f.name.text.clone ()
  wrap : Vec Span = ((plan.exits.iter ().filter (\e -> e.0 == name)).map (\e -> e.1)).collect ()
  | !wrap.is_empty () && f.sig.ensures.as_ref () is Some stated =
    check = runtime $ &stated.predicate
    mut it = f.clauses.iter_mut ()
    loop
      Some clause = it.next () else break
      wrap_clause clause (wrap.as_slice ()) $ &check
  | plan.entries.contains (&name)                               =
    mut it = f.clauses.iter_mut ()
    loop
      Some clause = it.next () else break
      entered clause
  ()

wrap_clause : &mut Clause -> &[Span] -> &Expr -> ()
wrap_clause clause wrap check =
  watch = Exits {
    found = RefCell::new $ Vec::new (),
    wrap = wrap.to_vec (),
    check = Some $ check.clone (),
  }
  walk_returns clause $ &watch
  | &mut clause.body is ClauseBody::Plain block  = wrap_tails_block block wrap check
  | &mut clause.body is ClauseBody::Guarded rows =
    mut it = rows.iter_mut ()
    loop
      Some row = it.next () else break
      wrap_tails_block (&mut row.body) wrap check
    ()
  ()

entered : &mut Clause -> ()
entered clause =
  | clause.refinements.is_empty () =
    return ()
  checks : Vec Stmt = (clause.refinements.iter ().map (\r -> statement $ assertion (&runtime (&r.predicate)) r.span)).collect ()
  span = clause.span
  body = std::mem::replace (&mut clause.body) (ClauseBody::Guarded $ Vec::new ())
  mut stmts = checks
  | body is ClauseBody::Plain block  = stmts.extend block.stmts
  | body is ClauseBody::Guarded rows = stmts.push (statement $ Expr::Ladder {
    rows,
    span,
  })
  clause.body := ClauseBody::Plain (Block {
    stmts,
    span,
  })
  ()
```

`prove_exits` asks the solver, for each exit of a function, whether the function's
hypotheses imply the promised predicate with the exit substituted for the result. An exit
that is proved is dropped from the plan, one that is refuted is a refusal, and one the
solver cannot decide stays an assertion. `promised_in` builds the query's goal and
`unsigned_floor` adds what an unsigned parameter's type already guarantees.

```voltaic
pub(crate) prove_exits : &FnDecl -> (&[Checked], &[Ensured]) -> &[(String, usize)] -> &mut Session -> &mut usize -> Option (&Path) -> &mut Queries -> Vec Unresolved
prove_exits f facts pure session fresh cache queries =
  checks  = facts.0
  ensured = facts.1
  Some (Ok promise) = promise_of f else return Vec::new ()
  written = promise.predicate.to_string ()
  | unnamed pure (&promise.predicate) is Some refusal =
    return vec! \-> Unresolved {
      name = f.name.text.clone (),
      shown = format! \-> "the `where result` on `{f.name.text}` is outside the decidable fragment at `{refusal.0}`: {refusal.1}",
      span = promise.span,
      code = Code::RefinementOutsideFragment,
      related = Vec::new (),
    }
  arity      = f.sig.params.len ()
  returned   = f.sig.ret.as_ref ().map_or "" (\t -> t.text.trim ())
  mut failed = Vec::new ()
  mut it = f.clauses.iter ()
  loop
    Some clause = it.next () else break
    steady = steady_names f clause checks
    placed = promised_in clause f (&promise.predicate.trusted ()) (steady.as_slice ()) arity fresh
    floor  = unsigned_floor f clause $ steady.as_slice ()
    mut it1 = (exits_of clause).into_iter ()
    loop
      Some exit = it1.next () else break
      span = exit.span ()
      | &placed is Err name =
        failed.push $ unproved f (&format! \-> "`{f.name.text}` promises `{written}`, which names `{name}`, and this clause rebinds `{name}` or passes it where it may change, so its value on entry is not known at this result") span
        continue
      Ok goal = &placed else continue
      *fresh += 1
      typing   = kinds_at f span.0 checks
      wanted   = with_result goal (&exit) arity (*fresh) pure (typing.as_slice ()) returned
      mut held = hypotheses_known f span.0 checks ensured
      held.retain (\p -> admits pure p)
      held.extend (floor.iter ().cloned ())
      held.extend (ranges_at f span.0 checks)
      verdict = remembered_verdict session (&query (held.as_slice ()) (&wanted)) cache queries
      | verdict is Verdict::Proved                                       = ()
      | verdict is Verdict::Refuted                                      =
        why = refuted_why (held.as_slice ()) (&wanted) session cache queries
        failed.push $ unproved f (&format! \-> "this result does not establish `{written}`, which `{f.name.text}` promises: {why}") span
      | verdict is Verdict::Unanswered reason or Verdict::Missing reason = failed.push (Unresolved {
        name = f.name.text.clone (),
        shown = format! \-> "the postcondition `{written}` of `{f.name.text}` could not be checked at this result, and an unchecked postcondition is never a pass: {reason}",
        span,
        code = Code::RefinementUnanswered,
        related = Vec::new (),
      })
  failed

unproved : &FnDecl -> &str -> Span -> Unresolved
unproved f shown span = Unresolved {
  name = f.name.text.clone (),
  shown = shown.to_string (),
  span,
  code = Code::RefinementUnproved,
  related = Vec::new (),
}

promised_in : &Clause -> &FnDecl -> &Predicate -> &[String] -> usize -> &mut usize -> Result Predicate String
promised_in clause f predicate steady arity fresh =
  mut map = BTreeMap::new ()
  mut it = predicate.mentions ().into_iter ()
  loop
    Some mention = it.next () else break
    root = mention_root $ &mention
    | root == RESULT =
      map.insert (mention.clone ()) (Term::variable $ &reroot (&mention) (&placeholder arity))
      continue
    Some at = parameter_at f (&root) else continue
    | clause.patterns.get at is Some (Pattern::Binding name) =
      | !steady.contains (&name.text) =
        return Err $ name.text.clone ()
      map.insert (mention.clone ()) (Term::variable $ &reroot (&mention) (&name.text))
      continue
    *fresh += 1
    map.insert (mention.clone ()) (Term::variable $ &reroot (&mention) (&format! \-> "__vlt_e{fresh}_{at}"))
  Ok $ substituted predicate (&map)

with_result : &Predicate -> &Expr -> usize -> usize -> &[(String, usize)] -> &[(String, String)] -> &str -> Predicate
with_result goal exit arity fresh pure typing returned =
  mut map = BTreeMap::new ()
  result  = placeholder arity
  mut it = goal.mentions ().into_iter ()
  loop
    Some mention = it.next () else break
    | mention_root (&mention) == result = map.insert (mention.clone ()) ((argument (&mention) exit arity fresh pure).typed typing returned)
  substituted goal (&map)

unsigned_floor : &FnDecl -> &Clause -> &[String] -> Vec Predicate
unsigned_floor f clause steady =
  mut found = Vec::new ()
  mut it = f.sig.params.iter ().zip (clause.patterns.iter ())
  loop
    Some pair = it.next () else break
    | &pair.0.ty is Some written && UNSIGNED.contains (&written.text.trim ()) && pair.1 is Pattern::Binding name && steady.contains (&name.text) = found.push (Predicate::compare (Term::variable $ &name.text) Comparison::AtLeast (Term::literal 0))
  found

pub const UNSIGNED : &[&str] = &["u8", "u16", "u32", "u64", "u128", "usize"]

pub(crate) promised : &Program -> Vec (&FnDecl)
promised program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && (promise_of f).is_some_and (\p -> p.is_ok ()) = found.push f
  found
```
