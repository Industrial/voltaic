# Deleting the written `async`

[#520](<../../../../docs/140 - 141 - What Is Implicit.md#94-the-migrator>) infers `async`
from what a function awaits, and spells the two shapes with nothing to infer from as
`@async`: a function that awaits nothing, and a block that is a future value. This rewrite
moves a 3.x file to that spelling ([doc 140 §9.4](<../../../../docs/140 - 141 - What Is Implicit.md#94-the-migrator>)):
a signature's `async` marker is deleted where the body's awaits already make the function
async, and replaced by `@async` above the signature where they do not; `work = async` over
a block becomes `@async` above `work =`. Every edit is held to the Rust the file built to and to its sidecar
([`built_both`](page.vlt.md)): a `double : async i32 -> i32` that awaits nothing loses
`async` from its Rust and its sidecar without the marker, so it takes `@async` above its
signature, which keeps both (#688). The written marker is `VLT0118` since 2027-01-01, so a
marker no spelling holds is left for a person, and the file stops building until they
write one.

`ASYNC_INFERRED` is the registry's entry, gated `Identical`, and `async_rewrite` its run. A file that
does not build refuses. `async_edits` proposes, for each candidate line, the two spellings
in the order tried; `kept_edits` tries the first spelling of every candidate at once, the
usual outcome, and otherwise one candidate at a time, each spelling in turn.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub ASYNC_INFERRED : Rewrite = Rewrite
  name: "async"
  ticket: 520
  reads: Reads.Row
  gate: GateShape.Identical
  admits: &[]
  run: async_rewrite

async_rewrite : &Path -> &str -> Result Rewritten Refusal
async_rewrite path text = 'done
  Some was = crate.migrate4.page.built_both path text else break 'done Err (Refusal
    line: None
    reason: "the file does not build, so no edit can be held to its Rust".to_string!)
  lines : Vec String = ((text.split '\n').map (l -> l.to_string!)).collect!
  found = async_edits $ lines.as_slice!
  Ok (Rewritten
    text: kept_edits path lines.as_slice! found.as_slice! $ &was
    renames: Vec.new!
    dropped: Vec.new!
    manual: Vec.new!)

kept_edits : &Path -> &[String] -> &[(usize, Vec (Vec String))] -> &(String, String) -> String
kept_edits path lines found was =
  first = lines.to_vec!
  it = found.iter!.rev!
  loop
    Some edit = it.next! else break
    first.splice (edit.0..edit.0 + 1) edit.1[0].clone!
  | held path (&first.join "\n") was = first.join "\n"
  | _                                =
    now = lines.to_vec!
    walk = found.iter!.rev!
    loop
      Some edit = walk.next! else break
      spellings = edit.1.iter!
      loop
        Some spelling = spellings.next! else break
        trial = now.clone!
        trial.splice (edit.0..edit.0 + 1) spelling.clone!
        | held path (&trial.join "\n") was =
          now = trial
          break
    now.join "\n"

held : &Path -> &str -> &(String, String) -> bool
held path text was = (crate.migrate4.page.built_both path text).is_some_and (built -> &built == was)
```

`async_edits` reads lines, since the compiler judges what it proposes. A marked signature
is `name : async T` at the left margin, optionally `pub`; its spellings are the line without
the marker, then `@async` above that line. A deferred block is `name = async` alone on its
line, indented; its one spelling is `@async` above `name =`.

```voltaic
async_edits : &[String] -> Vec (usize, Vec (Vec String))
async_edits lines =
  found : Vec (usize, Vec (Vec String)) = Vec.new!
  it = lines.iter!.enumerate!
  loop
    Some pair = it.next! else break
    line = pair.1
    | line.split_once " : async " is Some halves and signature_head halves.0                                       =
      bare = format "{halves.0} : {halves.1}"
      deleted : Vec String = vec $ bare.clone!
      moved : Vec String = vec "@async".to_string! bare
      found.push (pair.0, vec deleted moved)
    | line.trim_end!.strip_suffix " = async" is Some head and line.starts_with ' ' and plain_name head.trim_start! =
      indent = &line[0..line.len! - line.trim_start!.len!]
      above = format "{indent}@async"
      named = format "{head} ="
      marked : Vec String = vec above named
      found.push (pair.0, vec marked)
  found

signature_head : &str -> bool
signature_head head =
  name =
    | head.strip_prefix "pub " is Some rest = rest
    | _                                     = head
  not head.starts_with ' ' and plain_name name

plain_name : &str -> bool
plain_name name = not name.is_empty! and name.chars!.all (c -> c.is_alphanumeric! or c == '_') and name.chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_')
```
