# The constructs the census removed

[#536](<../../../docs/CONSTRUCT_CENSUS.md>) counted every construct across the compiler's
own source, the examples and the nixos-dotfiles tools, and four that nothing used outside
their own example leave Voltaic 4: the operator declaration `infixl 6 <+> = merge`,
pattern synonyms, `over` and the broadcast operators `.+ .- .* ./`.
[`docs/DECLINED.md`](<../../../docs/DECLINED.md>) records each with its reason.

Each is still parsed, so `voltaic migrate` can read a 3.x file and rewrite it: the
`operator`, `synonym` and `over` rewrites under [`migrate4`](migrate4.vlt.md) write the
replacement, and a broadcast has none, since its lowering is chosen from its operands'
types. Anywhere else each is `VLT0118`, from `culled`, which [`annotate`](annotate.vlt.md)
calls while it settles a program and which the migrator's own reading skips.
`culled_site` is the hook [`visit`](visit.vlt.md) calls at every expression; it keeps
each user operator, `over` and broadcast, inner ones first, for this check and for the
rewrites.

```voltaic
@!voltaic::propagate

import std.cell.RefCell

import voltaic_ast.{Expr, Item, Program, Span}
import voltaic_diag.Code

import crate.annotate.Unresolved
import crate.visit.{Pass, rewrite_program}

pub(crate) culled_site : &mut Expr -> &RefCell (Vec Expr) -> ()
culled_site e found =
  | e is Expr.UserBinary { .. } or Expr.Over { .. }  = found.borrow_mut!.push e.clone!
  | e is Expr.Binary { op, .. } and op.is_broadcast! = found.borrow_mut!.push e.clone!
  | _                                                = ()

pub(crate) culled : &mut Program -> Vec Unresolved
culled program =
  found : Vec Unresolved = Vec.new!
  mut items = program.items.iter!
  loop
    Some item = items.next () else break
    | item is Item.OperatorDecl o   = found.push $ culled_refusal o.span (format "`{o.fixity.keyword!}` is removed in Voltaic 4: an operator declaration only gave a function a second spelling") "call the function the operator names: under `infixl 6 <+> = merge`, `a <+> b` is `merge a b`. `voltaic migrate` rewrites every use and deletes the declaration (#536, docs/DECLINED.md)"
    | item is Item.PatternSynonym p = found.push $ culled_refusal p.span (format "`pattern {p.name.text}` is removed in Voltaic 4: a pattern synonym was replaced by its pattern when the Rust was written") "write the pattern out where the synonym is used: under `pattern Both a b = (Some a, Some b)`, `Both l r` is `(Some l, Some r)`. `voltaic migrate` substitutes every use and deletes the declaration (#536, docs/DECLINED.md)"
    | _                             = ()
  sites : RefCell (Vec Expr) = RefCell.new $ Vec.new!
  rewrite_program program (Pass.Culled $ &sites)
  mut it = sites.into_inner!.into_iter ()
  loop
    Some e = it.next () else break
    | &e is Expr.Over { span, .. }       = found.push $ culled_refusal (*span) "`over` is removed in Voltaic 4: it was an assignment through a path written once".to_string! "assign through the place: `over (.addr.code) doubled p` is `p.addr.code = doubled p.addr.code`. `voltaic migrate` rewrites it (#536, docs/DECLINED.md)"
    | &e is Expr.Binary { op, span, .. } = found.push $ culled_refusal (*span) (format "`{op.voltaic_text!}` is removed in Voltaic 4: a broadcast operator was lowered from its operands' types") "write the iteration it stood for: over two collections `xs .* ys` is `xs.iter!.zip ys.iter!` mapped with `*`, and over a collection and a scalar `xs .* k` maps `*` with `k`. `voltaic migrate` has no rewrite for it, since the Rust depended on types the source does not name (#536, docs/DECLINED.md)"
    | _                                  = ()
  found.sort_by_key (u -> u.span)
  found

culled_refusal : Span -> String -> &str -> Unresolved
culled_refusal span shown help = Unresolved
  name: help.to_string!
  shown: shown
  span: span
  code: Code.RetiredSpelling
  related: Vec.new!
```
