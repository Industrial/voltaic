# Deleting a `move` inference supplies

[#519](<../../../../docs/140 - 141 - What Is Implicit.md#84-the-migrator>) writes `move` on a
closure that escapes while some capture would otherwise be taken by reference, so a `move`
written where the inference would write the same can go: `adder n = move \x -> x + n`
becomes `adder n = \x -> x + n`. The inference marks each such closure
([`written_moves`](../capture.vlt.md#closures-that-must-own-their-captures)), so the rewrite
deletes exactly those and the page's gate proves the Rust unchanged. A `move` on a closure
handed to a callee Voltaic cannot see stays written: inference writes no `move` there, and
the gate is what proves it must stay. The rewrite is named `move`; `move` is a keyword, so
the module is `moving`.

`MOVE` is the registry's entry, gated `Identical`, and `move_rewrite` its run.
`without_move` deletes the keyword before each marked closure, with the space after it,
from the last to the first, and the result is reformatted as
[`mutable`](mutable.vlt.md) does. `keyword_before` finds the keyword: at the closure's
first byte, or as the last word before it.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub MOVE : Rewrite = Rewrite
  name: "move"
  ticket: 519
  reads: Reads.Lattice
  gate: GateShape.Identical
  admits: &[]
  run: move_rewrite

move_rewrite : &Path -> &str -> Result Rewritten Refusal
move_rewrite path text = 'done
  Some inferred = crate.borrow.inferring path text else break 'done Err (Refusal
    line: None
    reason: "the file does not parse, so no `move` can be held to an inference".to_string!)
  found = crate.capture.written_moves (&inferred.0) $ &inferred.1
  | found.is_empty! = Ok (Rewritten text: text.to_string! renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
  | _               = Ok (Rewritten
    text: crate.migrate4.mutable.formatted text $ without_move text $ found.as_slice!
    renames: Vec.new!
    dropped: Vec.new!
    manual: Vec.new!)

without_move : &str -> &[voltaic_ast.Span] -> String
without_move text found =
  mut sites = found.to_vec!
  sites.sort!
  sites.dedup!
  out = text.to_string!
  it = sites.into_iter!.rev!
  loop
    Some site = it.next! else break
    | keyword_before text site.0 is Some at = out.replace_range at ""
  out

keyword_before : &str -> usize -> Option (std.ops.Range usize)
keyword_before text start =
  | text[start..text.len!].starts_with "move " = Some $ start..start + 5
  | _                                          =
    before = text[0..start].trim_end!
    | not before.ends_with "move" = None
    | _                           =
      from = before.len! - 4
      | from > 0 and text.as_bytes![from - 1].is_ascii_alphanumeric! = None
      | _                                                            = Some $ from..start

test "the keyword at the closure's start goes with its space"
  text = "adder n = move \\x -> x + n"
  assert_eq (without_move text $ &[(10, 26)]) "adder n = \\x -> x + n"

test "the keyword just before the closure goes too"
  text = "f $ move \\-> k"
  assert_eq (without_move text $ &[(9, 14)]) "f $ \\-> k"

test "a name ending in move is not the keyword"
  assert_eq (keyword_before "remove \\-> k" 7) None
```
