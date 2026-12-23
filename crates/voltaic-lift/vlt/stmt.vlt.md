# Statements and blocks

`lift_block` lifts a block's statements at an indentation, falling back to inline Rust for
a statement that has no lifted form and recording a hatch for it. `ends_in_value` and
`block_like` decide how a block's last expression is written.

```voltaic
import quote::ToTokens
import syn::spanned::Spanned
import syn::{Expr, Pat, Stmt}

import crate::expr::{is_atomic, lift_expr, lift_macro}
import crate::pat::lift_pat
import crate::text::{Forced, Hatch, expr_hatch, gap_comments, has_comment, hatch_at, idiom_at, kept_reason, mark, slice, spanned}

pub lift_block : &str -> &Forced -> &syn::Block -> usize -> bool -> &mut Vec Hatch -> Vec String
lift_block source forced block indent unit hatches =
  mut out : Vec String = Vec::new ()
  count = block.stmts.len ()
  mut from = block.brace_token.span.open ().byte_range ().end
  mut it = block.stmts.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    stmt  = pair.1
    last  = pair.0 + 1 == count
    range = stmt.span ().byte_range ()
    out.extend (gap_comments (&slice source from range.start) indent)
    from := range.end
    outcome = statement source forced stmt indent hatches
    lines : Vec String =
      | outcome is Ok held = held
      | outcome is Err why =
        hatches.push (hatch_at (stmt.span ()) "statement" (&why))
        text    = spanned source (stmt.span ())
        trimmed = text.trim_end ().trim_end_matches ';'
        ((expr_hatch trimmed indent).lines ().map (\l -> l.to_string ())).collect ()
    ladder = lines.iter ().any (\l -> l.trim_start ().starts_with '|')
    out.extend (mark lines range.start)
    | ladder && !last = out.push (String::new ())

  close = block.brace_token.span.close ().byte_range ().start
  out.extend (gap_comments (&slice source from close) indent)
  pad = " ".repeat indent
  | unit && !ends_in_value block = out.push (format! \-> "{pad}()")

  | !unit && out.is_empty () = out.push (format! \-> "{pad}()")
  out

ends_in_value : &syn::Block -> bool
ends_in_value block =
  | block.stmts.last () is Some (Stmt::Expr e None) = !block_like e
  | _                                               = false

pub block_like : &syn::Expr -> bool
block_like (Expr::If _) = true
block_like (Expr::Match _) = true
block_like (Expr::Loop _) = true
block_like (Expr::While _) = true
block_like (Expr::ForLoop _) = true
block_like _ = false
```

`statement` lifts one statement: a `let`, an assignment, a compound assignment, or an
expression. `else_block` finds a `let … else`.

```voltaic
pub statement : &str -> &Forced -> &syn::Stmt -> usize -> &mut Vec Hatch -> Result (Vec String) String
statement source forced stmt indent hatches =
  pad   = " ".repeat indent
  start = stmt.span ().byte_range ().start
  | kept_reason forced start is Some why =
    return Err $ String::from why

  | idiom_at forced start && crate::idiom::statement_idiom source stmt indent is Some lines =
    return Ok lines

  | stmt is Stmt::Local l                                     =
    | !l.attrs.is_empty ()                         =
      return Err $ String::from "an attributed `let` has no lifted form yet"
    | has_comment $ &spanned source (stmt.span ()) =
      return Err $ String::from "a comment inside a statement has nowhere to go in the lifted form"
    target = (lift_pat $ &l.pat)?
    Some init = &l.init else return Err $ String::from "a `let` with no value has no lifted form"
    | block_like $ &init.expr =
      | init.diverge.is_some () =
        return Err $ String::from "a `let ... else` over a block has no lifted form"
      mut lines = vec! \-> format! \-> "{pad}{target} ="
      lines.extend (control source forced (&init.expr) (indent + 2) hatches)?
      return Ok lines
    value = (lift_expr $ &init.expr)?
    | &init.diverge is Some pair =
      Some body = else_block $ &pair.1 else return Err $ String::from "a `let ... else` whose `else` is not a block has no lifted form"
      lines = lift_block source forced body (indent + 2) false hatches
      | lines.len () == 1 =
        return Ok $ vec! \-> format! \-> "{pad}{target} = {value} else {(lines[0].trim ())}"
      mut out = vec! \-> format! \-> "{pad}{target} = {value} else"
      out.extend lines
      return Ok out
    Ok $ vec! \-> format! \-> "{pad}{target} = {value}"
  | stmt is Stmt::Expr e _ && block_like e                    = control source forced e indent hatches
  | has_comment $ &spanned source (stmt.span ())              = Err $ String::from "a comment inside a statement has nowhere to go in the lifted form"
  | stmt is Stmt::Expr (Expr::Assign a) _                     =
    left  = (lift_expr $ &a.left)?
    right = (lift_expr $ &a.right)?
    Ok $ vec! \-> format! \-> "{pad}{left} := {right}"
  | stmt is Stmt::Expr (Expr::Binary b) _ && compound (&b.op) =
    left  = (lift_expr $ &b.left)?
    right = (lift_expr $ &b.right)?
    op    = b.op.to_token_stream ().to_string ()
    Ok $ vec! \-> format! \-> "{pad}{left} {op} {right}"
  | stmt is Stmt::Expr e _                                    =
    shown = (lift_expr e)?
    Ok $ vec! \-> format! \-> "{pad}{shown}"
  | stmt is Stmt::Macro m && m.attrs.is_empty ()              =
    shown = (lift_macro $ &m.mac)?
    Ok $ vec! \-> format! \-> "{pad}{shown}"
  | _                                                         = Err $ String::from "an item inside a function body has no lifted form yet"

compound : &syn::BinOp -> bool
compound op =
  shown = op.to_token_stream ().to_string ()
  shown.ends_with '=' && shown != "==" && shown != "!=" && shown != "<=" && shown != ">="

else_block : &syn::Expr -> Option (&syn::Block)
else_block expr =
  | expr is Expr::Block b && b.label.is_none () && b.attrs.is_empty () = Some $ &b.block
  | _                                                                  = None
```

`control` lifts the statement forms of control flow. An `if` chain becomes a guard ladder,
built by `ladder` with `row` for each row, and a `match` becomes rows of pattern tests,
built by `arms`, with `split_guard` separating an arm's guard.

```voltaic
pub control : &str -> &Forced -> &syn::Expr -> usize -> &mut Vec Hatch -> Result (Vec String) String
control source forced expr indent hatches =
  pad = " ".repeat indent
  | expr is Expr::If i                            = ladder source forced i indent hatches
  | expr is Expr::Match m                         = arms source forced m indent hatches
  | expr is Expr::Loop l && l.label.is_none ()    =
    mut out = vec! \-> format! \-> "{pad}loop"
    out.extend (lift_block source forced (&l.body) (indent + 2) false hatches)
    Ok out
  | expr is Expr::While w && w.label.is_none ()   =
    inner   = " ".repeat (indent + 2)
    mut out = vec! \-> format! \-> "{pad}loop"
    | w.cond.as_ref () is Expr::Let l =
      bound = (lift_pat $ &l.pat)?
      value = (lift_expr $ &l.expr)?
      out.push (format! \-> "{inner}{bound} = {value} else break")
    | _                               =
      check = (lift_expr $ &w.cond)?
      out.push (format! \-> "{inner}| !({check}) = break")
    out.extend (lift_block source forced (&w.body) (indent + 2) false hatches)
    Ok out
  | expr is Expr::ForLoop f && f.label.is_none () =
    inner = " ".repeat (indent + 2)
    bound = (lift_pat $ &f.pat)?
    over  = (lift_expr $ &f.expr)?
    shown =
      | is_atomic $ &f.expr = over
      | _                   = format! \-> "({over})"
    cursor  = format! \-> "cursor{indent}"
    mut out = vec! \-> format! \-> "{pad}mut {cursor} = {shown}.into_iter ()"
    out.push (format! \-> "{pad}loop")
    out.push (format! \-> "{inner}Some {(crate::ty::atom (&bound))} = {cursor}.next () else break")
    out.extend (lift_block source forced (&f.body) (indent + 2) false hatches)
    Ok out
  | _                                             = Err $ String::from "a labelled loop has no lifted form yet"

ladder : &str -> &Forced -> &syn::ExprIf -> usize -> &mut Vec Hatch -> Result (Vec String) String
ladder source forced first indent hatches =
  pad = " ".repeat indent
  mut out : Vec String = Vec::new ()
  mut current = first
  loop
    check =
      | current.cond.as_ref () is Expr::Let l =
        value = (lift_expr $ &l.expr)?
        bound = (lift_pat $ &l.pat)?
        shown =
          | is_atomic $ &l.expr = value
          | _                   = format! \-> "({value})"
        format! \-> "{shown} is {bound}"
      | _                                     = (lift_expr $ &current.cond)?
    | has_comment $ &spanned source (current.cond.span ()) =
      return Err $ String::from "a comment inside a condition has nowhere to go in the lifted form"
    body = lift_block source forced (&current.then_branch) (indent + 2) false hatches
    out.extend (row (&pad) (&check) body)
    | &current.else_branch is Some pair && pair.1.as_ref () is Expr::If next =
      current := next
      continue

    | &current.else_branch is Some pair =
      Some block = else_block $ &pair.1 else return Err $ String::from "an `else` that is not a block has no lifted form"
      rest = lift_block source forced block (indent + 2) false hatches
      out.extend (row (&pad) "_" rest)
    break
  Ok out

row : &str -> &str -> Vec String -> Vec String
row pad check body =
  | body.len () == 1 && !body[0].trim_start ().starts_with '|' && !body[0].trim_start ().starts_with "rust" && !body[0].trim_start ().starts_with "loop" = vec! \-> format! \-> "{pad}| {check} = {(body[0].trim ())}"
  | _                                                                                                                                                    =
    mut out = vec! \-> format! \-> "{pad}| {check} ="
    out.extend body
    out

arms : &str -> &Forced -> &syn::ExprMatch -> usize -> &mut Vec Hatch -> Result (Vec String) String
arms source forced m indent hatches =
  pad   = " ".repeat indent
  value = (lift_expr $ &m.expr)?
  subject =
    | is_atomic $ &m.expr = value
    | _                   = format! \-> "({value})"
  mut out : Vec String = Vec::new ()
  mut it = m.arms.iter ()
  loop
    Some arm = it.next () else break
    | !arm.attrs.is_empty ()                          =
      return Err $ String::from "an attributed `match` arm has no lifted form yet"
    | has_comment $ &spanned source (arm.pat.span ()) =
      return Err $ String::from "a comment inside a pattern has nowhere to go in the lifted form"
    parts = split_guard $ &arm.pat
    bound = (lift_pat parts.0)?
    mut check =
      | bound == "_" = String::from "_"
      | _            = format! \-> "{subject} is {bound}"
    | parts.1 is Some guard =
      held = (lift_expr guard)?
      | bound == "_" = check := held
      | _            = check := format! \-> "{check} && {held}"

    body =
      | else_block (&arm.body) is Some block = lift_block source forced block (indent + 2) false hatches
      | block_like $ &arm.body               = (control source forced (&arm.body) (indent + 2) hatches)?
      | _                                    =
        | has_comment $ &spanned source (arm.body.span ()) =
          return Err $ String::from "a comment inside a `match` arm has nowhere to go in the lifted form"
        shown = (lift_expr $ &arm.body)?
        vec! \-> format! \-> "{pad}  {shown}"
    out.extend (row (&pad) (&check) body)
  Ok out

split_guard : &syn::Pat -> (&syn::Pat, Option (&syn::Expr))
split_guard pat =
  | pat is Pat::Guard g = (g.pat.as_ref (), Some $ g.guard.as_ref ())
  | _                   = (pat, None)
```
