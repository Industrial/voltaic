# Deleting a `mut` inference supplies

[#518](<../../../../docs/140 - 141 - What Is Implicit.md#44-the-migrator>) infers `mut` on a
binding from its uses, so a `mut` written on a binding whose uses already make it `mut` can
go. The rewrite asks the inference which ones those are
([`written_muts`](../borrow.vlt.md#what-the-migrator-may-delete)) rather than trying each
candidate against a compile, deletes exactly those, and lets the page's gate prove the
generated Rust is byte for byte what it was. A `mut` the inference cannot reproduce stays
written: a method whose receiver mode Lattice cannot see, or a `mut` rustc would warn
unused. The page is `mutable` because `mut` is a keyword and cannot name a module; the
rewrite is still called `mut`.

`MUT` is the registry's entry, gated `Identical`, and `mut_rewrite` its run: a file that does
not parse refuses, since there is nothing to infer from. It deletes a `mut` only when the inference
writes it back both with the standard library's signatures and without them
(`without_std`, under [`StdHidden`](../dependency.vlt.md)): `bootstrap.sh` has no
`target/voltaic/sigs`, so a `mut` only those signatures prove would be lost on a clean clone,
and the gate, which builds with whatever the directory holds, cannot see that
([#697](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>)). `without_muts` deletes the word
`mut` and the blanks after it at the start of each binding it is given, from the last to
the first so the earlier offsets stay valid, and `formatted` reformats the result, since a
binding that lost its `mut` can join an aligned run of bindings it was not part of. Only the
runs of non-blank lines holding a changed line take the formatter's text, so a page's prose,
which the translation keeps as lines of its own, is never touched (`touched_runs`). Within
those runs a line takes the formatter's text only when the two differ in blanks alone
(`blanks_only`): the formatter still prints the 3.x spelling until batch 6 A teaches it the
4.0 one, so a line it would respell, or a run whose lines it would reflow, keeps the text the
rewrite wrote. Taking its lines regardless respelled what the token phase had just written
and, where a reflow kept the line count, spliced halves of two layouts into a file that no
longer parsed (`examples/optic`, `parser/where_clause`, #688).

```voltaic
import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const MUT : Rewrite = Rewrite {
  name = "mut",
  ticket = 518,
  reads = Reads::Lattice,
  gate = GateShape::Identical,
  admits = &[],
  run = mut_rewrite,
}

mut_rewrite : &Path -> &str -> Result Rewritten Refusal
mut_rewrite path text =
  Some inferred = crate::borrow::inferring path text else return Err (Refusal {
    line = None,
    reason = "the file does not parse, so no `mut` can be held to an inference".to_string (),
  })
  mut program = inferred.0
  everywhere  = without_std path text
  spans : Vec voltaic_ast::Span = ((crate::borrow::written_muts (&mut program) $ &inferred.1).into_iter ().filter (\s -> everywhere.contains s)).collect ()
  | spans.is_empty () =
    return Ok (Rewritten {
      text = text.to_string (),
      renames = Vec::new (),
      dropped = Vec::new (),
    })
  Ok (Rewritten {
    text = formatted text $ without_muts text $ spans.as_slice (),
    renames = Vec::new (),
    dropped = Vec::new (),
  })

without_std : &Path -> &str -> Vec voltaic_ast::Span
without_std path text =
  _hidden = crate::dependency::StdHidden::enter ()
  Some inferred = crate::borrow::inferring path text else return Vec::new ()
  mut program = inferred.0
  crate::borrow::written_muts (&mut program) $ &inferred.1

without_muts : &str -> &[voltaic_ast::Span] -> String
without_muts text spans =
  mut starts : Vec usize = (spans.iter ().map (\s -> s.0)).collect ()
  starts.sort ()
  starts.dedup ()
  mut out = text.to_string ()
  mut it = starts.into_iter ().rev ()
  loop
    Some at = it.next () else break
    rest = &out[at..out.len ()]
    | !rest.starts_with "mut " =
      continue
    blanks = (rest[3..rest.len ()].chars ().take_while (\c -> *c == ' ')).count ()
    out.replace_range (at..at + 3 + blanks) ""
  out

pub(crate) formatted : &str -> String -> String
formatted before after =
  Ok program = voltaic_parser::parse_source_accepting_self $ &after else return after
  shaped           = voltaic_fmt::format (&program) (&after)
  was : Vec (&str) = (before.split '\n').collect ()
  now : Vec (&str) = (after.split '\n').collect ()
  fit : Vec (&str) = (shaped.split '\n').collect ()
  | was.len () != now.len () || now.len () != fit.len () =
    return after
  near = touched_runs (was.as_slice ()) $ now.as_slice ()
  mut out : Vec (&str) = Vec::new ()
  mut it = (0..now.len ()).into_iter ()
  loop
    Some at = it.next () else break
    | near[at] && blanks_only now[at] fit[at] = out.push fit[at]
    | _                                       = out.push now[at]
  out.join "\n"

blanks_only : &str -> &str -> bool
blanks_only left right = (left.chars ().filter (\c -> !c.is_whitespace ())).eq (right.chars ().filter (\c -> !c.is_whitespace ()))

touched_runs : &[&str] -> &[&str] -> Vec bool
touched_runs was now =
  mut near : Vec bool = (now.iter ().map (\_ -> false)).collect ()
  mut start           = 0
  loop
    | start >= now.len ()            =
      break
    | now[start].trim ().is_empty () =
      start += 1
      continue
    mut end = start
    loop
      | end >= now.len () || now[end].trim ().is_empty () =
        break
      end += 1
    | (start..end).any (\at -> was[at] != now[at]) =
      mut at = start
      loop
        | at >= end =
          break
        near[at] := true
        at += 1
    start := end
  near

test "the word and its blanks go, and nothing else"
  text = "main =\n  mut n = 0\n  n += 1\n"
  assert_eq! \-> without_muts text $ &[(9, 18)] \-> "main =\n  n = 0\n  n += 1\n"

test "a line the formatter would respell keeps the rewrite's text"
  assert! \-> blanks_only "  n  = 0" "  n = 0"
  assert! \-> !(blanks_only "  x.f!" "  x.f ()")

test "a span that does not start at `mut` is left alone"
  text = "main =\n  n = 0\n"
  assert_eq! \-> without_muts text $ &[(9, 14)] \-> text
```
