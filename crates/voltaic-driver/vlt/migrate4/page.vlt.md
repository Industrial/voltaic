# The 4.0 migrator's framework

A 4.0 rewrite never sees Markdown. It is a function from a file's Voltaic text to the
rewritten text, and this page is everything around it: the interface every rewrite
exposes, the layer that maps its change back onto a literate page, the gate shapes a
rewrite proves itself with, and the run that applies a list of rewrites in order. The
design is [doc 142 §2](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#2-the-literate-migrator-505s-framework-batch-2-a>),
and the list itself is the registry, [`migrate4`](../migrate4.vlt.md).

```voltaic
import std.path.Path

import crate.hoisted.bounds_hoisted
import crate.literate.{code_blocks, is_literate, voltaic_text}
import crate.migrate4.{DEFAULT_PASS, OUTSIDE_THE_PASS}
import crate.migrate.{Gate, Side, alpha_identical, alpha_renamed, compare, item_set, named_difference, transpile, transpiled_admitting}
```

A `Rewrite` is one entry in the registry: its name, its ticket, what it reads, the gate
shape it declares and the function that does it. `run` returns the rewritten text with
the renames it made, which only the `AlphaIdentical` shape reads, and the names whose
sidecar lines it removes, `dropped`, or a `Refusal` naming a line and a reason, for a
construct the rewrite has no mechanical answer to. A rewrite that does what it can and
leaves the rest of a file for a person lists each site it left in `manual`, a `Refusal`
per site, and the run reports them without discarding the work it did (#710). `admits` lists
the codes of the refusals the gate ignores on the side before the rewrite: a rewrite that
removes a shape the compiler now refuses could not otherwise read the file it exists to
fix, and such a rule refuses without adding to the Rust.

`GateShape` is how a rewrite proves it changed nothing, one per rewrite, `Identical` unless
it says otherwise ([doc 142 §2.3](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#23-gate-shapes>)).
Every shape but `Tests` also requires the sidecar unchanged, read under the same shape, so
a renamed parameter is not a changed signature. A `NamedDifference` carries its
`Difference`: a name for the report and the predicate a differing pair of Rust lines must
pass. `Respelled` is `Identical` for a file that builds alone; for one that does not, a test
fixture whose harness supplies a sibling or a sidecar, it asks that both sides fail with the
same diagnostics (`unbuilt`), and compares no sidecar, which is what a purely lexical
respelling such as `dotted` can be held to there (#799).

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Reads
  = Syntax
  | Resolver
  | Lattice
  | Row

@derive Debug Clone Copy
pub data Difference
  pub name    &'static str
  pub accepts (&str -> &str -> bool)

@derive Debug Clone Copy
pub data GateShape
  = Identical
  | AlphaIdentical
  | NamedDifference Difference
  | ItemSet
  | BoundsHoisted
  | Tests
  | Respelled

@derive Debug Clone PartialEq Eq
pub data Refusal
  pub line   (Option usize)
  pub reason String

@derive Debug Clone PartialEq Eq Default
pub data Rewritten
  pub text    String
  pub renames (Vec (String, String))
  pub dropped (Vec String)
  pub manual  (Vec Refusal)

@derive Debug Clone Copy
pub data Rewrite
  pub name   &'static str
  pub ticket u32
  pub reads  Reads
  pub gate   GateShape
  pub admits &'static [voltaic_diag.Code]
  pub run    (&Path -> &str -> Result Rewritten Refusal)
```

A run over one file ends in an `Outcome`: the text with every rewrite that passed applied,
the names of the ones that changed it, when one refused, a `Stopped` naming it,
`ran`, the file's ledger after the run (below), and `manual`, each site a rewrite that
passed left for a hand edit, with the rewrite's name.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Stopped
  pub rewrite &'static str
  pub refusal Refusal

@derive Debug Clone PartialEq Eq
pub data Outcome
  pub text    String
  pub applied (Vec (&'static str))
  pub ran     (Vec (String, bool))
  pub stopped (Option Stopped)
  pub manual  (Vec (&'static str, Refusal))
```

`migrate_text` is the run ([doc 142 §2.4](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#24-one-run>)):
the rewrites in order and in memory, each gated against the text before it. At the first
refusal the text is the prefix that passed, since every prefix is itself a gated program,
and the outcome names the rewrite that refused. A file that is already migrated is
unchanged by every rewrite and gates against itself. `sidecar` renders the sidecar of a
Voltaic text; it is the caller's, so the gate reads the same sidecar `voltaic sig` writes.

The order is enforced, not only documented. A rewrite reads its input as 3.x, and one that
runs after a later rewrite has written 4.0 text can misread it and still pass its gate:
after `reassign` has respelled `x := n` as `x = n`, `shadow_rename` takes the assignment for
a 3.x shadow and renames it, which `AlphaIdentical` accepts because the side before is read
as 3.x too, and the function then returns its first value. No reading of the text can tell
the two apart, since the bytes are the 3.x shadow's, so the run keeps a record instead: the
**ledger**, each ranked rewrite that has passed on the file with whether it changed it.
`migrate_after` is the run over a file whose ledger is `history`, and `migrate_text` the run
over one with none. A rewrite already in the ledger is skipped, since it has done its work and
its input is now 4.0 text; a rewrite with a later one in the ledger that changed the file is
refused before it runs (`out_of_order`), naming both and the order to run them in. A rewrite
that changes the file drops the later ones that had changed nothing, which must run again on
the new text. `rank` is a rewrite's position in `DEFAULT_PASS`, with the inner-shadow half of
`shadow_rename` at its whole's; the probe and `continue` have none, are not recorded and are
never refused.

Every rewrite before `propagate_default` reads its file as 3.x read propagation, under
[Lattice's `PropagationReading`](../../../voltaic-lattice/vlt/prelude.vlt.md): a file
without `@!voltaic::propagate` meant no propagation, and its Rust is built that way
(`reading_for`). From `propagate_default` on, and on a file whose ledger holds it, the
reading is 4.0's, where every file propagates.

```voltaic
pub migrate_text : &Path -> &str -> &[Rewrite] -> fn (&Path -> &str -> Result String String) -> Outcome
migrate_text path page rewrites sidecar = migrate_after path page rewrites sidecar $ &[]

pub migrate_after : &Path -> &str -> &[Rewrite] -> fn (&Path -> &str -> Result String String) -> &[(String, bool)] -> Outcome
migrate_after path page rewrites sidecar history = 'done
  text = page.to_string!
  applied : Vec (&'static str) = Vec.new!
  ran : Vec (String, bool) = history.to_vec!
  manual : Vec (&'static str, Refusal) = Vec.new!
  it = rewrites.iter!
  loop
    Some rewrite = it.next! else break
    at = rank rewrite.name
    | at.is_some! and ran.iter!.any (held -> held.0 == rewrite.name) = ()
    | _                                                              =
      | out_of_order rewrite.name ran.as_slice! is Some refusal =
        break 'done Outcome
          text: text
          applied: applied
          ran: ran
          manual: manual
          stopped: Some (Stopped rewrite: rewrite.name refusal: refusal)
      _reading = reading_for rewrite.name $ ran.as_slice!
      stepped  = step path rewrite text sidecar
      | stepped is Err refusal =
        break 'done Outcome
          text: text
          applied: applied
          ran: ran
          manual: manual
          stopped: Some (Stopped rewrite: rewrite.name refusal: refusal)

      | &stepped is Ok next = manual.extend (next.1.iter!.map (site -> (rewrite.name, site.clone!)))
      | _                   = ()

      | stepped is Ok next and next.0 != text =
        applied.push rewrite.name
        text = next.0
        | at is Some upto =
          ran.retain (held -> held.1 or rank (&held.0) <= Some upto)
          ran.push (rewrite.name.to_string!, true)
      | at.is_some!                           = ran.push (rewrite.name.to_string!, false)
  Outcome text: text applied: applied ran: ran stopped: None manual: manual

reading_for : &str -> &[(String, bool)] -> Option voltaic_lattice.PropagationReading
reading_for name ran =
  | ran.iter!.any (held -> held.0 == "propagate_default") or (rank name).is_some_and (at -> Some at >= rank "propagate_default") = None
  | _                                                                                                                            = Some voltaic_lattice.PropagationReading.enter!

rank : &str -> Option usize
rank name =
  | name == "inner_shadow_rename" = Some 0
  | _                             = DEFAULT_PASS.iter!.position (rewrite -> rewrite.name == name)

out_of_order : &str -> &[(String, bool)] -> Option Refusal
out_of_order name ran =
  at    = rank name
  later = ran.iter!.find (held -> held.1 and (rank $ &held.0).is_some_and (upto -> upto > at))
  done  = &later.0
  Some (Refusal
    line: None
    reason: format "out of order: `{done}` has already rewritten this file, and `{name}` runs before it in doc 142 §3.1's order, so it would read `{done}`'s 4.0 text as 3.x: restore the file from before `{done}`, then run `{name}` and after it `{done}`, or run the default pass, which keeps the order")
```

The ledger of `f.vlt` is `f.vlt.migrate4` (`ledger_path`), written beside the file by
`voltaic migrate` with the file, one rewrite to a line with `changed` or `unchanged`.
`ledger_of` reads it, and a file with no ledger has run no rewrite; a line naming no state
counts as `changed`, the reading that refuses rather than skips.

```voltaic
pub ledger_path : &Path -> PathBuf
ledger_path path =
  mut name = path.as_os_str!.to_os_string!
  name.push ".migrate4"
  PathBuf.from name

pub ledger_of : &Path -> Vec (String, bool)
ledger_of path =
  | (std.fs.read_to_string $ ledger_path path) is Ok text = (text.lines!.filter_map ledger_line).collect!
  | _                                                     = Vec.new!

ledger_line : &str -> Option (String, bool)
ledger_line line =
  words = line.split_whitespace!
  name  = words.next!
  | name.starts_with '#' = None
  | _                    = Some (name.to_string!, words.next! != Some "unchanged")

pub write_ledger : &Path -> &[(String, bool)] -> Result () String
write_ledger path ran =
  target = ledger_path path
  out    = String.from "# voltaic migrate: the 4.0 rewrites that have run on this file, in order; it keeps a rerun from applying them out of order\n"
  it = ran.iter!
  loop
    Some held = it.next! else break
    name = &held.0
    word =
      | held.1 = "changed"
      | _      = "unchanged"
    out.push_str (&format "{name} {word}\n")
  (std.fs.write (&target) out).map_err (e -> format "error: cannot write {(.display target)}: {e}")
```

`step` is one gated rewrite, in [doc 142 §4.1](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#41-per-file-in-this-order>)'s
order: the rewrite runs on the file's Voltaic text, its change is laid out as the formatter
would (`canonical`, below; when that text fails a gate, the rewrite's own text is
gated instead, so laying out can make a migration canonical but never refuse one), it is
spliced into the page (`gated`)
with the prose gate, the generated Rust is compared under the rewrite's shape, the sidecar
under the same shape, and the result must be a formatter fixpoint. A refusal from any of
them leaves the text as it was before this rewrite. A rewrite that moves items, the
`ItemSet` shape's `headers`, is refused as manual when the move would cross a block's edge
(`moved_across`): an instance on one page is often several blocks below its type, with the
prose that explains it between them, and moving it would leave that prose behind. The
sites a rewrite leaves for a hand edit name lines of its own text, so when the formatter's
layout is taken they are moved to the lines they hold in it (`relined`).

```voltaic
pub step : &Path -> &Rewrite -> &str -> fn (&Path -> &str -> Result String String) -> Result (String, Vec Refusal) Refusal
step path rewrite page sidecar =
  before = voltaic_text path $ page.to_string!
  done   = ((rewrite.run) path (&before))?
  | done.text == before = Ok (page.to_string!, done.manual)
  | _                   =
    laid = canonical (&before) $ &done.text
    | laid != done.text and gated path rewrite page (&before) (&done) laid sidecar is Ok migrated = Ok (migrated, relined (&done.text) (&laid) done.manual)
    | _                                                                                           =
      migrated = gated path rewrite page (&before) (&done) (&done.text) sidecar
      Ok (migrated, done.manual)

relined : &str -> &str -> Vec Refusal -> Vec Refusal
relined was now sites =
  old : Vec (&str) = (was.split '\n').collect!
  new : Vec (&str) = (now.split '\n').collect!
  changes          = hunks old.as_slice! $ new.as_slice!
  (sites.into_iter!.map (site -> Refusal line: (site.line.map (line -> moved_line changes.as_slice! line)) reason: site.reason)).collect!

moved_line : &[Hunk] -> usize -> usize
moved_line changes line = 'done
  at     = line - 1
  grown  = 0
  shrunk = 0
  it = changes.iter!
  loop
    Some hunk = it.next! else break
    | hunk.start > at =
      break
    | hunk.end > at   =
      break 'done hunk.start + grown - shrunk + 1
    grown += hunk.lines.len!
    shrunk += hunk.end - hunk.start
  at + grown - shrunk + 1

gated : &Path -> &Rewrite -> &str -> &str -> &Rewritten -> &str -> fn (&Path -> &str -> Result String String) -> Result String Refusal
gated path rewrite page before done text sidecar =
  onto     = ~(spliced path page before text).map_err (refusal -> moved_across rewrite.gate refusal)
  migrated = onto?
  after    = voltaic_text path $ migrated.clone!
  renames  = done.renames.as_slice!
  verdict  = shaped rewrite.gate rewrite.admits renames path before $ &after
  | not verdict.passed! = Err $ whole_file $ verdict.explain!
  | _                   =
    (sidecar_kept rewrite.gate rewrite.admits done path before (&after) sidecar)?
    | not (fixpoint $ &after) = Err $ whole_file $ String.from "the rewritten source is not a formatter fixpoint: formatting it twice gives two texts"
    | _                       = Ok migrated

moved_across : GateShape -> Refusal -> Refusal
moved_across shape refusal =
  | shape is GateShape.ItemSet and refusal.reason.contains "ProseTouched" =
    Refusal
      line: refusal.line
      reason: String.from "manual: an item would move out of its code block, across the page's prose, which no rewrite edits: move the block under its type by hand"
  | _                                                                     = refusal

whole_file : String -> Refusal
whole_file reason = Refusal line: None reason: reason
```

`shaped` gates a pair of Voltaic texts by a shape, building both with the in-tree
compiler, which reads both spellings while the window is open
([doc 142 §2.4](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#24-one-run>)).
The original side is read with the rewrite's `admits` ignored.
`Tests` has no per-file comparison and asks only that the rewritten text still builds.
`ItemSet` is `Identical` too, by `in_order`: moving an instance under its type must leave
the Rust byte for byte as it was, because a crate's crossing commit regenerates its Rust
with no diff ([doc 142 §4.2](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>)).
What the shape adds is the name of the one difference the 4.0 surface cannot undo: when the
two sides hold the same items in another order, the file is refused as manual, `keeps the
impl order`, rather than with the first line that differs
([#698](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#64-manual-work-the-designs-already-know-about>)).
`shaped_rust` is the comparison alone, over two Rust texts, and `sidecar_kept` compares
the sidecars the same way. A sidecar is not Rust and has no blocks, so a renaming
rewrite's sidecar is gated by `alpha_renamed`, the alignment without the search for a missed
use: in `f : T -> U ! mut each @ it shared` the receiver `it` is not the local `it` was.
The side before is read under the same `admits`, so a rewrite that admits the 3.x shadow
`VLT1003` has its sidecar built with every `=` binding too. A line of the side before that
is absent after is forgiven when it is the entry of a name the rewrite says it `dropped`
(`without_dropped`): `hatch` moves a `static` or an `unsafe fn` into a `rust` block, whose
Rust is the same but whose items no sidecar lists. The interface file's facts count as
the name's entries too (`names_in_fact`): an `instance` line naming it, its `macro` line
and its `hash` line ([`docs/INTERFACE.md`](<../../../../docs/INTERFACE.md>)). The one row
forgiven the other way, present after and absent before, is a field of such a name
(`without_gained`): `newtype` turns an `errors` block into a `data`, whose variants publish
their fields where the block's did not. The `ItemSet` shape compares the
sidecars as sets of lines (`in_line_order`), since moving an instance under its type moves
its entries too. An unsolved inference variable is printed `?N`, numbered in the order the
solver met it, so an edit above a signature renumbers it without changing it: both sides
are compared with each line's variables renumbered by first appearance (`holes_renamed`,
#793).

```voltaic
pub shaped : GateShape -> &[voltaic_diag.Code] -> &[(String, String)] -> &Path -> &str -> &str -> Gate
shaped shape admits renames path original migrated =
  | shape is GateShape.Tests = built path migrated
  | _                        =
    both = transpiled_admitting admits path original migrated
    | both is Ok pair     = shaped_rust shape renames (&pair.0) $ &pair.1
    | both is Err verdict =
      | shape is GateShape.Respelled and unbuilt path original migrated = Gate.Identical
      | _                                                               = verdict

unbuilt : &Path -> &str -> &str -> bool
unbuilt path original migrated =
  | transpile path original is Err was =
    | transpile path migrated is Err now = was.len! == now.len! and (was.iter!.zip now.iter!).all (pair -> pair.0.code == pair.1.code and pair.0.message.replace "::" "." == pair.1.message.replace "::" ".")
    | _                                  = false
  | _                                  = false

built : &Path -> &str -> Gate
built path migrated =
  | transpile path migrated is Err problems = Gate.Unreadable side: Side.Migrated problems: problems
  | transpile path migrated is Ok _         = Gate.Identical

pub shaped_rust : GateShape -> &[(String, String)] -> &str -> &str -> Gate
shaped_rust shape renames before after =
  | shape is GateShape.Identical             = compare before after
  | shape is GateShape.Respelled             = compare before after
  | shape is GateShape.AlphaIdentical        = alpha_identical renames before after
  | shape is GateShape.NamedDifference named = named_difference named.accepts before after
  | shape is GateShape.ItemSet               = in_order before after
  | shape is GateShape.BoundsHoisted         = bounds_hoisted before after
  | shape is GateShape.Tests                 = Gate.Identical

in_order : &str -> &str -> Gate
in_order before after =
  strict = compare before after
  | strict.passed! or not (item_set before after).passed! = strict
  | _                                                     = Gate.Refused
    reason: String.from "manual: keeps the impl order: under their type these blocks emit the same items in another order, and a crate's crossing needs its Rust byte for byte, so the `instance` headers stay where they are"

sidecar_kept : GateShape -> &[voltaic_diag.Code] -> &Rewritten -> &Path -> &str -> &str -> fn (&Path -> &str -> Result String String) -> Result () Refusal
sidecar_kept shape admits done path before after sidecar =
  | shape is GateShape.Tests                                         = Ok ()
  | shape is GateShape.Respelled and (transpile path before).is_err! = Ok ()
  | _                                                                =
    reading =
      | admits.contains (&voltaic_diag.Code.ShadowedBinding) = Some $ crate.scope.ShadowReading.enter!
      | _                                                    = None
    was = (sidecar path before).map_err whole_file
    drop reading
    written  = (sidecar path after).map_err whole_file
    kept     = holes_renamed $ &without_dropped (&was) (&written) done.dropped.as_slice!
    now      = holes_renamed $ &without_gained (&written) (&was) done.dropped.as_slice!
    kept_set = in_line_order $ kept
    now_set  = in_line_order $ &now
    verdict =
      | shape is GateShape.AlphaIdentical             = alpha_renamed done.renames.as_slice! kept $ &now
      | shape is GateShape.ItemSet                    = compare (&kept_set) $ now_set
      | shape is GateShape.NamedDifference difference = named_difference difference.accepts kept $ &now
      | _                                             = compare kept $ &now
    | verdict.passed! = Ok ()
    | _               =
      explained = verdict.explain!
      Err $ whole_file $ format "the inferred signature changes, so the sidecar would: {explained}"

without_dropped : &str -> &str -> &[String] -> String
without_dropped was now dropped =
  | dropped.is_empty! = was.to_string!
  | _                 =
    kept : Vec (&str) = Vec.new!
    it = was.lines!
    loop
      Some line = it.next! else break
      named = dropped.iter!.any (name -> line.starts_with (&format "{name} :") or line.starts_with (&format "{name}.") or line.contains (&format ".{name} ") or names_in_fact line name)
      | not named or now.lines!.any (other -> other == line) = kept.push line
    out = kept.join "\n"
    | was.ends_with '\n' = out.push '\n'
    out

without_gained : &str -> &str -> &[String] -> String
without_gained now was dropped =
  | dropped.is_empty! = now.to_string!
  | _                 =
    kept : Vec (&str) = Vec.new!
    it = now.lines!
    loop
      Some line = it.next! else break
      field = line.ends_with " field" and dropped.iter!.any (name -> line.starts_with (&format "{name}."))
      | not field or was.lines!.any (other -> other == line) = kept.push line
    out = kept.join "\n"
    | now.ends_with '\n' = out.push '\n'
    out

names_in_fact : &str -> &str -> bool
names_in_fact line name =
  | line == format "{name} macro" = true
  | line.starts_with "instance "  = (line.split ' ').any (word -> word == name)
  | line.starts_with "hash "      = line.ends_with (&format " {name}") or line.contains (&format " {name}::")
  | _                             = false

holes_renamed : &str -> String
holes_renamed text =
  lines : Vec String = ((text.split '\n').map holes_in_line).collect!
  lines.join "\n"

holes_in_line : &str -> String
holes_in_line line =
  seen : Vec String = Vec.new!
  out = String.new!
  digits = String.new!
  hole = false
  it = line.chars!
  loop
    Some c = it.next! else break
    | hole and c.is_ascii_digit! = digits.push c
    | _                          =
      | hole = out.push_str (&hole_number (&mut seen) (&digits))
      digits.clear!
      hole = c == '?'
      out.push c
  | hole = out.push_str (&hole_number (&mut seen) (&digits))
  out

hole_number : &mut Vec String -> &str -> String
hole_number seen digits =
  | digits.is_empty!                                        = String.new!
  | seen.iter!.position (held -> held == digits) is Some at = at.to_string!
  | _                                                       =
    seen.push digits.to_string!
    (seen.len! - 1).to_string!

in_line_order : &str -> String
in_line_order text =
  lines : Vec (&str) = text.lines!.collect!
  lines.sort!
  lines.join "\n"

pub fixpoint : &str -> bool
fixpoint text =
  | voltaic_parser.parse_source_accepting_self text is Ok program =
    once = voltaic_fmt.format (&program) text
    | (voltaic_parser.parse_source_accepting_self $ &once) is Ok again = voltaic_fmt.format (&again) (&once) == once
    | _                                                                = false
  | _                                                             = false
```

`built_both` is what a rewrite that tries its edits one at a time holds each trial to: the
Rust the text builds to and the sidecar it publishes, rendered as `voltaic sig --emit`
renders it. Rust alone is not enough, because the page's gate then compares the sidecar and
refuses the whole file for an edit that kept the Rust and moved a signature. The walk reads
the program `infer_async` has marked, and each row carries the function's emitted colour
([`coloured_rows`](../annotate.vlt.md)), as `voltaic sig` does, so `@async` above a
signature publishes the `async` the written marker did (#520).

```voltaic
pub(crate) built_both : &Path -> &str -> Option (String, String)
built_both path text =
  | transpile path text is Ok emitted =
    | voltaic_parser.parse_source_accepting_self text is Ok parsed =
      program = parsed
      crate.settle_members_at (&mut program) (Path.new "")
      crate.awaited.infer_async $ &mut program
      found    = voltaic_lattice.walk_with (&program) (&crate.dependency_signatures (&program) (Path.new ""))
      outcome  = voltaic_lattice.solve_with (&found.store) (&found.known)
      coloured = crate.annotate.coloured_rows (&program) found
      Some (emitted, voltaic_lattice.render_sidecar $ &voltaic_lattice.of_report (&coloured) (&outcome))
    | _                                                            = None
  | _                                 = None
```

`canonical` lays the rewrite's change out as the formatter would. The rewrites write text,
not trees, so an alignment column, a one-expression body or a blank line can be left as
no `voltaic fmt` would leave it, and doc 142 §4.1 asks that the migrated file be the
formatter's. Only the formatter's hunks that lie wholly inside a run of non-blank lines the
rewrite changed, and touch no comment line, are taken (`changed_runs`, `reaches`): a file
the formatter would change elsewhere keeps that elsewhere as it was, since no rewrite is the
place to reformat a file, and a page's prose, which is comment lines in its translation, and
its fences, which are blank lines there, are never the formatter's to move. A blank line the
formatter would add or remove is therefore left as the rewrite wrote it.

Some of the formatter's hunks only make sense together: flattening a `| _ =` row's nested ladder
adds the flattened rows in one hunk and removes the nested ones in another, and taking the
first without the second leaves a dead copy of a row that still builds and still passes a
`Tests` gate (#710). So the text with only some hunks taken is kept only when it formats to
the same text as the rewrite's own does, which is to say it is the same program; otherwise
the rewrite's text is gated as it is.

```voltaic
pub canonical : &str -> &str -> String
canonical before after =
  | voltaic_parser.parse_source_accepting_self after is Ok program =
    shaped = voltaic_fmt.format (&program) after
    | shaped.as_str! == after = shaped
    | _                       =
      was : Vec (&str) = (before.split '\n').collect!
      now : Vec (&str) = (after.split '\n').collect!
      fit : Vec (&str) = (shaped.split '\n').collect!
      near = changed_runs was.as_slice! $ now.as_slice!
      out : Vec String = Vec.new!
      at = 0
      it = (hunks now.as_slice! $ fit.as_slice!).into_iter!
      loop
        Some hunk = it.next! else break
        | not (reaches near.as_slice! now.as_slice! $ &hunk) = ()
        | _                                                  =
          out.extend (now[at..hunk.start].iter!.map (line -> line.to_string!))
          out.extend hunk.lines
          at = hunk.end
      out.extend (now[at..now.len!].iter!.map (line -> line.to_string!))
      laid = out.join "\n"
      | voltaic_parser.parse_source_accepting_self (&laid) is Ok again =
        | voltaic_fmt.format (&again) (&laid) != shaped = after.to_string!
        | _                                             = laid
      | _                                                              = after.to_string!
  | _                                                              = after.to_string!

changed_runs : &[&str] -> &[&str] -> Vec bool
changed_runs was now =
  changed : Vec bool = (now.iter!.map (_ -> false)).collect!
  grown = 0
  shrunk = 0
  it = (hunks was now).into_iter!
  loop
    Some hunk = it.next! else break
    start = hunk.start + grown - shrunk
    end   = start + hunk.lines.len!
    from =
      | end == start = start.saturating_sub 1
      | _            = start
    upto =
      | end == start = (end + 1).min now.len!
      | _            = end
    at = from
    loop
      | at >= upto =
        break
      changed[at] = true
      at += 1
    grown += hunk.lines.len!
    shrunk += hunk.end - hunk.start
  near : Vec bool = (now.iter!.map (_ -> false)).collect!
  start           = 0
  loop
    | start >= now.len!          =
      break
    | now[start].trim!.is_empty! =
      start += 1
      ()
    | _                          =
      end = start
      loop
        | end >= now.len! or now[end].trim!.is_empty! =
          break
        end += 1
      | (start..end).any (at -> changed[at]) =
        at = start
        loop
          | at >= end =
            break
          near[at] = true
          at += 1
      start = end
  near

reaches : &[bool] -> &[&str] -> &Hunk -> bool
reaches near now hunk =
  | hunk.lines.iter!.any (line -> line.trim_start!.starts_with "--") or now[hunk.start..hunk.end].iter!.any (line -> line.trim_start!.starts_with "--") = false
  | hunk.end == hunk.start                                                                                                                              = hunk.start > 0 and hunk.start < near.len! and near[hunk.start - 1] and near[hunk.start]
  | _                                                                                                                                                   = (hunk.start..hunk.end).all (at -> near[at])
```

`spliced` is the page layer ([doc 142 §2.2](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#22-the-page-layer>)).
A line diff of the Voltaic text before and after gives hunks, and every hunk must lie
inside one code block of the page. That works because the translation keeps every code
line at its line index, so a block's range is valid in the page and in its translation
alike. A hunk that touches prose, a fence or two blocks refuses the file, which is how a
rewrite that edits a doc comment is caught: the comment is a prose line of the page. A
pure insertion belongs to the block whose line it follows, or to the block whose opening
fence it follows. The hunks are copied into the page in order, and the page's prose, the
lines outside its blocks, must then be byte-identical. A plain `.vlt` is one block from
its first line to its last, so it takes the same path with no prose at all.

```voltaic
pub spliced : &Path -> &str -> &str -> &str -> Result String Refusal
spliced path page before after = 'done
  was : Vec (&str)   = (before.split '\n').collect!
  now : Vec (&str)   = (after.split '\n').collect!
  lines : Vec (&str) = (page.split '\n').collect!
  | lines.len! != was.len! = Err $ whole_file $ String.from "the page's translation does not keep its lines, so a change cannot be mapped back onto it"
  | _                      =
    blocks = blocks_of path page
    found = hunks was.as_slice! $ now.as_slice!
    out : Vec String = Vec.new!
    at = 0
    it = found.iter!
    loop
      Some hunk = it.next! else break
      | not inside_one blocks.as_slice! hunk or lines[hunk.start..hunk.end] != was[hunk.start..hunk.end] =
        break 'done Err $ prose_touched $ hunk.start + 1
      out.extend (lines[at..hunk.start].iter!.map (line -> line.to_string!))
      out.extend (hunk.lines.iter!.cloned!)
      at = hunk.end
    out.extend (lines[at..lines.len!].iter!.map (line -> line.to_string!))
    result = out.join "\n"
    kept   = prose_of path page
    moved  = prose_of path $ &result
    | kept != moved =
      first = (kept.iter!.zip moved.iter!).position (pair -> pair.0 != pair.1)
      Err $ prose_touched $ first.unwrap_or (kept.len!.min moved.len!) + 1
    | _             = Ok result

prose_touched : usize -> Refusal
prose_touched line = Refusal
  line: Some line
  reason: String.from "the rewrite changed a line outside a code block (ProseTouched), so the page is left as it was"

blocks_of : &Path -> &str -> Vec (usize, usize)
blocks_of path page =
  | is_literate path = code_blocks page
  | _                = [(0, (page.split '\n').count!)].to_vec!

inside_one : &[(usize, usize)] -> &Hunk -> bool
inside_one blocks hunk =
  | hunk.start == hunk.end = blocks.iter!.any (block -> block.0 <= hunk.start and hunk.start <= block.1)
  | _                      = blocks.iter!.any (block -> block.0 <= hunk.start and hunk.end <= block.1)

pub prose_of : &Path -> &str -> Vec String
prose_of path page =
  blocks           = blocks_of path page
  out : Vec String = Vec.new!
  it = (page.split '\n').enumerate!
  loop
    Some pair = it.next! else break
    | not blocks.iter!.any (block -> block.0 <= pair.0 and pair.0 < block.1) = out.push pair.1.to_string!
  out
```

A `Hunk` replaces the lines `start..end` of the text before with `lines`. `hunks` trims
the common head and tail and diffs what is left by its longest common subsequence, filled
from the end so the walk from the start can read it; `hunk_of` closes one hunk.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Hunk
  pub start usize
  pub end   usize
  pub lines (Vec String)

pub hunks : &[&str] -> &[&str] -> Vec Hunk
hunks was now =
  head = 0
  loop
    | head >= was.len! or head >= now.len! or was[head] != now[head] =
      break
    head += 1
  tail = 0
  loop
    | tail >= was.len! - head or tail >= now.len! - head or was[was.len! - 1 - tail] != now[now.len! - 1 - tail] =
      break
    tail += 1
  middle (&was[head..was.len! - tail]) (&now[head..now.len! - tail]) head

middle : &[&str] -> &[&str] -> usize -> Vec Hunk
middle was now offset =
  n = was.len!
  m = now.len!
  width = m + 1
  cells = (n + 1) * width
  table : Vec usize = (std.iter.repeat_n 0 cells).collect!
  i = n
  loop
    | i == 0 =
      break
    i -= 1
    j = m
    loop
      | j == 0 =
        break
      j -= 1
      value =
        | was[i] == now[j] = 1 + table[(i + 1) * width + j + 1]
        | _                = table[(i + 1) * width + j].max table[i * width + j + 1]
      table[i * width + j] = value
  out : Vec Hunk = Vec.new!
  open : Option (usize, usize) = None
  a = 0
  b = 0
  loop
    | a < n and b < m and was[a] == now[b] =
      | open is Some from = out.push (hunk_of offset from a now b)
      open = None
      a += 1
      b += 1
      ()
    | _                                    =
      | a == n and b == m =
        | open is Some from = out.push (hunk_of offset from a now b)
        break

      | open.is_none! =
        open = Some (a, b)
      deleting = b == m or a < n and table[(a + 1) * width + b] >= table[a * width + b + 1]
      | deleting = a += 1
      | _        = b += 1
  out

hunk_of : usize -> (usize, usize) -> usize -> &[&str] -> usize -> Hunk
hunk_of offset from a now b = Hunk
  start: offset + from.0
  end: offset + a
  lines: (now[from.1..b].iter!.map (line -> line.to_string!)).collect!
```

`selected` is the slice of the registry a run applies: the whole default pass, the one
rewrite `--only` names, which may be one outside the pass, or the default pass up to and
including the one `--until` names.

```voltaic
pub selected : Option (&str) -> Option (&str) -> Result (Vec Rewrite) String
selected only upto =
  everything : Vec Rewrite = (DEFAULT_PASS.iter!.chain OUTSIDE_THE_PASS.iter!).copied!.collect!
  | only is Some name =
    | everything.iter!.find (rewrite -> rewrite.name == name) is Some found = Ok $ [*found].to_vec!
    | _                                                                     = Err $ unknown_rewrite everything.as_slice! name
  | _                 =
    | upto is Some name =
      | DEFAULT_PASS.iter!.position (rewrite -> rewrite.name == name) is Some at = Ok $ DEFAULT_PASS[0..at + 1].to_vec!
      | _                                                                        = Err $ unknown_rewrite DEFAULT_PASS name
    | _                 = Ok $ DEFAULT_PASS.to_vec!

unknown_rewrite : &[Rewrite] -> &str -> String
unknown_rewrite among name =
  names : Vec (&str) = (among.iter!.map (rewrite -> rewrite.name)).collect!
  listed =
    | names.is_empty! = String.from "none"
    | _               = names.join ", "
  format "error: no 4.0 rewrite is named `{name}`; the ones it can name are: {listed}"

test "a diff finds a replaced, a removed and an added line"
  was   = ["a", "b", "c", "d"]
  now   = ["a", "B", "c", "x", "d", "e"]
  found = hunks (&was) $ &now
  assert_eq found.len! 3
  assert_eq (found[0].start, found[0].end) (1, 2)
  assert_eq found[0].lines (["B".to_string!].to_vec!)
  assert_eq (found[1].start, found[1].end) (3, 3)
  assert_eq (found[2].start, found[2].end) (4, 4)
  gone = hunks (&was) $ &["a", "d"]
  assert_eq gone ([Hunk start: 1 end: 3 lines: Vec.new!].to_vec!)

test "an insertion right after a block's opening fence belongs to that block"
  blocks = [(2, 4)]
  assert $ inside_one (&blocks) $ &Hunk start: 2 end: 2 lines: Vec.new!
  assert $ inside_one (&blocks) $ &Hunk start: 4 end: 4 lines: Vec.new!
  assert $ not inside_one (&blocks) (&Hunk start: 1 end: 1 lines: Vec.new!)
  assert $ not inside_one (&blocks) (&Hunk start: 3 end: 5 lines: Vec.new!)

test "the slices a run can apply"
  assert $ (selected None None).is_ok!
  assert_eq ((selected (Some "probe_rename") None).expect "the probe is registered").len! 1
  assert (selected (Some "no_such_rewrite") None).is_err!
  assert (selected None $ Some "probe_rename").is_err!

test "a sidecar's inference variables are compared up to their numbers"
  assert_eq (holes_renamed "scale : ?72 -> T -> Self\nfirst : ?9 -> ?72 -> ?9") (holes_renamed "scale : ?68 -> T -> Self\nfirst : ?3 -> ?4 -> ?3")
  assert $ holes_renamed "f : ?1 -> ?1" != holes_renamed "f : ?1 -> ?2"
  assert_eq (holes_renamed "ok ? x") "ok ? x"
```
