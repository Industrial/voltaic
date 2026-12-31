# Deleting `@!voltaic::propagate`

From 4.0 every file propagates its errors with no `?`, so the attribute that opted a 3.x
file in says nothing, and the compiler refuses it
([doc 140 §7.4](<../../../../docs/140 - 141 - What Is Implicit.md#74-the-migrator>)).
This rewrite deletes it. It runs right after [`propagate`](propagate.vlt.md), which arms
every file and writes `~` where a value is kept, so the file it reads already means under
4.0 what it meant under 3.x, and deleting the line changes no Rust.

`PROPAGATE_DEFAULT` is the registry's entry, gated `Identical`, and `default_rewrite` its
run. It deletes the attribute line, in either spelling (`attribute`), with the blank line
`propagate` writes after it when nothing but a blank line, a comment or the start of the
file stands before it (`without`). When that text builds to other Rust, which it does when
a comment above would run into the code below, only the line is deleted, and the page's
gate decides.

On a page the translation writes a fence as a blank line, so a blank line after the
attribute may be the block's closing fence: a 3.x page often opens with the attribute alone
in its own block. Deleting that blank line would delete the fence, which the page's prose
gate refuses, and the attribute would stay for 4.0 to refuse. So on a page the blank line
goes only when code follows it, which a fence never has; otherwise the attribute's line
goes alone and an attribute alone in its block leaves the block empty (`gap_is_code`).

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub PROPAGATE_DEFAULT : Rewrite = Rewrite
  name: "propagate_default"
  ticket: 513
  reads: Reads.Syntax
  gate: GateShape.Identical
  admits: &[]
  run: default_rewrite

default_rewrite : &Path -> &str -> Result Rewritten Refusal
default_rewrite path text = 'done
  lines : Vec (&str) = (text.split '\n').collect!
  Some at = lines.iter!.position (l -> attribute l) else break 'done Ok (Rewritten text: text.to_string! renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
  Some was = crate.migrate4.page.built_both path text else break 'done Err (Refusal
    line: None
    reason: "the file does not build, so the deletion cannot be held to its Rust".to_string!)
  closed = without lines.as_slice! at $ gap_is_code path lines.as_slice! at
  | crate.migrate4.page.built_both path (&closed) == Some was =
    break 'done Ok (Rewritten text: closed renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
  Ok (Rewritten
    text: without lines.as_slice! at false
    renames: Vec.new!
    dropped: Vec.new!
    manual: Vec.new!)

attribute : &str -> bool
attribute line = line.trim! == "@!voltaic::propagate" or line.trim! == "#![voltaic::propagate]"

gap_is_code : &Path -> &[&str] -> usize -> bool
gap_is_code path lines at =
  | not crate.literate.is_literate path = true
  | _                                   =
    next = lines.get (at + 2)
    next.is_some_and (line -> not line.trim!.is_empty! and not line.trim_start!.starts_with "--")

without : &[&str] -> usize -> bool -> String
without lines at gap =
  before = at == 0 or lines[at - 1].trim!.is_empty! or lines[at - 1].trim_start!.starts_with "--"
  after  = at + 1 < lines.len! and lines[at + 1].trim!.is_empty!
  skip =
    | gap and before and after = 2
    | _                        = 1
  kept : Vec (&str) = Vec.new!
  kept.extend_from_slice (&lines[0..at])
  kept.extend_from_slice (&lines[at + skip..lines.len!])
  kept.join "\n"
```
