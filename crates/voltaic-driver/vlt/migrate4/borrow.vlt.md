# Deleting a `&` inference supplies

[#514](<../../../../docs/140 - 141 - What Is Implicit.md#64-the-migrator>) borrows an
argument written bare from the callee's parameter type, so a `&x` or `&mut x` written at a
call where the inference would write the same can go, with the parentheses it leaves
redundant: `head (&ys)` becomes `head ys`. The inference marks each such argument
([`written_borrows`](../borrow.vlt.md#what-the-migrator-may-delete)), so the rewrite deletes
exactly those and the page's gate proves the Rust unchanged. A `&` before a generic or
unknown parameter stays written and is legal 4.0: `std::fs::read_to_string (&path)` keeps
its `&`, because the parameter is `P: AsRef<Path>`.

Doc 141 §6.4 names nothing manual here: a `&` the rewrite cannot prove the inference
supplies **stays written**, and the file is migrated without it. Four rules keep a doubtful
`&`, the first three found by the dry run of #688, where `borrow` refused 115 files whole
for one such `&` each:

- **Calls spelled alike are deleted alike** (`consistent`). Two guards whose subjects are
  the same text, `| gated p (&found) is Ok _ =` and `| gated p (&found) is Err why =`, are
  one `match` in the Rust, and the parser keeps the subject once, so the second spelling is
  in no call the inference lists. A deletion in the first alone makes two subjects, and the
  Rust a chain of `if let`s. So a call's deletions, taken relative to the call, must be the
  same in every call of the same text, and every place the text is written in code must be
  a call the inference read, or none of them is made. A comment, which is also where a
  page's prose sits in its translation, is not code (`in_code`). A call whose span the text
  does not hold, as in a template an `import` copies in from another file, is left alone
  (`genuine`).
- **A deletion must survive the others** (`unborrowed`). Deleting one `&` can unsettle the
  type of another argument: `head = armed_text $ &marks` loses its `&`, and `head`, the
  result of a function whose signature is inferred, is no longer settled when `same path
  (&head) (&was)` is read. So the text with the deletions made is inferred again, and each
  deleted argument must be one the inference now borrows, the same way; the ones it does
  not borrow get their `&` back, and the check is repeated until nothing changes. The list
  only shrinks, so it ends. The same inference also judges every definition again
  (`judged_differently`): a deletion inside one whose judged type moved goes back, since the
  sidecar publishes that type (`parser/juxtapose` lost its `String` result to `_`), with the
  numbers of unsolved holes left out (`unnumbered`), since a second solve numbers them anew; when
  a type moved with no deletion inside it, every `&` goes back. A deletion can also
  unsettle an argument that was never written with a `&`: `generated = resolve $ &file`
  loses its `&`, `file` is a value propagation settles only after the first solve, so the
  call waits and `generated` is a hole when `shown generated` is read, and the borrow the
  inference wrote there is gone (#505, `cli/cargo_check_command` and `migrate4/page`). So
  every argument the inference lent before the deletions must be lent after them, at the
  place it has moved to (`unlent`), or the deletions inside the definition that holds it go
  back, as for a moved type.
- **An unsigned definition keeps its `&`s**, because they are evidence for the signature
  Lattice infers (`in_signed`, on the inference's page).
- **A `&` only the standard library's signatures prove stays written** (`without_std`).
  `bootstrap.sh` has no `target/voltaic/sigs`, so an argument whose type comes only from a
  std call, such as a `Vec::new ()` passed `&mut`, would lose its borrow on a clean clone,
  and the gate, which builds with whatever the directory holds, cannot see it. So the
  inference is asked again under [`StdHidden`](../dependency.vlt.md), as
  [`mutable`](mutable.vlt.md) does for `mut` (#697), and a call keeps only the deletions
  both answers make (`shared_with`); the re-inference after the deletions is checked both
  ways too (`unborrowed_without_std`). Batch 7 A met 16 such sites (#703).

`BORROW` is the registry's entry, gated `Identical`, and `borrow_rewrite` its run;
`WithoutStd` is what the inference answers with `std` hidden.
`bare_arguments` replaces each written borrow by its operand's text, from the last to the
first, skipping one that lies inside another already replaced, and `placed` says where each
replaced operand now sits; `removed_before` is how far the deletions moved a later argument,
and `enclosing` the definition that holds one. The result is reformatted as
[`mutable`](mutable.vlt.md) does.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub BORROW : Rewrite = Rewrite
  name: "borrow"
  ticket: 514
  reads: Reads.Lattice
  gate: GateShape.Identical
  admits: &[]
  run: borrow_rewrite

borrow_rewrite : &Path -> &str -> Result Rewritten Refusal
borrow_rewrite path text = 'done
  Some inferred = crate.borrow.inferring path text else break 'done Err (Refusal
    line: None
    reason: "the file does not parse, so no `&` can be held to an inference".to_string!)
  program = inferred.0
  calls   = crate.borrow.written_borrows (&mut program) path $ &inferred.1
  lent    = crate.borrow.lent_spans (&mut program) path $ &inferred.1
  | without_std path text is Some plain =
    found = consistent text $ (shared_with calls $ plain.sites.as_slice!).as_slice!
    loop
      | found.is_empty! =
        break 'done Ok (Rewritten text: text.to_string! renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
      bare = bare_arguments text $ found.as_slice!
      kept = unborrowed path text (&bare) (&inferred.1) lent.as_slice! $ found.as_slice!
      kept.extend (unborrowed_without_std path text (&bare) (&plain.query) plain.lent.as_slice! $ found.as_slice!)
      | kept.is_empty! =
        break 'done Ok (Rewritten
          text: crate.migrate4.mutable.formatted text bare
          renames: Vec.new!
          dropped: Vec.new!
          manual: Vec.new!)
      found.retain (site -> not kept.contains site)
  | _                                   = Ok (Rewritten text: text.to_string! renames: Vec.new! dropped: Vec.new! manual: Vec.new!)

data WithoutStd
  sites (Vec (voltaic_ast.Span, voltaic_ast.Span))
  query voltaic_lattice.Query
  lent  (Vec (voltaic_ast.Span, bool))

without_std : &Path -> &str -> Option WithoutStd
without_std path text =
  _hidden  = crate.dependency.StdHidden.enter!
  inferred = crate.borrow.inferring path text
  program  = inferred.0
  calls    = crate.borrow.written_borrows (&mut program) path $ &inferred.1
  lent     = crate.borrow.lent_spans (&mut program) path $ &inferred.1
  sites    = Vec.new!
  it = calls.into_iter!
  loop
    Some call = it.next! else break
    sites.extend call.1
  Some (WithoutStd sites: sites query: inferred.1 lent: lent)

shared_with : Vec (voltaic_ast.Span, Vec (voltaic_ast.Span, voltaic_ast.Span)) -> &[(voltaic_ast.Span, voltaic_ast.Span)] -> Vec (voltaic_ast.Span, Vec (voltaic_ast.Span, voltaic_ast.Span))
shared_with calls plain =
  out = Vec.new!
  it = calls.into_iter!
  loop
    Some call = it.next! else break
    sites : Vec (voltaic_ast.Span, voltaic_ast.Span) = (call.1.into_iter!.filter (site -> plain.contains site)).collect!
    out.push (call.0, sites)
  out

unborrowed_without_std : &Path -> &str -> &str -> &voltaic_lattice.Query -> &[(voltaic_ast.Span, bool)] -> &[(voltaic_ast.Span, voltaic_ast.Span)] -> Vec (voltaic_ast.Span, voltaic_ast.Span)
unborrowed_without_std path text bare before was found =
  _hidden = crate.dependency.StdHidden.enter!
  unborrowed path text bare before was found

consistent : &str -> &[(voltaic_ast.Span, Vec (voltaic_ast.Span, voltaic_ast.Span))] -> Vec (voltaic_ast.Span, voltaic_ast.Span)
consistent text calls =
  found = Vec.new!
  it = calls.iter!
  loop
    Some call = it.next! else break
    | text.get (call.0.0..call.0.1) is Some spelled =
      mine    = relative call
      alike   = (calls.iter!.filter (other -> text.get (other.0.0..other.0.1) == Some spelled)).count!
      written = ((text.match_indices spelled).filter (found -> in_code text found.0)).count!
      | written == alike and call.1.iter!.all (site -> genuine text site) and calls.iter!.all (other -> text.get (other.0.0..other.0.1) != Some spelled or relative other == mine) = found.extend (call.1.iter!.copied!)
  found.sort!
  found.dedup!
  found

genuine : &str -> &(voltaic_ast.Span, voltaic_ast.Span) -> bool
genuine text site =
  | text.get (site.0.0..site.0.1) is Some written and text.get (site.0.0..site.1.0) is Some head = (written.starts_with '&' or written.starts_with '(') and head.contains '&'
  | _                                                                                            = false

in_code : &str -> usize -> bool
in_code text at =
  start = (text[0..at].rfind '\n').map_or 0 (n -> n + 1)
  not (text[start..at].trim_start!.starts_with "--")

relative : &(voltaic_ast.Span, Vec (voltaic_ast.Span, voltaic_ast.Span)) -> Vec (usize, usize, usize, usize)
relative call =
  at = call.0.0
  out : Vec (usize, usize, usize, usize) = (call.1.iter!.map (site -> (site.0.0 - at, site.0.1 - at, site.1.0 - at, site.1.1 - at))).collect!
  out.sort!
  out

unborrowed : &Path -> &str -> &str -> &voltaic_lattice.Query -> &[(voltaic_ast.Span, bool)] -> &[(voltaic_ast.Span, voltaic_ast.Span)] -> Vec (voltaic_ast.Span, voltaic_ast.Span)
unborrowed path text bare before was found =
  | crate.borrow.inferring path bare is Some inferred =
    program = inferred.0
    lent    = crate.borrow.lent_spans (&mut program) path $ &inferred.1
    moved   = judged_differently before $ &inferred.1
    moved.extend (unlent was lent.as_slice! before found)
    kept = Vec.new!
    it = (placed found).into_iter!
    loop
      Some site = it.next! else break
      unique = text[site.0.0.0..site.0.1.0].contains "&mut"
      inside = moved.iter!.any (span -> span.0 <= site.0.0.0 and site.0.0.1 <= span.1)
      | not lent.contains (&(site.1, unique)) or inside = kept.push site.0
    | not moved.is_empty! and kept.is_empty! = found.to_vec!
    | _                                      = kept
  | _                                                 = found.to_vec!

unlent : &[(voltaic_ast.Span, bool)] -> &[(voltaic_ast.Span, bool)] -> &voltaic_lattice.Query -> &[(voltaic_ast.Span, voltaic_ast.Span)] -> Vec voltaic_ast.Span
unlent was now before found =
  lost = Vec.new!
  it = was.iter!
  loop
    Some held = it.next! else break
    deleted = found.iter!.any (site -> site.1 == held.0)
    shift   = removed_before found held.0.0
    at      = (held.0.0 - shift, held.0.1 - shift)
    | not deleted and not now.contains (&(at, held.1)) = lost.push (enclosing before held.0)
  lost

removed_before : &[(voltaic_ast.Span, voltaic_ast.Span)] -> usize -> usize
removed_before found at = (((chosen found).iter!.filter (site -> site.0.1 <= at)).map (site -> site.0.1 - site.0.0 - (site.1.1 - site.1.0))).sum!

enclosing : &voltaic_lattice.Query -> voltaic_ast.Span -> voltaic_ast.Span
enclosing query span =
  around = query.report.definitions.iter!.filter (d -> d.span.0 <= span.0 and span.1 <= d.span.1)
  ((around.map (d -> d.span)).min_by_key (s -> s.1 - s.0)).unwrap_or (0, usize.MAX)

judged_differently : &voltaic_lattice.Query -> &voltaic_lattice.Query -> Vec voltaic_ast.Span
judged_differently before after =
  moved = Vec.new!
  it = before.report.definitions.iter!
  loop
    Some was = it.next! else break
    shown = unnumbered $ &(was.judged (&before.outcome)).to_string!
    same  = after.report.definitions.iter!.any (now -> now.name == was.name and now.owner == was.owner and unnumbered (&(now.judged (&after.outcome)).to_string!) == shown)
    | not same = moved.push was.span
  moved

unnumbered : &str -> String
unnumbered shown =
  out  = String.new!
  hole = false
  it = shown.chars!
  loop
    Some c = it.next! else break
    | hole and c.is_ascii_digit! = ()
    | _                          =
      hole = c == '?'
      out.push c
  out

chosen : &[(voltaic_ast.Span, voltaic_ast.Span)] -> Vec (voltaic_ast.Span, voltaic_ast.Span)
chosen found =
  sites = found.to_vec!
  sites.sort!
  sites.dedup!
  out   = Vec.new!
  floor = usize.MAX
  it = sites.into_iter!.rev!
  loop
    Some site = it.next! else break
    | site.0.1 > floor = ()
    | _                =
      out.push site
      floor = site.0.0
  out.reverse!
  out

bare_arguments : &str -> &[(voltaic_ast.Span, voltaic_ast.Span)] -> String
bare_arguments text found =
  out = text.to_string!
  it = (chosen found).into_iter!.rev!
  loop
    Some site = it.next! else break
    operand = text[site.1.0..site.1.1].to_string!
    out.replace_range (site.0.0..site.0.1) (&operand)
  out

placed : &[(voltaic_ast.Span, voltaic_ast.Span)] -> Vec ((voltaic_ast.Span, voltaic_ast.Span), voltaic_ast.Span)
placed found =
  out     = Vec.new!
  removed = 0
  it = (chosen found).into_iter!
  loop
    Some site = it.next! else break
    width = site.1.1 - site.1.0
    start = site.0.0 - removed
    out.push (site, (start, start + width))
    removed += site.0.1 - site.0.0 - width
  out

test "a parenthesised borrow loses its parentheses with its `&`"
  text = "main = head (&ys)"
  assert_eq (bare_arguments text $ &[((12, 17), (14, 16))]) "main = head ys"

test "a borrow inside one already replaced is skipped"
  text = "f (&a) (&b)"
  assert_eq (bare_arguments text $ &[((2, 6), (4, 5)), ((7, 11), (9, 10))]) "f a b"

test "each replaced operand is placed where the text now holds it"
  text   = "f (&a) (&bb)"
  sites  = [((2, 6), (4, 5)), ((7, 12), (9, 11))]
  spans  = placed $ &sites
  result = bare_arguments text $ &sites
  assert_eq (&result[spans[0].1.0..spans[0].1.1]) "a"
  assert_eq (&result[spans[1].1.0..spans[1].1.1]) "bb"

test "a call quoted in a comment is not one more place it is written"
  text = "-- | `g (&a)` borrows\ng (&a)"
  assert $ not (in_code text 6)
  assert $ in_code text 22

test "a hole is the same hole whatever its number"
  assert_eq (unnumbered "?884 -> &mut Vec<i64> -> ?12") "? -> &mut Vec<i64> -> ?"

test "calls spelled alike keep a `&` unless every one of them loses it"
  text  = "g (&a)\ng (&a)"
  calls = [((0, 6), [((2, 6), (4, 5))].to_vec!), ((7, 13), Vec.new!)]
  assert (consistent text $ &calls).is_empty!
```
