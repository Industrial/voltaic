# Deleting the written `const`

[#521](<../../../../docs/140 - 141 - What Is Implicit.md#104-the-migrator>) infers `const fn`
for a private, pure, total function, so a `const` marker on such a function's signature
says nothing the compiler does not already know. This rewrite deletes it where the Rust
stays the same, which is exactly where inference agrees
([doc 140 §10.4](<../../../../docs/140 - 141 - What Is Implicit.md#104-the-migrator>)). A
marker inference does not reproduce stays, and so does every marker on a published
function, whose Rust would lose `const` under Q15. The value half is the same edit: a
module-scope `const NAME : T = v` becomes `NAME : T = v`, which is a `const` too, so the
Rust stays the same; one of an interior-mutable type is refused by `VLT0150` once
unmarked, so the gate keeps its keyword.

`CONST_INFERRED` is the registry's entry, gated `Identical`, and `const_rewrite` its run.
`const_marked` lists the private signatures written `name : const T` and the lines written
`const NAME : T = v`; `kept_deletions` deletes the keyword from all of them at once when
that keeps the Rust, and otherwise one at a time.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate.migrate.transpile

pub CONST_INFERRED : Rewrite = Rewrite
  name: "const"
  ticket: 521
  reads: Reads.Row
  gate: GateShape.Identical
  admits: &[]
  run: const_rewrite

const_rewrite : &Path -> &str -> Result Rewritten Refusal
const_rewrite path text = 'done
  Ok was = transpile path text else break 'done Err (Refusal
    line: None
    reason: "the file does not build, so no deletion can be held to its Rust".to_string!)
  lines : Vec String = ((text.split '\n').map (l -> l.to_string!)).collect!
  found = const_marked $ lines.as_slice!
  Ok (Rewritten
    text: kept_deletions path lines.as_slice! found.as_slice! $ &was
    renames: Vec.new!
    dropped: Vec.new!
    manual: Vec.new!)

kept_deletions : &Path -> &[String] -> &[usize] -> &String -> String
kept_deletions path lines found was =
  all = unmarked lines found
  | same path all was = all
  | _                 =
    kept : Vec usize = Vec.new!
    it = found.iter!
    loop
      Some at = it.next! else break
      mut trial = kept.clone!
      trial.push (*at)
      | same path (&unmarked lines trial.as_slice!) was =
        kept = trial
    unmarked lines $ kept.as_slice!

same : &Path -> &str -> &String -> bool
same path text was = (transpile path text).is_ok_and (built -> &built == was)

unmarked : &[String] -> &[usize] -> String
unmarked lines at =
  out : Vec String = Vec.new!
  it = lines.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | at.contains (&pair.0) = out.push (unconst $ pair.1.as_str!)
    | _                     = out.push pair.1.clone!
  out.join "\n"

unconst : &str -> String
unconst line =
  | line.strip_prefix "const " is Some rest     = rest.to_string!
  | line.strip_prefix "pub const " is Some rest = format "pub {rest}"
  | _                                           = line.replacen " : const " " : " 1

written_value : &str -> bool
written_value line = 'done
  rest =
    | line.strip_prefix "pub const " is Some after = after
    | line.strip_prefix "const " is Some after     = after
    | _                                            = break 'done false
  | rest.split_once " : " is Some halves =
    name = halves.0
    not name.is_empty! and name.chars!.all (c -> c.is_alphanumeric! or c == '_') and halves.1.contains " = "
  | _                                    = false

const_marked : &[String] -> Vec usize
const_marked lines =
  found : Vec usize = Vec.new!
  it = lines.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | written_value $ pair.1.as_str!               = found.push pair.0
    | pair.1.split_once " : const " is Some halves =
      head = halves.0
      | not head.is_empty! and head.chars!.all (c -> c.is_alphanumeric! or c == '_') and head.chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_') = found.push pair.0
  found
```
