# Statements and blocks

`lift_block` lifts a block's statements at an indentation, falling back to inline Rust for
a statement that has no lifted form and recording a hatch for it. `ends_in_value` and
`block_like` decide how a block's last expression is written.

```voltaic
import quote.ToTokens
import syn.spanned.Spanned
import syn.{Expr, Pat, Stmt}

import crate.expr.{is_atomic, lift_expr, lift_macro}
import crate.pat.lift_pat
import crate.text.{Forced, Hatch, expr_hatch, gap_comments, has_comment, hatch_at, kept_reason, mark, respell_at, slice, spanned}

pub lift_block : &str -> &Forced -> &syn.Block -> usize -> bool -> &mut Vec Hatch -> Vec String
lift_block source forced block indent unit hatches =
  out : Vec String = Vec.new!
  count            = block.stmts.len!
  from             = block.brace_token.span.open!.byte_range!.end
  it = block.stmts.iter!.enumerate!
  loop
    Some pair = it.next! else break
    stmt  = pair.1
    last  = pair.0 + 1 == count
    range = stmt.span!.byte_range!
    out.extend (gap_comments (&slice source from range.start) indent)
    from    = range.end
    outcome = statement source forced stmt indent hatches
    lines : Vec String =
      | outcome is Ok held = held
      | outcome is Err why =
        hatches.push (hatch_at stmt.span! "statement" (&why))
        text    = spanned source stmt.span!
        trimmed = text.trim_end!.trim_end_matches ';'
        ((expr_hatch trimmed indent).lines!.map (l -> l.to_string!)).collect!
    ladder = lines.iter!.any (l -> l.trim_start!.starts_with '|')
    out.extend (mark lines range.start)
    | ladder and not last = out.push String.new!

  close = block.brace_token.span.close!.byte_range!.start
  out.extend (gap_comments (&slice source from close) indent)
  pad = " ".repeat indent
  | unit and not ends_in_value block = out.push (format "{pad}()")

  | not unit and out.is_empty! = out.push (format "{pad}()")
  out

ends_in_value : &syn.Block -> bool
ends_in_value block =
  | block.stmts.last! is Some (Stmt.Expr e None) = not block_like e
  | _                                            = false

pub block_like : &syn.Expr -> bool
block_like (Expr.If _) = true
block_like (Expr.Match _) = true
block_like (Expr.Loop _) = true
block_like (Expr.While _) = true
block_like (Expr.ForLoop _) = true
block_like _ = false
```

`statement` lifts one statement: a `let`, an assignment, a compound assignment, or an
expression. An assignment is written with `=`, which Voltaic 4 reads as an assignment when
the name is bound in an enclosing scope and as a new binding at the same depth
([#511](<../../../docs/MIGRATION.md#plain--reassigns-and--is-gone-511>)); where that
changes the Rust, the round trip keeps the statement as Rust. `else_block` finds a
`let … else`.

```voltaic
pub statement : &str -> &Forced -> &syn.Stmt -> usize -> &mut Vec Hatch -> Result (Vec String) String
statement source forced stmt indent hatches =
  pad   = " ".repeat indent
  start = stmt.span!.byte_range!.start
  | kept_reason forced start is Some why = Err $ String.from why
  | _                                    =
    | respell_at forced start and crate.idiom.statement_idiom source stmt indent forced.idiomatic is Some lines = Ok lines
    | stmt is Stmt.Local l                                                                                      =
      | not l.attrs.is_empty!                    = Err $ String.from "an attributed `let` has no lifted form yet"
      | has_comment $ &spanned source stmt.span! = Err $ String.from "a comment inside a statement has nowhere to go in the lifted form"
      | _                                        =
        target = lift_pat $ &l.pat
        | &l.init is Some init =
          | block_like $ &init.expr =
            | init.diverge.is_some! = Err $ String.from "a `let ... else` over a block has no lifted form"
            | _                     =
              lines = vec $ format "{pad}{target} ="
              lines.extend (control source forced (&init.expr) (indent + 2) hatches)
              Ok lines
          | _                       =
            value = lift_expr $ &init.expr
            | &init.diverge is Some pair =
              | (else_block $ &pair.1) is Some body =
                lines = lift_block source forced body (indent + 2) false hatches
                | lines.len! == 1 = Ok $ vec $ format "{pad}{target} = {value} else {(lines[0].trim!)}"
                | _               =
                  out = vec $ format "{pad}{target} = {value} else"
                  out.extend lines
                  Ok out
              | _                                   = Err $ String.from "a `let ... else` whose `else` is not a block has no lifted form"
            | _                          = Ok $ vec $ format "{pad}{target} = {value}"
        | _                    = Err $ String.from "a `let` with no value has no lifted form"
    | stmt is Stmt.Expr e _ and block_like e                                                                    = control source forced e indent hatches
    | has_comment $ &spanned source stmt.span!                                                                  = Err $ String.from "a comment inside a statement has nowhere to go in the lifted form"
    | stmt is Stmt.Expr (Expr.Assign a) _                                                                       =
      left  = lift_expr $ &a.left
      right = lift_expr $ &a.right
      Ok $ vec $ format "{pad}{left} = {right}"
    | stmt is Stmt.Expr (Expr.Binary b) _ and compound (&b.op)                                                  =
      left  = lift_expr $ &b.left
      right = lift_expr $ &b.right
      op    = b.op.to_token_stream!.to_string!
      Ok $ vec $ format "{pad}{left} {op} {right}"
    | stmt is Stmt.Expr e _                                                                                     =
      shown = lift_expr e
      Ok $ vec $ format "{pad}{shown}"
    | stmt is Stmt.Macro m and m.attrs.is_empty!                                                                =
      shown = lift_macro $ &m.mac
      Ok $ vec $ format "{pad}{shown}"
    | _                                                                                                         = Err $ String.from "an item inside a function body has no lifted form yet"

compound : &syn.BinOp -> bool
compound op =
  shown = op.to_token_stream!.to_string!
  shown.ends_with '=' and shown != "==" and shown != "!=" and shown != "<=" and shown != ">="

else_block : &syn.Expr -> Option (&syn.Block)
else_block expr =
  | expr is Expr.Block b and b.label.is_none! and b.attrs.is_empty! = Some $ &b.block
  | _                                                               = None
```

`control` lifts the statement forms of control flow. An `if` chain becomes a guard ladder,
built by `ladder` with `row` for each row, and a `match` becomes rows of pattern tests,
built by `arms`, with `split_guard` separating an arm's guard and `and` joining it to the
test. `row` writes a one-line body after the row's `=` unless it is a binding or an
assignment, which is a statement and goes beneath (`inline`).

```voltaic
pub control : &str -> &Forced -> &syn.Expr -> usize -> &mut Vec Hatch -> Result (Vec String) String
control source forced expr indent hatches =
  pad = " ".repeat indent
  | expr is Expr.If i                           = ladder source forced i indent hatches
  | expr is Expr.Match m                        = arms source forced m indent hatches
  | expr is Expr.Loop l and l.label.is_none!    =
    out = vec $ format "{pad}loop"
    out.extend (lift_block source forced (&l.body) (indent + 2) false hatches)
    Ok out
  | expr is Expr.While w and w.label.is_none!   =
    inner = " ".repeat (indent + 2)
    out   = vec $ format "{pad}loop"
    | w.cond.as_ref! is Expr.Let l =
      bound = lift_pat $ &l.pat
      value = lift_expr $ &l.expr
      out.push (format "{inner}{bound} = {value} else break")
    | _                            =
      check = lift_expr $ &w.cond
      out.push (format "{inner}| not ({check}) = break")
    out.extend (lift_block source forced (&w.body) (indent + 2) false hatches)
    Ok out
  | expr is Expr.ForLoop f and f.label.is_none! =
    inner = " ".repeat (indent + 2)
    bound = lift_pat $ &f.pat
    over  = lift_expr $ &f.expr
    shown =
      | is_atomic $ &f.expr = over
      | _                   = format "({over})"
    cursor = format "cursor{indent}"
    out    = vec $ format "{pad}mut {cursor} = {shown}.into_iter!"
    out.push (format "{pad}loop")
    out.push (format "{inner}Some {(crate.ty.atom (&bound))} = {cursor}.next! else break")
    out.extend (lift_block source forced (&f.body) (indent + 2) false hatches)
    Ok out
  | _                                           = Err $ String.from "a labelled loop has no lifted form yet"

ladder : &str -> &Forced -> &syn.ExprIf -> usize -> &mut Vec Hatch -> Result (Vec String) String
ladder source forced first indent hatches =
  pad = " ".repeat indent
  out : Vec String = Vec.new!
  (rungs source forced first (&pad) indent hatches $ &mut out)?
  Ok out

rungs : &str -> &Forced -> &syn.ExprIf -> &str -> usize -> &mut Vec Hatch -> &mut Vec String -> Result () String
rungs source forced current pad indent hatches out =
  check =
    | current.cond.as_ref! is Expr.Let l =
      value = lift_expr $ &l.expr
      bound = lift_pat $ &l.pat
      shown =
        | is_atomic $ &l.expr = value
        | _                   = format "({value})"
      format "{shown} is {bound}"
    | _                                  = lift_expr $ &current.cond
  | has_comment $ &spanned source current.cond.span! = Err $ String.from "a comment inside a condition has nowhere to go in the lifted form"
  | _                                                =
    body = lift_block source forced (&current.then_branch) (indent + 2) false hatches
    out.extend (row pad (&check) body)
    | &current.else_branch is Some pair and pair.1.as_ref! is Expr.If next = rungs source forced next pad indent hatches out
    | &current.else_branch is Some pair                                    =
      | else_block (&pair.1) is Some block =
        rest = lift_block source forced block (indent + 2) false hatches
        out.extend (row pad "_" rest)
        Ok ()
      | _                                  = Err $ String.from "an `else` that is not a block has no lifted form"
    | _                                                                    = Ok ()

row : &str -> &str -> Vec String -> Vec String
row pad check body =
  | body.len! == 1 and inline (&body[0]) = vec $ format "{pad}| {check} = {(body[0].trim!)}"
  | _                                    =
    out = vec $ format "{pad}| {check} ="
    out.extend body
    out

inline : &str -> bool
inline line =
  held = line.trim_start!
  not held.starts_with '|' and not held.starts_with "rust" and not held.starts_with "loop" and not held.contains " = "

arms : &str -> &Forced -> &syn.ExprMatch -> usize -> &mut Vec Hatch -> Result (Vec String) String
arms source forced m indent hatches =
  pad   = " ".repeat indent
  value = lift_expr $ &m.expr
  subject =
    | is_atomic $ &m.expr = value
    | _                   = format "({value})"
  out : Vec String = Vec.new!
  it = m.arms.iter!
  loop
    Some arm = it.next! else break
    rows = arm_rows source forced arm (&subject) (&pad) indent hatches
    out.extend rows
  Ok out

arm_rows : &str -> &Forced -> &syn.Arm -> &str -> &str -> usize -> &mut Vec Hatch -> Result (Vec String) String
arm_rows source forced arm subject pad indent hatches =
  | not arm.attrs.is_empty!                     = Err $ String.from "an attributed `match` arm has no lifted form yet"
  | has_comment $ &spanned source arm.pat.span! = Err $ String.from "a comment inside a pattern has nowhere to go in the lifted form"
  | _                                           =
    parts = split_guard $ &arm.pat
    bound = lift_pat parts.0
    mut check =
      | bound == "_" = String.from "_"
      | _            = format "{subject} is {bound}"
    | parts.1 is Some guard =
      held = lift_expr guard
      | bound == "_" =
        check = held
      | _            =
        joined =
          | held.contains " or " = format "({held})"
          | _                    = held
        check = format "{check} and {joined}"

    | else_block (&arm.body) is Some block         =
      body = lift_block source forced block (indent + 2) false hatches
      Ok $ row pad (&check) body
    | block_like $ &arm.body                       =
      body = control source forced (&arm.body) (indent + 2) hatches
      Ok $ row pad (&check) body
    | has_comment $ &spanned source arm.body.span! = Err $ String.from "a comment inside a `match` arm has nowhere to go in the lifted form"
    | _                                            =
      shown = lift_expr $ &arm.body
      Ok $ row pad (&check) $ vec $ format "{pad}  {shown}"

split_guard : &syn.Pat -> (&syn.Pat, Option (&syn.Expr))
split_guard pat =
  | pat is Pat.Guard g = (g.pat.as_ref!, Some $ g.guard.as_ref!)
  | _                  = (pat, None)
```
