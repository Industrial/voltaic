# The interface file's version and its voltaic 4 lines

The version an interface file states, what a reader makes of it, and the kinds of line
voltaic 4 added to the [`sidecar`](sidecar.vlt.md) format. [`docs/INTERFACE.md`](../../../docs/INTERFACE.md)
is the format's reference.

```voltaic
import crate.sidecar.{INTERFACE_MAJOR, INTERFACE_MINOR, VariantRow, contract_line, refines_line, required_line, top_level_split}
```

An `InterfaceVersion` is the version a file's header states, and `interface_version` reads
it: a missing or voltaic 3 header is version `0.0`. An `Assessment` is what a reader makes
of that version: `assess` calls a file of a newer major `NewerMajor`, which a reader
refuses, and one of a newer minor `NewerMinor` with the kinds of line it could not read,
which it reads as far as it can ([doc 143 §1.3](<../../../docs/143 - The Workspace and the Freeze.md#13-the-format-and-its-version>)).

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data InterfaceVersion
  pub major u32
  pub minor u32

  pub shown : String
  shown = format "{major}.{minor}"

pub interface_version : &str -> InterfaceVersion
interface_version text =
  legacy = InterfaceVersion major: 0 minor: 0
  first  = text.lines!.next!.unwrap_or ""
  | first.strip_prefix "# voltaic interface " is Some rest =
    number = rest.split_whitespace!.next!.unwrap_or ""
    | number.split_once '.' is Some pair =
      major : Option u32 = pair.0.parse!.ok!
      minor : Option u32 = pair.1.parse!.ok!
      | major is Some m and minor is Some n = InterfaceVersion major: m minor: n
      | _                                   = legacy
    | _                                  = legacy
  | _                                                      = legacy

@derive Debug Clone PartialEq Eq
pub data Assessment
  = Current
  | Legacy
  | NewerMinor InterfaceVersion (Vec String)
  | NewerMajor InterfaceVersion

pub assess : &str -> Assessment
assess text =
  version = interface_version text
  | version.major == 0              = Assessment.Legacy
  | version.major > INTERFACE_MAJOR = Assessment.NewerMajor version
  | version.minor > INTERFACE_MINOR = Assessment.NewerMinor version (unknown_kinds text)
  | _                               = Assessment.Current
```

A `Fact` is a line of a kind voltaic 4 added: the edition, a variant, an instance, a macro
or a hash. Each kind is shaped so that the voltaic 3 reader above, which the seed carries,
skips it rather than misreading it ([doc 143 §1.8](<../../../docs/143 - The Workspace and the Freeze.md#18-the-both-spellings-phase-and-the-g4-turn>)):
a hash puts the hash before the name and a macro puts the name first, so neither has
`requires` or `ensures` as its second word. `recognised` says whether this reader reads a
line, and `unknown_kinds` names the kinds of the lines it does not.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Fact
  = EditionLine String
  | VariantLine VariantRow
  | InstanceLine (String, String)
  | MacroLine String
  | HashLine (String, String)

pub fact_line : &str -> Option Fact
fact_line line =
  | line.contains " : " = None
  | _                   =
    words : Vec (&str) = (line.split ' ').collect!
    | words.len! == 2 and words[1] == "macro" and not words[0].contains '.' = Some $ Fact.MacroLine words[0].to_string!
    | words.len! == 2 and words[0] == "edition"                             = Some $ Fact.EditionLine words[1].to_string!
    | words.len! == 3 and words[0] == "hash" and words[1].starts_with "vh"  = Some $ Fact.HashLine (words[1].to_string!, words[2].to_string!)
    | line.strip_prefix "instance " is Some rest                            = (top_level_split rest " ").map (halves -> Fact.InstanceLine (halves.0, halves.1))
    | words.len! == 3 and words[1] == "variant" and words[0].contains '.'   =
      path = words[0].split_once '.'
      arity : Option usize = words[2].parse!.ok!
      arity.map (count -> Fact.VariantLine (VariantRow owner: path.0.to_string! name: path.1.to_string! arity: count))
    | _                                                                     = None

pub recognised : &str -> bool
recognised line =
  trimmed = line.trim!
  framing = trimmed.is_empty! or trimmed.starts_with '#' or trimmed.starts_with '|'
  newer   = (fact_line trimmed).is_some! or trimmed.starts_with "@lazy " or trimmed.starts_with "@export "
  older   = (contract_line trimmed).is_some! or (refines_line trimmed).is_some! or (required_line trimmed).is_some!
  judged  = trimmed.contains " : " or trimmed.contains " implements "
  member  = (trimmed.split_once ' ').is_some_and (halves -> halves.0.contains '.' and (halves.1 == "field" or halves.1 == "method"))
  framing or newer or older or judged or member

pub unknown_kinds : &str -> Vec String
unknown_kinds text =
  found : Vec String = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | recognised line = ()
    | _               =
      words : Vec (&str) = (line.trim!.split ' ').collect!
      kind =
        | words.len! > 1 and words[0].contains '.' = words[1]
        | _                                        = words[0]
      | not found.iter!.any (k -> k == kind) = found.push kind.to_string!
  found
```

The interface file's version and the kinds voltaic 4 added: the header names the version, a
newer major is not read, a newer minor names what it skipped, and every new kind survives a
round trip with the hash section last.

```voltaic
test "the header names the interface version"
  assert_eq (interface_version crate.sidecar.HEADER) (InterfaceVersion major: INTERFACE_MAJOR minor: INTERFACE_MINOR)
  assert_eq (interface_version crate.sidecar.LEGACY_HEADER) (InterfaceVersion major: 0 minor: 0) "a voltaic 3 sidecar is version 0"
  assert_eq (interface_version "width : f64\n") (InterfaceVersion major: 0 minor: 0) "no header at all is version 0"
  assert_eq (interface_version "# voltaic interface 2.7 — generated, do not edit\n").shown! "2.7"

test "a reader assesses a file by its version"
  header = crate.sidecar.HEADER
  assert_eq (assess $ &format "{header}\nwidth : f64\n") Assessment.Current
  assert_eq (assess "# voltaic 2 signature sidecar — generated, do not edit\n") Assessment.Legacy
  assert_eq (assess "# voltaic interface 2.0 — generated, do not edit\n") (Assessment.NewerMajor (InterfaceVersion major: 2 minor: 0))
  newer = assess "# voltaic interface 1.3 — generated, do not edit\nwidth : f64\nPoint unit metres\nPoint.x field\n"
  assert_eq newer (Assessment.NewerMinor (InterfaceVersion major: 1 minor: 3) (vec $ "Point".to_string!)) "the kind is the first word of a line this reader cannot read"

test "a file of a newer major is not read at all"
  read = crate.sidecar.read_sidecar "# voltaic interface 2.0 — generated, do not edit\nwidth : f64\n"
  assert_eq read crate.sidecar.Sidecar.new! "its lines may mean something else now"

test "every kind voltaic 4 added survives a round trip, and the hashes come last"
  header       = crate.sidecar.HEADER
  mut original = crate.sidecar.Sidecar.new!
  original.edition = crate.sidecar.EDITION.to_string!
  original.published.push (crate.sidecar.Published name: "area".to_string! judgement: "&Shape -> f64 @ it shared".to_string!)
  original.variants.push (VariantRow owner: "Shape".to_string! name: "Circle".to_string! arity: 1)
  original.variants.push (VariantRow owner: "Shape".to_string! name: "Empty".to_string! arity: 0)
  original.instances.push ("Display".to_string!, "Shape".to_string!)
  original.instances.push ("From<(u8, u8)>".to_string!, "Shape".to_string!)
  original.macros.push "loud".to_string!
  original.hashes.push ("vh1:00ff".to_string!, "area".to_string!)
  text = crate.sidecar.render_sidecar $ &original
  assert (text.starts_with (&format "{header}\nedition 4.0\narea : ")) "{text}"
  assert (text.ends_with "loud macro\nhash vh1:00ff area\n") "{text}"
  assert_eq (crate.sidecar.read_sidecar $ &text) original

test "a new kind of line is never read as an older kind"
  header = crate.sidecar.HEADER
  text   = format "{header}\nhash vh1:ab requires\nrequires macro\ninstance Display ensures\nShape.requires variant 2\nedition 4.0\n"
  read   = crate.sidecar.read_sidecar $ &text
  assert read.contracts.is_empty! "a function named `requires` or `ensures` is not a contract"
  assert read.requirements.is_empty! "a variant named `requires` is not a requirement"
  assert read.is_empty! "no new kind is a judgement"
  assert_eq read.hashes.len! 1
  assert_eq read.macros (vec $ "requires".to_string!)
  assert_eq read.variants.len! 1
  assert_eq read.instances.len! 1
  assert (unknown_kinds $ &text).is_empty!

test "a judgement of a function named like a new kind stays a judgement"
  read = crate.sidecar.read_sidecar "hash : u64\ninstance : u8\nedition : u16\n"
  assert_eq read.len! 3
  assert read.hashes.is_empty!
  assert read.instances.is_empty!
  assert read.edition.is_empty!
```
