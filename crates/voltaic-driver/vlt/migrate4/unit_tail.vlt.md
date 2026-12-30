# Deleting a `()` tail and a `: ()` signature

[#508](<../../../../docs/139 - Voltaic 4 Tokens.md#54-the-migrator-rewrite-migrate4unit_tail>)
lets a body end in a statement and return `()`, so the closing `()` line a 3.x body
needed, and the signature `main : ()` that says nothing else, can go. Whether a given `()`
can go depends on types: after a statement or a call that gives `()` it is redundant,
after a value it discards that value, and the rewrite has no types. So it asks the
compiler instead ([doc 139 §5.4](<../../../../docs/139 - Voltaic 4 Tokens.md#54-the-migrator-rewrite-migrate4unit_tail>)):
it deletes one candidate at a time and keeps the deletion only when the generated Rust is
byte for byte what it was, and so is the sidecar the page's gate also compares. A
deletion it does not keep is a `()` that means something to the compiler.

`UNIT_TAIL` is the registry's entry, gated `Identical`, and `tail_rewrite` its run. A file with
no candidate comes back unchanged without being built, so an error fixture with nothing to
delete is not refused for an edit it never proposed; one with a candidate that does not
build refuses, since there is no Rust to hold the deletions to. `tail_candidates`
lists the lines it may delete, the `()` lines that close a block first and then the
signatures whose whole type is `()`; `kept_deletions` tries them all at once, which is the
usual outcome, and one at a time only when that changes the Rust or the sidecar. `tail_built`
is the pair, and `sidecar` renders a text's sidecar as `voltaic sig` would, from the
in-tree Lattice.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate.migrate.transpile

pub UNIT_TAIL : Rewrite = Rewrite
  name: "unit_tail"
  ticket: 508
  reads: Reads.Syntax
  gate: GateShape.Identical
  admits: &[]
  run: tail_rewrite

tail_rewrite : &Path -> &str -> Result Rewritten Refusal
tail_rewrite path text = 'done
  lines : Vec (&str) = (text.split '\n').collect!
  found = tail_candidates $ lines.as_slice!
  | found.is_empty! = Ok (Rewritten text: text.to_string! renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
  | _               =
    Some was = tail_built path text else break 'done Err (Refusal
      line: None
      reason: "the file does not build, so no deletion can be held to its Rust".to_string!)
    kept = kept_deletions path lines.as_slice! found.as_slice! $ &was
    Ok (Rewritten
      text: without lines.as_slice! $ kept.as_slice!
      renames: Vec.new!
      dropped: Vec.new!
      manual: Vec.new!)

kept_deletions : &Path -> &[&str] -> &[usize] -> &(String, String) -> Vec usize
kept_deletions path lines found was =
  | tail_built path (&without lines found) == Some was.clone! = found.to_vec!
  | _                                                         =
    kept : Vec usize = Vec.new!
    it = found.iter!
    loop
      Some line = it.next! else break
      mut trial = kept.clone!
      trial.push (*line)
      | tail_built path (&without lines trial.as_slice!) == Some was.clone! =
        kept = trial
    kept

tail_built : &Path -> &str -> Option (String, String)
tail_built path text =
  | transpile path text is Ok emitted =
    rendered = sidecar text
    Some (emitted, rendered)
  | _                                 = None

sidecar : &str -> Option String
sidecar text =
  | voltaic_parser.parse_source_accepting_self text is Ok parsed =
    program = parsed
    crate.settle_members_at (&mut program) (Path.new "")
    found   = voltaic_lattice.walk_with (&program) (&crate.dependency_signatures (&program) (Path.new ""))
    outcome = voltaic_lattice.solve_with (&found.store) (&found.known)
    Some $ voltaic_lattice.render_sidecar $ &voltaic_lattice.of_report (&found) (&outcome)
  | _                                                            = None

without : &[&str] -> &[usize] -> String
without lines deleted =
  kept : Vec (&str) = ((lines.iter!.enumerate!.filter (pair -> not deleted.contains (&pair.0))).map (pair -> *pair.1)).collect!
  kept.join "\n"
```

`tail_candidates` reads lines, not the syntax tree, because what it proposes the compiler
then judges. A tail is a line that is `()` alone and is followed, past blank lines and
comments, by a shallower line or by the end of the file. A unit signature is
`name : ()` alone on its line at the left margin, which can only sit above an equation with no
parameters; a `pub` one is proposed too, and the gate keeps it, because deleting it would
make the function private and change the Rust. A member's signature, indented under its type,
is not proposed: the Rust it emits does not change without it, but its sidecar line goes.

```voltaic
tail_candidates : &[&str] -> Vec usize
tail_candidates lines =
  tails : Vec usize      = Vec.new!
  signatures : Vec usize = Vec.new!
  it = lines.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.1.trim! == "()" and closes_block lines pair.0 = tails.push pair.0
    | says_only_unit pair.1                              = signatures.push pair.0
  tails.extend signatures
  tails

closes_block : &[&str] -> usize -> bool
closes_block lines at = 'done
  depth  = tail_indent_of lines[at]
  mut it = lines.iter!.skip (at + 1)
  loop
    Some line = it.next! else break 'done true
    trimmed = line.trim!
    | trimmed.is_empty! or trimmed.starts_with "--" = ()
    | _                                             =
      break 'done tail_indent_of line < depth

tail_indent_of : &str -> usize
tail_indent_of line = line.len! - line.trim_start!.len!

says_only_unit : &str -> bool
says_only_unit line =
  | line.trim_end!.strip_suffix " : ()" is Some head =
    name =
      | head.strip_prefix "pub " is Some rest = rest
      | _                                     = head
    not name.is_empty! and name.chars!.all (c -> c.is_alphanumeric! or c == '_') and name.chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_')
  | _                                                = false
```
