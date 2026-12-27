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
the comment and the item it documents.

`PROPAGATE` is the registry's entry, gated `Identical`, and `propagate_rewrite` its run. A
file already armed only loses the `?` its attribute now supplies. An unarmed one is armed
in two steps, each tried all at once first and one site at a time only when that changes
the Rust: `marked` writes `~` at each site
[`propagation_edits`](../discharge.vlt.md) says would propagate once armed, held to the
unarmed file, where `~` changes nothing; `dropped` deletes each written `?` on a call that
now propagates, held to the armed file.

```voltaic
import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const PROPAGATE : Rewrite = Rewrite {
  name = "propagate",
  ticket = 513,
  reads = Reads::Lattice,
  gate = GateShape::Identical,
  admits = &[],
  run = propagate_rewrite,
}

ATTRIBUTE : &str
ATTRIBUTE = "@!voltaic::propagate"

propagate_rewrite : &Path -> &str -> Result Rewritten Refusal
propagate_rewrite path text =
  Some was = crate::migrate4::page::built_both path text else return Err $ refused "the file does not build, so no edit can be held to its Rust"
  Ok program = voltaic_parser::parse_source text else return Err $ refused "the file does not parse"
  edits = crate::discharge::propagation_edits (&program) path
  armed = text.lines ().any (\l -> l.trim () == ATTRIBUTE)
  | armed =
    return Ok $ unchanged_renames $ dropped path text (edits.drops.as_slice ()) $ &was
  marks = marked path text (edits.marks.as_slice ()) $ &was
  Ok again = voltaic_parser::parse_source $ &marks else return Err $ refused "a `~` this rewrite wrote does not parse"
  later = crate::discharge::propagation_edits (&again) path
  head  = armed_text $ &marks
  | !same path (&head) (&was) =
    return Err $ refused "manual: armed, the file builds to different Rust: a call Lattice cannot type, or one whose value could be the `Result` or its payload (VLT0717), needs `~` or a type written by hand"
  moved = shifted (later.drops.as_slice ()) $ head.len () - marks.len ()
  Ok $ unchanged_renames $ dropped path (&head) (moved.as_slice ()) $ &was

armed_text : &str -> String
armed_text text =
  at   = first_code text
  head = &text[0..at]
  tail = &text[at..text.len ()]
  gap  = gap_after head
  format! \-> "{head}{ATTRIBUTE}{gap}{tail}"

gap_after : &str -> &'static str
gap_after head =
  | head.is_empty () || head.ends_with "\n\n" = "\n\n"
  | _                                         = "\n"

first_code : &str -> usize
first_code text =
  mut at = 0
  mut it = text.split_inclusive '\n'
  loop
    Some line = it.next () else return 0
    | !line.trim ().is_empty () && !line.trim_start ().starts_with "--" =
      return at
    at += line.len ()

refused : &str -> Refusal
refused reason = Refusal {
  line = None,
  reason = reason.to_string (),
}

unchanged_renames : String -> Rewritten
unchanged_renames text = Rewritten {
  text,
  renames = Vec::new (),
  dropped = Vec::new (),
}

same : &Path -> &str -> &(String, String) -> bool
same path text was = (crate::migrate4::page::built_both path text).is_some_and (\built -> &built == was)

shifted : &[(usize, usize)] -> usize -> Vec (usize, usize)
shifted spans by = (spans.iter ().map (\s -> (s.0 + by, s.1 + by))).collect ()
```

`marked` and `dropped` share their shape: every edit at once, kept when the Rust is the
same, and otherwise each edit alone, in two spellings, kept when it is. Edits are applied
from the end of the text, so an earlier offset still names the same byte. `spelled` writes
`~` before a call, or before it bracketed; `cut` deletes a trailing `?`, first with the
brackets that held its operand and then without.

```voltaic
marked : &Path -> &str -> &[(usize, usize)] -> &(String, String) -> String
marked path text sites was =
  mut order = sites.to_vec ()
  order.sort ()
  order.reverse ()
  mut all = text.to_string ()
  mut it = order.iter ()
  loop
    Some site = it.next () else break
    all := spelled (&all) site.0 site.1 false
  | same path (&all) was =
    return all
  mut now = text.to_string ()
  mut walk = order.iter ()
  loop
    Some site = walk.next () else break
    plain   = spelled (&now) site.0 site.1 false
    wrapped = spelled (&now) site.0 site.1 true
    | same path (&plain) was   = now := plain
    | same path (&wrapped) was = now := wrapped
  now

dropped : &Path -> &str -> &[(usize, usize)] -> &(String, String) -> String
dropped path text sites was =
  mut order : Vec (usize, usize) = (sites.iter ().filter (\s -> s.1 > s.0 && s.1 <= text.len () && &text[s.1 - 1..s.1] == "?")).copied ().collect ()
  order.sort ()
  order.reverse ()
  | order.is_empty () =
    return text.to_string ()
  mut all = text.to_string ()
  mut it = order.iter ()
  loop
    Some site = it.next () else break
    all := cut (&all) site.0 site.1 true
  | same path (&all) was =
    return all
  mut now = text.to_string ()
  mut walk = order.iter ()
  loop
    Some site = walk.next () else break
    bare  = cut (&now) site.0 site.1 true
    plain = cut (&now) site.0 site.1 false
    | same path (&bare) was  = now := bare
    | same path (&plain) was = now := plain
  now

spelled : &str -> usize -> usize -> bool -> String
spelled text start end wrapped =
  head = &text[0..start]
  call = &text[start..end]
  tail = &text[end..text.len ()]
  | wrapped =
    return format! \-> "{head}~({call}){tail}"
  format! \-> "{head}~{call}{tail}"

cut : &str -> usize -> usize -> bool -> String
cut text start end unwrap =
  | unwrap && end >= start + 3 && &text[start..start + 1] == "(" && &text[end - 2..end - 1] == ")" =
    head  = &text[0..start]
    inner = &text[start + 1..end - 2]
    tail  = &text[end..text.len ()]
    return format! \-> "{head}{inner}{tail}"
  head = &text[0..end - 1]
  tail = &text[end..text.len ()]
  format! \-> "{head}{tail}"
```
