# `over`, written as the assignment it was

[#536](<../../../../docs/CONSTRUCT_CENSUS.md>) removes `over`, the functional update through
a path. `over (.addr.zip.code) doubled target` lowered to an assignment through the place,
`target.addr.zip.code = doubled(target.addr.zip.code)`, so the rewrite writes that
assignment in Voltaic, `target.addr.zip.code = doubled target.addr.zip.code`, the path
said twice ([`docs/DECLINED.md`](<../../../../docs/DECLINED.md>) records the removal).
The Rust is the same line for line. The gate names one difference, `OVER_MUT_ROW`, which
only the sidecar shows: Lattice reads the assignment as a write to its place and adds
`mut target` to the function's row, where it did not read `over` as one.

`OVER_ASSIGN` is the registry's entry and `over_rewrite` its run. It rewrites the uses from
the last to the first, so the spans before each still hold. A place that is not one name
or a path of fields would be evaluated twice by the assignment, so a file with one is
refused as manual. The census's fourth removal, the broadcast operators, has no rewrite,
since its Rust was chosen from its operands' types; the same walk finds each one, and the
run names it as a manual site (`broadcast_left`) rather than leaving the file looking
migrated with a spelling the compiler refuses.

```voltaic
import std.cell.RefCell
import std.path.Path

import voltaic_ast.Expr

import crate.migrate4.page.{Difference, GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate.visit.{Pass, rewrite_program}

pub OVER_ASSIGN : Rewrite = Rewrite
  name: "over"
  ticket: 536
  reads: Reads.Syntax
  gate: GateShape.NamedDifference OVER_MUT_ROW
  admits: &[]
  run: over_rewrite

OVER_MUT_ROW : Difference = Difference name: "the assigned place's `mut` in a signature's row" accepts: over_mut_row

over_mut_row : &str -> &str -> bool
over_mut_row was now =
  | now.strip_prefix was is Some rest =
    | (rest.strip_prefix " + mut ").or (rest.strip_prefix " ! mut ") is Some name = not name.is_empty! and name.chars!.all (c -> c.is_alphanumeric! or c == '_')
    | _                                                                           = false
  | _                                 = false

over_rewrite : &Path -> &str -> Result Rewritten Refusal
over_rewrite _path text = 'done
  | voltaic_parser.parse_source_accepting_self text is Ok parsed =
    program = parsed
    sites : RefCell (Vec Expr) = RefCell.new $ Vec.new!
    rewrite_program (&mut program) (Pass.Culled $ &sites)
    found : Vec Expr   = sites.into_inner!
    left : Vec Refusal = ((found.iter!.filter (e -> e is Expr.Binary { .. })).map (e -> broadcast_left text (e.span!.0))).collect!
    overs : Vec Expr   = (found.into_iter!.filter (e -> e is Expr.Over { .. })).collect!
    overs.sort_by_key (e -> e.span!)
    current = text.to_string!
    it = overs.iter!.rev!
    loop
      Some e = it.next! else break
      | over_assigned (&current) e is Some done =
        current = done
      | _                                       =
        at = e.span!.0
        break 'done Err (Refusal
          line: Some $ ((text.split_at at).0.matches '\n').count! + 1
          reason: "manual: `over` through a place that is not a name or a path of fields; bind the place first, then assign through it".to_string!)
    Ok (Rewritten text: current renames: Vec.new! dropped: Vec.new! manual: left)
  | _                                                            = Err (Refusal line: None reason: "the file does not parse, so its `over` cannot be found".to_string!)

broadcast_left : &str -> usize -> Refusal
broadcast_left text at = Refusal
  line: Some $ ((text.split_at at).0.matches '\n').count! + 1
  reason: "manual: a broadcast operator (`.+ .- .* ./`) is removed in Voltaic 4 and has no rewrite, since its Rust was chosen from its operands' types: write the iteration it stood for, `xs.iter!.zip ys.iter!` mapped with the operator over two collections, or a map with the scalar over one (#536)".to_string!
```

`over_assigned` writes one use. `over_place` is a name or a path of fields, the places an
assignment reads and writes without evaluating anything twice.

```voltaic
over_assigned : &str -> &Expr -> Option String
over_assigned text e = 'done
  Expr.Over {
    selector,
    function,
    place,
    span,
  } = e else break 'done None
  | not over_place place.as_ref! = None
  | _                            =
    path   = (selector.iter!.map (s -> format ".{s.text}")).collect! : String
    target = &text[place.span!.0..place.span!.1]
    call   = &text[function.span!.0..function.span!.1]
    before = &text[0..span.0]
    after  = &text[span.1..text.len!]
    Some $ format "{before}{target}{path} = {call} {target}{path}{after}"

over_place : &Expr -> bool
over_place (Expr.Ident _) = true
over_place (Expr.Field { recv, .. }) = over_place $ recv.as_ref!
over_place _ = false
```
