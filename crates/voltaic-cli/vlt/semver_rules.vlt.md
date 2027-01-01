# The semantic-versioning rule table

`voltaic semver` names the smallest version bump a change to a crate's published facts
allows. This page is the rule table of
[doc 143 §2.1](<../../../docs/143 - The Workspace and the Freeze.md#21-the-rule-table>): each
difference between two [interfaces](interface.vlt.md) is one `Finding` with the row it
matched and the bump that row asks for, and the verdict is the largest.

```voltaic
import voltaic_lattice.{Change, Judgement, compare}

import crate.interface.Interface
```

A `Bump` is none, patch, minor or major, in that order. `bump_word` spells one and
`bump_of` reads one back.

```voltaic
@derive Debug Clone Copy PartialEq Eq PartialOrd Ord
pub(crate) data Bump
  = Nothing
  | Patch
  | Minor
  | Major

pub(crate) bump_word : Bump -> &'static str
bump_word bump =
  | bump == Bump.Nothing = "none"
  | bump == Bump.Patch   = "patch"
  | bump == Bump.Minor   = "minor"
  | _                    = "major"

pub(crate) bump_of : &str -> Option Bump
bump_of text =
  | text == "none"  = Some Bump.Nothing
  | text == "patch" = Some Bump.Patch
  | text == "minor" = Some Bump.Minor
  | text == "major" = Some Bump.Major
  | _               = None

test "a bump reads back as itself"
  it = [Bump.Nothing, Bump.Patch, Bump.Minor, Bump.Major].into_iter!
  loop
    Some bump = it.next! else break
    assert_eq (bump_of $ bump_word bump) (Some bump)

test "the bumps are ordered"
  assert $ Bump.Nothing < Bump.Patch and Bump.Patch < Bump.Minor and Bump.Minor < Bump.Major
```

A `Finding` is one row that applied: the bump, the row's name, the file and the fact it is
about, and the fact's text before and after, empty where there was none. `finding` builds
one, and `verdict` is the largest bump of a list, none for an empty one.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Finding
  pub(crate) bump Bump
  pub(crate) rule &'static str
  pub(crate) file String
  pub(crate) name String
  pub(crate) was  String
  pub(crate) now  String

pub(crate) finding : Bump -> &'static str -> &str -> &str -> &str -> &str -> Finding
finding bump rule file name was now = Finding
  bump: bump
  rule: rule
  file: file.to_string!
  name: name.to_string!
  was: was.to_string!
  now: now.to_string!

pub(crate) verdict : &[Finding] -> Bump
verdict found = (found.iter!.map (f -> f.bump)).max!.unwrap_or Bump.Nothing
```

`compare_sets` compares two sets of interfaces, file by file; a file on one side only is
compared with an empty interface, which `side` gives. Two interface files of different
majors are not compared, because a fact can mean different things in each
([doc 143 §2.2](<../../../docs/143 - The Workspace and the Freeze.md#22-the-command-and-what-happens-to-sig---semver>)),
and `across` is the refusal for such a pair.

```voltaic
pub(crate) compare_sets : &[(String, Interface)] -> &[(String, Interface)] -> Result (Vec Finding) String
compare_sets before after =
  empty = Interface.default!
  files : Vec String = (before.iter!.map (p -> p.0.clone!)).collect!
  later = after.iter!
  loop
    Some pair = later.next! else break
    | not files.contains (&pair.0) = files.push pair.0.clone!
  files.sort!
  | files.iter!.find_map (file -> across (side before (&empty) file) (side after (&empty) file) file) is Some message = Err message
  | _                                                                                                                 = Ok (files.iter!.flat_map (file -> compare_interfaces file (side before (&empty) file) (side after (&empty) file))).collect!

side : &'a [(String, Interface)] -> &'a Interface -> &str -> &'a Interface
side interfaces empty file = (interfaces.iter!.find (p -> p.0 == file)).map_or empty (p -> &p.1)

across : &Interface -> &Interface -> &str -> Option String
across was now file =
  | was.version is Some old and now.version is Some new and old.0 != new.0 = Some $ format "error: {file} is interface {old.0}.{old.1} on one side and {new.0}.{new.1} on the other; there is no comparison across a migration, so regenerate both with this voltaic (`voltaic semver --base`)"
  | _                                                                      = None
```

`compare_interfaces` applies every row to one file. Each kind of fact has its own pass
below; the order of the passes is the order of the report.

```voltaic
pub(crate) compare_interfaces : &str -> &Interface -> &Interface -> Vec Finding
compare_interfaces file was now =
  out = Vec.new!
  out.extend (judgements file was now)
  out.extend (members file was now)
  out.extend (variants file was now)
  out.extend (instances file was now)
  out.extend (requirements file was now)
  out.extend (refinements file was now)
  out.extend (contracts file was now)
  out.extend (markers file "@lazy" (&was.sidecar.lazies) $ &now.sidecar.lazies)
  out.extend (markers file "@export" (&was.sidecar.exports) $ &now.sidecar.exports)
  out.extend (markers file "macro" (&was.macros) $ &now.macros)
  | was.templates != now.templates = out.push (finding Bump.Patch "template source changed" file "templates" "" "")

  out.extend (hashes file was now)
  | was.edition != now.edition = out.push (finding Bump.Nothing "edition line changed" file "edition" (&was.edition.clone!.unwrap_or_default!) $ &now.edition.clone!.unwrap_or_default!)
  out
```

`judgements` finds the removed, added and changed definitions, and `judgement_changes`
reads one changed judgement into its rows: a parameter added or removed, the type's text,
an effect or need gained or lost, and each parameter's mode compared by position, so a
renamed parameter alone asks for no release
([doc 143 §9 OQ14](<../../../docs/143 - The Workspace and the Freeze.md#9-open-questions-each-with-a-recommendation>)).

```voltaic
judgements : &str -> &Interface -> &Interface -> Vec Finding
judgements file was now =
  out = Vec.new!
  it = was.sidecar.published.iter!
  loop
    Some row = it.next! else break
    | now.sidecar.find (&row.name) is None                                          = out.push (finding Bump.Major "definition removed" file (&row.name) (&row.judgement) "")
    | now.sidecar.find (&row.name) is Some held and held.judgement != row.judgement = out.extend (judgement_changes file (&row.name) (&row.judgement) $ &held.judgement)
    | _                                                                             = ()
  added = now.sidecar.published.iter!
  loop
    Some row = added.next! else break
    | (was.sidecar.find (&row.name)).is_none! = out.push (finding Bump.Minor "definition added" file (&row.name) "" $ &row.judgement)
  out

judgement_changes : &str -> &str -> &str -> &str -> Vec Finding
judgement_changes file name before after =
  was = Judgement.read before
  now = Judgement.read after
  out = Vec.new!
  | arity (&was.ty) != arity (&now.ty) or was.modes.len! != now.modes.len! =
    out.push (finding Bump.Major "parameter added or removed" file name before after)
    out
  | _                                                                      =
    | was.ty != now.ty = out.push (finding Bump.Major "type text changed" file name before after)

    gained = now.row.iter!.any (e -> not was.row.contains e) or now.needs.iter!.any (e -> not was.needs.contains e)
    lost = was.row.iter!.any (e -> not now.row.contains e) or was.needs.iter!.any (e -> not now.needs.contains e)
    | gained = out.push (finding Bump.Major "effect gained" file name before after)

    | lost = out.push (finding Bump.Minor "effect lost" file name before after)
    more = false
    less = false
    i    = 0
    loop
      | i >= was.modes.len! =
        break
      before_rank = mode_rank $ &was.modes[i].1
      after_rank  = mode_rank $ &now.modes[i].1
      | after_rank > before_rank =
        more = true
      | after_rank < before_rank =
        less = true
      i += 1
    | more = out.push (finding Bump.Major "a parameter's mode asks for more" file name before after)

    | less = out.push (finding Bump.Minor "a parameter's mode asks for less" file name before after)

    | out.is_empty! = out.push (finding Bump.Nothing "parameter renamed only" file name before after)
    out

mode_rank : &str -> u8
mode_rank mode =
  | mode == "shared" = 0
  | mode == "unique" = 1
  | mode == "owned"  = 2
  | _                = 3
```

`arity` counts a type's top-level arrows: the parameters of a function type, with the
arrows inside parentheses, brackets and angle brackets left out.

```voltaic
pub(crate) arity : &str -> usize
arity text =
  bytes         = text.as_bytes!
  depth : i32   = 0
  count : usize = 0
  i             = 0
  loop
    | i >= bytes.len! =
      break

    | bytes[i] == b'-' and i + 1 < bytes.len! and bytes[i + 1] == b'>' =
      | depth == 0 =
        count += 1
      i += 2
      ()
    | _                                                                =
      | bytes[i] == b'(' or bytes[i] == b'<' or bytes[i] == b'[' =
        depth += 1
      | bytes[i] == b')' or bytes[i] == b'>' or bytes[i] == b']' =
        depth -= 1
      i += 1
  count

test "arity counts the top-level arrows only"
  assert_eq (arity "u64") 0
  assert_eq (arity "&str -> u64 -> bool") 2
  assert_eq (arity "(u64 -> u64) -> Vec<fn (u8) -> u8> -> u64") 2

test "a renamed parameter asks for no release"
  found = judgement_changes "a.vlt" "f" "u64 -> u64 @ n shared" "u64 -> u64 @ m shared"
  assert_eq (verdict $ found.as_slice!) Bump.Nothing

test "a mode that asks for more is major and one that asks for less is minor"
  more = judgement_changes "a.vlt" "f" "String -> u64 @ s shared" "String -> u64 @ s owned"
  assert_eq (verdict $ more.as_slice!) Bump.Major
  less = judgement_changes "a.vlt" "f" "String -> u64 @ s owned" "String -> u64 @ s shared"
  assert_eq (verdict $ less.as_slice!) Bump.Minor
```

`members` compares fields and methods. A field added to a type that was already published
breaks construction and exhaustive record patterns in Rust, so it is major; a new type's
fields come with the type, which is an addition.

```voltaic
members : &str -> &Interface -> &Interface -> Vec Finding
members file was now =
  out = Vec.new!
  it = was.sidecar.members.iter!
  loop
    Some m = it.next! else break
    shown = format "{m.owner}.{m.name}"
    | now.sidecar.member (&m.owner) (&m.name) is None and m.is_field                       = out.push (finding Bump.Major "field removed" file (&shown) "field" "")
    | now.sidecar.member (&m.owner) (&m.name) is None                                      = out.push (finding Bump.Major "method removed" file (&shown) "method" "")
    | now.sidecar.member (&m.owner) (&m.name) is Some held and held.is_field != m.is_field = out.push (finding Bump.Major "field removed" file (&shown) (kind_of m.is_field) $ kind_of held.is_field)
    | _                                                                                    = ()
  added = now.sidecar.members.iter!
  loop
    Some m = added.next! else break
    shown = format "{m.owner}.{m.name}"
    | (was.sidecar.member (&m.owner) (&m.name)).is_some! = ()
    | m.is_field and was.sidecar.declares (&m.owner)     = out.push (finding Bump.Major "field added to a record" file (&shown) "" "field")
    | m.is_field                                         = out.push (finding Bump.Minor "definition added" file (&shown) "" "field")
    | _                                                  = out.push (finding Bump.Minor "method added" file (&shown) "" "method")
  out

kind_of : bool -> &'static str
kind_of is_field =
  | is_field = "field"
  | _        = "method"
```

`variants` compares constructors: adding one to a published type breaks an exhaustive
`match`, so it is major, and so is removing one or changing its arity. `instances` treats
an added instance as minor and a removed one as major.

```voltaic
variants : &str -> &Interface -> &Interface -> Vec Finding
variants file was now =
  out = Vec.new!
  it = was.variants.iter!
  loop
    Some v = it.next! else break
    shown = format "{v.0}.{v.1}"
    held  = now.variants.iter!.find (w -> w.0 == v.0 and w.1 == v.1)
    | held is None                  = out.push (finding Bump.Major "variant removed" file (&shown) (&v.2.to_string!) "")
    | held is Some w and w.2 != v.2 = out.push (finding Bump.Major "variant arity changed" file (&shown) (&v.2.to_string!) $ &w.2.to_string!)
    | _                             = ()
  added = now.variants.iter!
  loop
    Some v = added.next! else break
    shown = format "{v.0}.{v.1}"
    | was.variants.iter!.any (w -> w.0 == v.0 and w.1 == v.1) = ()
    | was.variants.iter!.any (w -> w.0 == v.0)                = out.push (finding Bump.Major "variant added" file (&shown) "" $ &v.2.to_string!)
    | _                                                       = out.push (finding Bump.Minor "definition added" file (&shown) "" $ &v.2.to_string!)
  out

instances : &str -> &Interface -> &Interface -> Vec Finding
instances file was now =
  out = Vec.new!
  it = was.instances.iter!
  loop
    Some i = it.next! else break
    | not now.instances.contains i = out.push (finding Bump.Major "instance removed" file (&format "instance {i}") "" "")
  added = now.instances.iter!
  loop
    Some i = added.next! else break
    | not was.instances.contains i = out.push (finding Bump.Minor "instance added" file (&format "instance {i}") "" "")
  out
```

`requirements` compares class requirements. The interface does not say whether a
requirement has a default, so an added one is read as having none, which is major; doc
143 §2.1's minor row for an added default waits for a fact that says so.

```voltaic
requirements : &str -> &Interface -> &Interface -> Vec Finding
requirements file was now =
  out = Vec.new!
  it = was.sidecar.requirements.iter!
  loop
    Some r = it.next! else break
    shown  = format "{r.class_name}.{r.name}"
    before = r.signature.clone!.unwrap_or_default!
    held   = now.sidecar.requirements.iter!.find (q -> q.class_name == r.class_name and q.name == r.name)
    | held is None                                  = out.push (finding Bump.Major "class requirement removed" file (&shown) (&before) "")
    | held is Some q and q.signature != r.signature = out.push (finding Bump.Major "requirement signature changed" file (&shown) (&before) $ &q.signature.clone!.unwrap_or_default!)
    | _                                             = ()
  added = now.sidecar.requirements.iter!
  loop
    Some r = added.next! else break
    | not was.sidecar.requirements.iter!.any (q -> q.class_name == r.class_name and q.name == r.name) = out.push (finding Bump.Major "class requirement added" file (&format "{r.class_name}.{r.name}") "" $ &r.signature.clone!.unwrap_or_default!)
  out
```

`refinements` compares refinement types. A changed predicate is major unless it is the
same text up to spacing: deciding that two different predicates are equivalent is the
solver's, and until it is asked an undecided change is major, as doc 143 §2.1 says.

```voltaic
refinements : &str -> &Interface -> &Interface -> Vec Finding
refinements file was now =
  out = Vec.new!
  it = was.sidecar.refinements.iter!
  loop
    Some r = it.next! else break
    held = now.sidecar.refinements.iter!.find (q -> q.type_name == r.type_name)
    | held is None                                                      = out.push (finding Bump.Major "definition removed" file (&r.type_name) (&r.predicate) "")
    | held is Some q and spaced (&q.predicate) != spaced (&r.predicate) = out.push (finding Bump.Major "refinement predicate changed" file (&r.type_name) (&r.predicate) $ &q.predicate)
    | held is Some q and q.check != r.check                             = out.push (finding Bump.Major "refinement check changed" file (&r.type_name) (&r.check) $ &q.check)
    | _                                                                 = ()
  added = now.sidecar.refinements.iter!
  loop
    Some r = added.next! else break
    | not was.sidecar.refinements.iter!.any (q -> q.type_name == r.type_name) = out.push (finding Bump.Minor "definition added" file (&r.type_name) "" $ &r.predicate)
  out

spaced : &str -> String
spaced text =
  words : Vec (&str) = text.split_whitespace!.collect!
  words.join " "
```

`contracts` takes Lattice's own comparison of `requires` and `ensures` clauses: dropping a
precondition or adding a postcondition is minor, and any other change is major.

```voltaic
contracts : &str -> &Interface -> &Interface -> Vec Finding
contracts file was now =
  out = Vec.new!
  it = (compare (&was.sidecar) (&now.sidecar)).into_iter!
  loop
    Some change = it.next! else break
    | &change is Change.Contract { name, clause, before, after, breaking, .. } and *breaking = out.push (finding Bump.Major "contract changed" file (&format "{name} {clause}") before after)
    | &change is Change.Contract { name, clause, before, after, .. }                         = out.push (finding Bump.Minor "requires dropped or ensures added" file (&format "{name} {clause}") before after)
    | _                                                                                      = ()
  out
```

`markers` compares a list of names that each change what is emitted for them, `@lazy`,
`@export` and `macro`: any difference is major, because `@export` is an ABI and the others
change the generated Rust of every caller. `hashes` reports each moved, new or dropped hash
as a patch, so that a change with no other row says the behaviour may differ and the API
does not. A side with no hash section at all, such as an interface recorded before the
hashes moved into it, says nothing about behaviour, so no hash is compared.

```voltaic
markers : &str -> &str -> &[String] -> &[String] -> Vec Finding
markers file marker was now =
  out = Vec.new!
  it = was.iter!
  loop
    Some name = it.next! else break
    | not now.contains name = out.push (finding Bump.Major "`@lazy`, `@export` or `macro` changed" file name marker "")
  added = now.iter!
  loop
    Some name = added.next! else break
    | not was.contains name = out.push (finding Bump.Major "`@lazy`, `@export` or `macro` changed" file name "" marker)
  out

hashes : &str -> &Interface -> &Interface -> Vec Finding
hashes file was now =
  out = Vec.new!
  | was.hashes.is_empty! or now.hashes.is_empty! = out
  | _                                            =
    it = was.hashes.iter!
    loop
      Some pair = it.next! else break
      held = now.hashes.iter!.find (h -> h.0 == pair.0)
      | held is None                     = out.push (finding Bump.Patch "hash moved" file (&pair.0) (&pair.1) "")
      | held is Some h and h.1 != pair.1 = out.push (finding Bump.Patch "hash moved" file (&pair.0) (&pair.1) $ &h.1)
      | _                                = ()
    added = now.hashes.iter!
    loop
      Some pair = added.next! else break
      | not was.hashes.iter!.any (h -> h.0 == pair.0) = out.push (finding Bump.Patch "hash moved" file (&pair.0) "" $ &pair.1)
    out
```
