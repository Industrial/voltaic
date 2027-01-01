# Deleting `@!voltaic::propagate`, and the `?` the default supplies

From 4.0 every file propagates its errors with no `?`, so the attribute that opted a 3.x
file in says nothing, and the compiler refuses it
([doc 140 §7.4](<../../../../docs/140 - 141 - What Is Implicit.md#74-the-migrator>)).
This rewrite deletes it. It runs right after [`propagate`](propagate.vlt.md), which arms
every file and writes `~` where a value is kept, so the file it reads already means under
4.0 what it meant under 3.x, and deleting the line changes no Rust.

It is also the first rewrite that reads its file as 4.0 reads it
([`reading_for`](page.vlt.md)), so it is where a written `?` that the default supplies goes:
one whose deletion leaves the Rust byte for byte as it was. `propagate` cannot delete those
in a file it did not arm, because its gate reads the file as 3.x, where the `?` is what
propagates. That is every file written for 4.0, the compiler's own crates among them.

`PROPAGATE_DEFAULT` is the registry's entry, gated `Identical`, and `default_rewrite` its
run: `deleted`, then `unsupplied`. `deleted` removes the attribute line, in either spelling
(`attribute`), with the blank line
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
  reads: Reads.Lattice
  gate: GateShape.Identical
  admits: &[]
  run: default_rewrite

default_rewrite : &Path -> &str -> Result Rewritten Refusal
default_rewrite path text = (deleted path text).map (cleared -> Rewritten text: (unsupplied path $ &cleared) renames: Vec.new! dropped: Vec.new! manual: Vec.new!)

deleted : &Path -> &str -> Result String Refusal
deleted path text = 'done
  lines : Vec (&str) = (text.split '\n').collect!
  Some at = lines.iter!.position (l -> attribute l) else break 'done Ok text.to_string!
  Some was = crate.migrate4.page.built_both path text else break 'done Err (Refusal
    line: None
    reason: "the file does not build, so the deletion cannot be held to its Rust".to_string!)
  closed = without lines.as_slice! at $ gap_is_code path lines.as_slice! at
  | crate.migrate4.page.built_both path (&closed) == Some was = break 'done Ok closed
  Ok $ without lines.as_slice! at false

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

`unsupplied` deletes each written `?` the default supplies. The candidates are found in the
text (`questions`): a `?` after a name, a call's `!`, or a closing bracket, outside a
comment, a string and a `rust` block. One followed by `is` or `else` is left out, since the
scrutinee of `is` and the left of `else` keep the value
([doc 140 §7.1](<../../../../docs/140 - 141 - What Is Implicit.md#71-the-40-spelling-q12>)).
The text is not asked whether a candidate propagates: the Rust is. Every candidate is deleted
at once first, and kept when the file builds to the same Rust and sidecar; otherwise each is
tried alone, in order, in two spellings (`spelled`): the brackets that held its operand go
with it, and so does a `~` just inside them, since `(~f a)?` is what a 4.0 file wrote for a
propagated call before the written `?` was refused, and `f a` is that call with the default;
then the `?` alone. Each deletion is at or before its own `?`, so a later candidate moves
back by what the earlier ones removed (`shift`).

```voltaic
unsupplied : &Path -> &str -> String
unsupplied path text = 'done
  sites = questions text
  | sites.is_empty! = break 'done text.to_string!
  Some was = crate.migrate4.page.built_both path text else break 'done text.to_string!
  all = text.to_string!
  back = sites.iter!.rev!
  loop
    Some site = back.next! else break
    all = spelled (&all) (*site) false
  | same path (&all) $ &was = break 'done all
  now   = text.to_string!
  shift = 0
  it = sites.iter!
  loop
    Some site = it.next! else break
    from  = *site - shift
    whole = spelled (&now) from true
    plain = spelled (&now) from false
    | same path (&whole) $ &was                    =
      shift += now.len! - whole.len!
      now = whole
    | plain != whole and same path (&plain) (&was) =
      shift += 1
      now = plain
  now

same : &Path -> &str -> &(String, String) -> bool
same path text was = (crate.migrate4.page.built_both path text).is_some_and (built -> &built == was)

spelled : &str -> usize -> bool -> String
spelled text mark whole = 'done
  head = &text[0..mark]
  tail = &text[mark + 1..text.len!]
  | not whole or not head.ends_with ')' = break 'done format "{head}{tail}"
  Some open = opening head else break 'done format "{head}{tail}"
  inner  = &head[open + 1..head.len! - 1]
  kept   = inner.strip_prefix '~' else inner
  before = &head[0..open]
  format "{before}{kept}{tail}"

opening : &str -> Option usize
opening head = 'done
  bytes         = head.as_bytes!
  depth : usize = 0
  i : usize     = bytes.len!
  loop
    | i == 0 = break 'done None
    i -= 1
    | bytes[i] == b')' = depth += 1
    | bytes[i] == b'(' =
      depth -= 1
      | depth == 0 = break 'done Some i

questions : &str -> Vec usize
questions text =
  found : Vec usize = Vec.new!
  offset            = 0
  quoted            = false
  it = text.split_inclusive '\n'
  loop
    Some line = it.next! else break
    comment = line.trim_start!.starts_with "--"
    fenced  = not comment and (line.matches "\"\"\"").count! % 2 == 1
    | not quoted and not fenced and not comment = found.extend ((on_line line).into_iter!.map (i -> offset + i))
    | fenced                                    =
      quoted = not quoted
    offset += line.len!
  found

on_line : &str -> Vec usize
on_line line =
  found : Vec usize = Vec.new!
  bytes             = line.as_bytes!
  inside            = false
  i : usize         = 0
  loop
    | i >= bytes.len! = break
    c = bytes[i]
    | inside and c == b'\\'                                                                                      = i += 1
    | c == b'"'                                                                                                  =
      inside = not inside
    | not inside and c == b'?' and i > 0 and operand_end bytes[i - 1] and ends_operand (&line[i + 1..line.len!]) = found.push i
    i += 1
  found

operand_end : u8 -> bool
operand_end b = b.is_ascii_alphanumeric! or b == b'_' or b == b')' or b == b'!' or b == b']'

ends_operand : &str -> bool
ends_operand rest =
  | rest.starts_with " is " or rest.starts_with " else" = false
  | _                                                   = rest.is_empty! or rest.starts_with ([' ', '\n', '\r', ')', ']', '.', ',', ';'])
```
