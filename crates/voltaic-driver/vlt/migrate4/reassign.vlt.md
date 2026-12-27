# Respelling `:=` as `=`

[#511](<../../../../docs/140 - 141 - What Is Implicit.md#54-the-migrator>) retires `:=`:
once an inner-scope `=` over an outer name assigns, `x = v` says what `x := v` said
wherever `x` is bound in an enclosing scope, and a place, `p.x`, `xs[i]` or `*r`, is
assigned by `=` at any depth. This rewrite is row 2 of
[doc 142 §3](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md>)'s order, and must
run after `shadow_rename`, since an unrenamed shadow would read as an assignment.

`REASSIGN` is the registry's entry and `reassign_rewrite` its run. [`scope`](../scope.vlt.md)'s
walk sorts the target of every plain `:=` with `placement`, and each `:=` whose target
keeps its meaning becomes `=`: a place, a name bound outside, a field of the receiver,
and `_`. Two targets do not: a name bound **at the same depth**, which `=` would bind
anew, and a name bound nowhere. Either refuses the file at its line, and the report
names the two fixes the design gives. A compound assignment, `+=` and the rest, already
mutates at any depth and is left alone.

The gate is `Identical` but for one difference it names: `_ := e` lowers to `_ = e;` and
`_ = e` to `let _ = e;`, which is the same program, as #317's compound assignment was.
`discards` is that predicate, and `colon_eq` finds the operator after a target.

A row written on one line, `| c = x := v`, cannot become `| c = x = v`: a row with two `=`
is the spelling plan 60 retired for a pattern test, and the parser refuses it as one. So
`row_split` moves such a body onto its own line under the row, which is the same program and
the layout the formatter gives a row whose body is a statement.

```voltaic
import crate::migrate4::page::{Difference, GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const REASSIGN : Rewrite = Rewrite {
  name = "reassign",
  ticket = 511,
  reads = Reads::Resolver,
  gate = GateShape::NamedDifference (Difference {
    name = "a discard `_ = e;` written `let _ = e;`",
    accepts = discards,
  }),
  admits = &[],
  run = reassign_rewrite,
}

reassign_rewrite : &Path -> &str -> Result Rewritten Refusal
reassign_rewrite _path text =
  Ok parsed = voltaic_parser::parse_source text else return Err (Refusal {
    line = None,
    reason = "the file does not parse, so the scope of each `:=` target cannot be read".to_string (),
  })
  mut program = parsed
  walk = crate::scope::scopes_of (&mut program) crate::scope::Reading::Shadows
  starts = line_starts text
  mut edits : Vec (usize, usize, String) = Vec::new ()
  mut it = walk.assigns.iter ()
  loop
    Some site = it.next () else break
    line = line_of (starts.as_slice ()) site.0.0 + 1
    | site.1 == "same depth" =
      return Err (Refusal {
        line = Some line,
        reason = "manual: this `:=` assigns a name bound at the same depth, where `=` binds a new one (#511): move the assignment into the block that follows it, or rebind the name and let `mut` be inferred".to_string (),
      })
    | site.1 == "unbound"    =
      return Err (Refusal {
        line = Some line,
        reason = "this `:=` assigns a name bound nowhere in its function, which `=` would bind (#511): assign it where it is bound".to_string (),
      })
    Some at = colon_eq text site.0.1 else continue
    edits.push (at, at + 2, "=".to_string ())
    | row_split text (starts.as_slice ()) site.0.0 is Some split = edits.push split
  mut out = text.to_string ()
  edits.sort_by_key (\edit -> std::cmp::Reverse edit.0)
  edits.dedup ()
  mut it = edits.into_iter ()
  loop
    Some edit = it.next () else break
    out.replace_range (edit.0..edit.1) (edit.2.as_str ())
  Ok (Rewritten {
    text = out,
    renames = Vec::new (),
    dropped = Vec::new (),
  })

colon_eq : &str -> usize -> Option usize
colon_eq text from =
  rest    = (text.split_at from).1
  found   = (rest.find ":=")?
  between = (rest.split_at found).0
  | between.contains '\n' =
    return None
  Some $ from + found

row_split : &str -> &[usize] -> usize -> Option (usize, usize, String)
row_split text starts target =
  line   = starts[line_of starts target]
  before = (text.get (line..target))?
  | !before.trim_start ().starts_with '|' || !before.trim_end ().ends_with '=' =
    return None
  indent : String = (before.chars ().take_while (\c -> *c == ' ')).collect ()
  Some (line + before.trim_end ().len (), target, format! \-> "\n{indent}  ")

discards : &str -> &str -> bool
discards was now =
  bare = was.trim_start ()
  bare.starts_with "_ = " && now.trim_start () == (format! \-> "let {bare}")

line_starts : &str -> Vec usize
line_starts text =
  mut starts = vec! \-> 0
  mut it = text.match_indices '\n'
  loop
    Some found = it.next () else break
    starts.push (found.0 + 1)
  starts

line_of : &[usize] -> usize -> usize
line_of starts offset = (starts.partition_point (\s -> *s <= offset)).saturating_sub 1
```
