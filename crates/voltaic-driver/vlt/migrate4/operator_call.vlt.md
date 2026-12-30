# A declared operator, called as its function

[#536](<../../../../docs/CONSTRUCT_CENSUS.md>) removes the operator declaration
`infixl 6 <+> = merge`, which gave an existing function a spelling and a fixity and emitted
no item: `a <+> b` was always `merge(a, b)` in the Rust. So the rewrite writes each use as
the call, `merge a b`, and deletes the declaration
([`docs/DECLINED.md`](<../../../../docs/DECLINED.md>) records the removal). The gate is the
Rust line for line, with one named difference, `OPERATOR_DOC_KEPT`: on a literate page the
prose above a declaration was its doc comment, `///`, and with the declaration gone it is
an ordinary comment, `//`, with the same text.

`OPERATOR_CALL` is the registry's entry and `operator_rewrite` its run. It rewrites one use
at a time, the innermost first, and parses again after each, so `a <+> b <+> c` becomes
`merge a b <+> c` and then `merge (merge a b) c`, the nesting the fixity decided. An operand
that is not one atom is bracketed, and a bracket inside a call's argument emits nothing, so
the Rust is the operator's. When no use is left, each declaration's line is emptied.

```voltaic
import std.cell.RefCell
import std.path.Path

import voltaic_ast.{Expr, Item, Span}

import crate.migrate4.page.{Difference, GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate.visit.{Pass, rewrite_program}

pub OPERATOR_CALL : Rewrite = Rewrite
  name: "operator"
  ticket: 536
  reads: Reads.Syntax
  gate: GateShape.NamedDifference OPERATOR_DOC_KEPT
  admits: &[]
  run: operator_rewrite

pub(crate) OPERATOR_DOC_KEPT : Difference = Difference
  name: "the doc comment of a deleted declaration, now a comment"
  accepts: operator_doc_kept

operator_doc_kept : &str -> &str -> bool
operator_doc_kept was now =
  | was.trim_start!.strip_prefix "///" is Some doc =
    | now.trim_start!.strip_prefix "//" is Some plain = doc == plain and was.len! - was.trim_start!.len! == now.len! - now.trim_start!.len!
    | _                                               = false
  | _                                              = false

operator_rewrite : &Path -> &str -> Result Rewritten Refusal
operator_rewrite _path text = 'done
  current = text.to_string!
  loop
    Ok parsed = voltaic_parser.parse_source_accepting_self $ &current else break 'done Err (Refusal
      line: None
      reason: "the file does not parse, so its operators cannot be found".to_string!)
    mut program = parsed
    sites : RefCell (Vec Expr) = RefCell.new $ Vec.new!
    rewrite_program (&mut program) (Pass.Culled $ &sites)
    found = sites.into_inner!
    Some use_site = found.iter!.find (e -> e is Expr.UserBinary { .. }) else break 'done Ok (Rewritten
      text: operator_undeclared (&current) program.items.as_slice!
      renames: Vec.new!
      dropped: Vec.new!
      manual: Vec.new!)
    current = operator_called (&current) use_site
```

`operator_called` writes one use as its call. `operator_operand` brackets an operand unless
it is one atom: no space outside brackets and string literals.

```voltaic
operator_called : &str -> &Expr -> String
operator_called text e = 'done
  Expr::UserBinary {
    target,
    lhs,
    rhs,
    span,
    ..
  } = e else break 'done text.to_string!
  left   = operator_operand $ &text[lhs.span!.0..lhs.span!.1]
  right  = operator_operand $ &text[rhs.span!.0..rhs.span!.1]
  before = &text[0..span.0]
  after  = &text[span.1..text.len!]
  format "{before}{target} {left} {right}{after}"

operator_operand : &str -> String
operator_operand operand =
  | operator_atomic operand = operand.to_string!
  | _                       = format "({operand})"

operator_atomic : &str -> bool
operator_atomic operand = 'done
  depth  = 0
  quoted = false
  it = operand.chars!
  loop
    Some c = it.next! else break
    | quoted                           =
      | c == '"' =
        quoted = false
    | c == '"'                         =
      quoted = true
    | c == '(' or c == '[' or c == '{' =
      depth += 1
    | c == ')' or c == ']' or c == '}' =
      depth -= 1
    | c.is_whitespace! and depth == 0  =
      break 'done false
  true
```

`operator_undeclared` empties the line of each declaration, last first, so the spans before
it still hold. The line stays, empty, so a literate page keeps its lines where they were:
a declaration usually sits alone in its code block between lines of prose, and a deleted
line there could not be told from the blank lines around it.

```voltaic
operator_undeclared : &str -> &[Item] -> String
operator_undeclared text items =
  spans : Vec Span = (items.iter!.filter_map operator_declared).collect!
  current          = text.to_string!
  it = spans.iter!.rev!
  loop
    Some span = it.next! else break
    start = (current[0..span.0].rfind '\n').map_or 0 (at -> at + 1)
    end   = (current[span.1..current.len!].find '\n').map_or current.len! (at -> span.1 + at)
    current.replace_range (start..end) ""
  current

operator_declared : &Item -> Option Span
operator_declared (Item.OperatorDecl o) = Some o.span
operator_declared _ = None
```
