# Turning on propagation by default, file by file

[#513](<../../../../docs/140 - 141 - What Is Implicit.md#74-the-migrator>) makes a fallible
call pass its failure up with no `?`. In the window that is still behind
`@!voltaic::propagate`, so this rewrite is 3.0's `voltaic migrate --propagate` extended to
every file ([doc 140 §7.4](<../../../../docs/140 - 141 - What Is Implicit.md#74-the-migrator>)):
it adds the attribute, writes `~` before each call whose `Result` or `Option` is the value
wanted, and deletes each `?` the compiler now supplies. Every step is held to the sidecar
as well ([`built_both`](page.vlt.md), #688) and to the Rust the
file built to before, so the rewrite changes no Rust; a file it cannot arm with identical
Rust is refused, naming what is left for a person: a call whose type Lattice cannot see, or
a value that goes where either the `Result` or its payload would fit (`VLT0717`). The
attribute goes above the first line that is neither blank nor a comment, so on a literate
page, whose prose the rewrite sees as comments, it lands in the first code block and the
prose is untouched. A blank line follows it, except where a comment runs straight into the
code: there `gap_after` writes none, because the blank line would reach the Rust between
the comment and the item it documents. On a page that placement can still part a doc from
its item: a page whose first block `synonym` emptied opens on an item whose prose sits above
its block, a `-- |` run in the translation, and the attribute would open that block, so
the page's translation would read the prose as documenting nothing and the Rust would write
it as a plain comment, which only the page's gate sees. So when the first code line follows
a `-- |` line, or the Rust changes with the attribute there, it goes above the first code
line with a blank line above it instead (`first_undocumented`), which documents nothing.

`PROPAGATE` is the registry's entry, gated `Identical`, and `propagate_rewrite` its run. A
file already armed only loses the `?` its attribute now supplies. An unarmed one is armed
in two steps, each tried all at once first and one site at a time only when that changes
the Rust: `marked` writes `~` at each site
[`propagation_edits`](../discharge.vlt.md) says would propagate once armed, held to the
unarmed file, where `~` changes nothing; `dropped` deletes each written `?` on a call that
now propagates, held to the armed file.

A file written after #513 with no attribute may already rely on its calls propagating, and
the 3.x reading the gate holds it to is then a program rustc rejects, so a `~` that
"keeps" that reading would stop the propagation the file needs and change its 4.0 Rust
(#785). `relies_on_default` asks rustc, only when there is a site to mark: a file it
rejects as 3.x read it and accepts armed is left unchanged and reported for review. A file
rustc rejects either way, one that does not build alone, is marked as before.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub PROPAGATE : Rewrite = Rewrite
  name: "propagate"
  ticket: 513
  reads: Reads.Lattice
  gate: GateShape.Identical
  admits: &[]
  run: propagate_rewrite

ATTRIBUTE : &str
ATTRIBUTE = "@!voltaic::propagate"

propagate_rewrite : &Path -> &str -> Result Rewritten Refusal
propagate_rewrite path text =
  | crate.migrate4.page.built_both path text is Some was =
    | voltaic_parser.parse_source text is Ok program =
      edits = crate.discharge.propagation_edits (&program) path
      armed = text.lines!.any (l -> l.trim! == ATTRIBUTE)
      | armed                                                     = Ok $ unchanged_renames $ dropped path text edits.drops.as_slice! $ &was
      | not edits.marks.is_empty! and relies_on_default path text = Ok (Rewritten
        text: text.to_string!
        renames: Vec.new!
        dropped: Vec.new!
        manual: vec $ refused RELIES)
      | _                                                         =
        marks = marked path text edits.marks.as_slice! $ &was
        | (voltaic_parser.parse_source $ &marks) is Ok again =
          later  = crate.discharge.propagation_edits (&again) path
          top    = first_code marks
          topped = armed_text marks top
          at =
            | not documented marks top and same path (&topped) (&was) = top
            | _                                                       = first_undocumented marks
          head = armed_text marks at
          | not same path (&head) (&was) = Err $ refused "manual: armed, the file builds to different Rust: a call Lattice cannot type, or one whose value could be the `Result` or its payload (VLT0717), needs `~` or a type written by hand"
          | _                            =
            moved = shifted later.drops.as_slice! at $ head.len! - marks.len!
            Ok $ unchanged_renames $ dropped path (&head) moved.as_slice! $ &was
        | _                                                  = Err $ refused "a `~` this rewrite wrote does not parse"
    | _                                              = Err $ refused "the file does not parse"
  | _                                                    = Err $ refused "the file does not build, so no edit can be held to its Rust"

armed_text : &str -> usize -> String
armed_text text at =
  head = &text[0..at]
  tail = &text[at..text.len!]
  gap  = gap_after head
  format "{head}{ATTRIBUTE}{gap}{tail}"

gap_after : &str -> &'static str
gap_after head =
  | head.is_empty! or head.ends_with "\n\n" = "\n\n"
  | _                                       = "\n"

first_code : &str -> usize
first_code text = 'done
  at     = 0
  mut it = text.split_inclusive '\n'
  loop
    Some line = it.next! else break 'done 0
    | not line.trim!.is_empty! and not line.trim_start!.starts_with "--" =
      break 'done at
    at += line.len!

first_undocumented : &str -> usize
first_undocumented text = 'done
  at     = 0
  before = ""
  mut it = text.split_inclusive '\n'
  loop
    Some line = it.next! else break 'done first_code text
    | not line.trim!.is_empty! and not line.trim_start!.starts_with "--" and before.trim!.is_empty! and at > 0 =
      break 'done at
    at += line.len!
    before = line

documented : &str -> usize -> bool
documented text at = text[0..at].lines!.next_back!.is_some_and (line -> line.trim_start!.starts_with "-- |")

RELIES : &str
RELIES = "review: rustc rejects this file as 3.x read it, with no propagation, and accepts it armed, so it is read as already relying on #513's propagation and no `~` is written (#785)"

relies_on_default : &Path -> &str -> bool
relies_on_default path text = rejected path text and not (rejected path $ &armed_text text (first_code text))

rejected : &Path -> &str -> bool
rejected path text = (crate.check.check path text).is_ok_and (outcome -> outcome.failed)

refused : &str -> Refusal
refused reason = Refusal line: None reason: reason.to_string!

unchanged_renames : String -> Rewritten
unchanged_renames text = Rewritten text: text renames: Vec.new! dropped: Vec.new! manual: Vec.new!

same : &Path -> &str -> &(String, String) -> bool
same path text was = (crate.migrate4.page.built_both path text).is_some_and (built -> &built == was)

shifted : &[(usize, usize)] -> usize -> usize -> Vec (usize, usize)
shifted spans from by = (spans.iter!.map (s -> shifted_one s from by)).collect!

shifted_one : &(usize, usize) -> usize -> usize -> (usize, usize)
shifted_one span from by =
  | span.0 >= from = (span.0 + by, span.1 + by)
  | _              = *span
```

`marked` and `dropped` share their shape: every edit at once, kept when the Rust is the
same, and otherwise each edit alone, in two spellings, kept when it is. Edits are applied
from the end of the text, so an earlier offset still names the same byte. `spelled` writes
`~` before a call, or before it bracketed; `cut` deletes a trailing `?`, first with the
brackets that held its operand and then without.

```voltaic
marked : &Path -> &str -> &[(usize, usize)] -> &(String, String) -> String
marked path text sites was =
  mut order = sites.to_vec!
  order.sort!
  order.reverse!
  all = text.to_string!
  it = order.iter!
  loop
    Some site = it.next! else break
    all = spelled (&all) site.0 site.1 false
  | same path (&all) was = all
  | _                    =
    now = text.to_string!
    walk = order.iter!
    loop
      Some site = walk.next! else break
      plain   = spelled now site.0 site.1 false
      wrapped = spelled now site.0 site.1 true
      | same path (&plain) was   =
        now = plain
      | same path (&wrapped) was =
        now = wrapped
    now

dropped : &Path -> &str -> &[(usize, usize)] -> &(String, String) -> String
dropped path text sites was =
  order : Vec (usize, usize) = (sites.iter!.filter (s -> s.1 > s.0 and s.1 <= text.len! and &text[s.1 - 1..s.1] == "?")).copied!.collect!
  order.sort!
  order.reverse!
  | order.is_empty! = text.to_string!
  | _               =
    all = text.to_string!
    it = order.iter!
    loop
      Some site = it.next! else break
      all = cut (&all) site.0 site.1 true
    | same path (&all) was = all
    | _                    =
      now = text.to_string!
      walk = order.iter!
      loop
        Some site = walk.next! else break
        bare  = cut now site.0 site.1 true
        plain = cut now site.0 site.1 false
        | same path (&bare) was  =
          now = bare
        | same path (&plain) was =
          now = plain
      now

spelled : &str -> usize -> usize -> bool -> String
spelled text start end wrapped =
  head = &text[0..start]
  call = &text[start..end]
  tail = &text[end..text.len!]
  | wrapped = format "{head}~({call}){tail}"
  | _       = format "{head}~{call}{tail}"

cut : &str -> usize -> usize -> bool -> String
cut text start end unwrap =
  | unwrap and end >= start + 3 and &text[start..start + 1] == "(" and &text[end - 2..end - 1] == ")" =
    head  = &text[0..start]
    inner = &text[start + 1..end - 2]
    tail  = &text[end..text.len!]
    format "{head}{inner}{tail}"
  | _                                                                                                 =
    head = &text[0..end - 1]
    tail = &text[end..text.len!]
    format "{head}{tail}"
```
