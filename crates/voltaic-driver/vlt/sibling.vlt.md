# Signatures a sibling publishes

Lattice types a call to an imported Voltaic function only through what `upstream` gives
it: the function's members and whether it is fallible, never its type. A `_` that only the
callee's type can fill is then left open, and the file is refused with `VLT0168` although
the sibling's sidecar states that type. This module reads it from there
([doc 92 §15](<../../../docs/92 - 94 - The Lattice Crate.md#15-requirement-types-declared-in-another-file-industrialvoltaic624-2026-12-22>)).

The second walk is taken only when the first leaves a written `_` open. A program that
built is walked once and reads nothing it did not read before, so the signatures change
no output that already compiled, the compiler's own included.

`resolved` walks and solves a program with the imported functions' signatures added to
its dependency signatures, as `analyse_with` walks and solves it without them, and
`refilled` takes that walk when `wants_siblings` says the first left a written `_` open
and a sibling publishes a signature for one of the names the file imports.

```voltaic
import std.path.Path

import voltaic_ast.{Item, Program}
import voltaic_lattice.{Declarations, Outcome, Report, Ty}

pub(crate) refilled : &Program -> &Path -> &Declarations -> (Report, Outcome) -> (Report, Outcome)
refilled program from published solved = 'done
  | not wants_siblings program (&solved.0) (&solved.1) =
    break 'done solved
  signatures = sibling_signatures program from
  | signatures.is_empty! =
    break 'done solved
  mut known = crate.dependency.dependency_signatures program from
  it = signatures.into_iter!
  loop
    Some held = it.next! else break
    | not known.external.iter!.any (e -> e.0 == held.0) = known.external.push held
  resolved program from published known

pub resettled : &Program -> &Path -> Report -> Outcome -> (Report, Outcome)
resettled program from walked first = 'done
  mut found = walked
  foreign   = crate.resolve.declared_elsewhere program from (&first) (&mut found.known)
  outcome =
    | not foreign = first
    | _           = voltaic_lattice.solve_with (&found.store) (&found.known)
  | not wants_siblings program (&found) (&outcome) =
    break 'done (found, outcome)
  signatures = sibling_signatures program from
  | signatures.is_empty! =
    break 'done (found, outcome)
  mut known = crate.dependency.dependency_signatures program from
  it = signatures.into_iter!
  loop
    Some held = it.next! else break
    | not known.external.iter!.any (e -> e.0 == held.0) = known.external.push held
  resolved program from (&Declarations.empty!) known

resolved : &Program -> &Path -> &Declarations -> Declarations -> (Report, Outcome)
resolved program from published signatures =
  mut found = voltaic_lattice.walk_with program (&signatures)
  found.known.members.extend (published.members.iter!.cloned!)
  found.known.types.extend (published.types.iter!.cloned!)
  found.known.fallible.extend (published.fallible.iter!.cloned!)
  first   = voltaic_lattice.solve_with (&found.store) (&found.known)
  foreign = crate.resolve.declared_elsewhere program from (&first) (&mut found.known)
  | not foreign = (found, first)
  | _           =
    outcome = voltaic_lattice.solve_with (&found.store) (&found.known)
    (found, outcome)

pub(crate) wants_siblings : &Program -> &Report -> &Outcome -> bool
wants_siblings program found outcome =
  holed : Vec String = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and voltaic_lattice.holed_signature (&f.sig) = holed.push f.name.text.clone!
  | holed.is_empty! = false
  | _               = found.definitions.iter!.any (d -> holed.contains (&d.name) and not (d.judged outcome).is_resolved!)
```

`sibling_signatures` lists, for each function the file imports by a path into its own
crate or another Voltaic crate of the workspace, the signature that module's sidecar
publishes for it, under the name the file imports it as. A name the file defines itself is
skipped, and so is a row of a member or an associated function. A sidecar writes a type
variable as one capital letter, which is what `variables_of` reads.

```voltaic
pub(crate) sibling_signatures : &Program -> &Path -> Vec (String, Ty, Vec String)
sibling_signatures program from =
  found            = Vec.new!
  own : Vec String = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f = own.push f.name.text.clone!
  it1 = (crate.dependency.imported_paths program).into_iter!
  loop
    Some pair = it1.next! else break
    | own.contains (&pair.1)                          = ()
    | published_judgement (&pair.0) from is Some text =
      typed = rowless $ &text
      found.push (pair.1.clone!, voltaic_lattice.from_text (&typed), variables_of $ &typed)
  found

published_judgement : &str -> &Path -> Option String
published_judgement path from = 'done
  segments : Vec &str = (path.split "::").collect!
  | segments.len! < 3 or segments[0] == "self" or segments[0] == "super" =
    break 'done None
  dir   = crate.resolve.declaring_dir path from
  unit  = segments[1..segments.len! - 1].join "/"
  last  = segments[segments.len! - 1]
  own   = crate.resolve.own_sidecar from
  paths = Vec.new!
  crate.resolve.gather (&dir) $ &mut paths
  paths.sort!
  it = paths.into_iter!
  loop
    Some sidecar = it.next! else break
    | sidecar == own or module_of (&dir) (&sidecar) != unit = ()
    | std.fs.read_to_string (&sidecar) is Ok text           =
      published = voltaic_lattice.read_sidecar $ &text
      | published.published.iter!.find (p -> p.name == last) is Some row =
        break 'done Some (voltaic_lattice.Judgement.read $ &row.judgement).ty
  None

module_of : &Path -> &Path -> String
module_of dir sidecar = 'done
  Ok relative = sidecar.strip_prefix dir else break 'done String.new!
  shown    = relative.to_string_lossy!.replace "\\" "/"
  stripped = ((shown.trim_end_matches ".sig").trim_end_matches ".md").trim_end_matches ".vlt"
  stripped.to_string!
```

`rowless` drops the effect row a parameter's arrow carries, `(A -> B ! e)`, which the
judgement keeps and a type does not read. `variables_of` lists the one-letter capitals.

```voltaic
rowless : &str -> String
rowless text =
  out      = String.new!
  depth    = 0
  skipping = false
  mut it   = text.chars!.peekable!
  loop
    Some c = it.next! else break
    | c == '(' or c == '<'                                                     =
      depth += 1
      skipping = false
      out.push c
    | c == '>' and out.ends_with '-'                                           = out.push c
    | c == ')' or c == '>'                                                     =
      depth -= 1
      skipping = false
      out.push c
    | c == ','                                                                 =
      skipping = false
      out.push c
    | skipping                                                                 = ()
    | c == '!' and depth > 0 and out.ends_with ' ' and it.peek! == Some (&' ') =
      out      = out.trim_end!.to_string!
      skipping = true
    | _                                                                        = out.push c
  out

variables_of : &str -> Vec String
variables_of text =
  found : Vec String = Vec.new!
  it = text.split not_word
  loop
    Some word = it.next! else break
    | word.len! == 1 and word.chars!.all (c -> c.is_ascii_uppercase!) and not found.contains (&word.to_string!) = found.push word.to_string!
  found

not_word : char -> bool
not_word c = not (c.is_alphanumeric! or c == '_')

test "a parameter's arrow loses its row and keeps its type"
  assert_eq (rowless "Eff<A, E, R> -> (A -> Eff<B, E, R> ! e) -> Eff<B, E, R>") "Eff<A, E, R> -> (A -> Eff<B, E, R>) -> Eff<B, E, R>"
  assert_eq (rowless "u32 -> Vec<u8>") "u32 -> Vec<u8>"

test "a sidecar's type variables are its one-letter capitals"
  assert_eq (variables_of "Eff<A, E, R> -> (A -> Eff<B, E, R>) -> Eff<B, E, R>") (vec "A".to_string! "E".to_string! "R".to_string! "B".to_string!)
  assert_eq (variables_of "u32 -> Eff<u32, String, Db>") (Vec.new! : Vec String)
```
