# The interface file

The `.vlt.sig` file beside every source is its interface file: one line per published
definition with the judgement Lattice reached for it, plus the members, variants,
instances, class requirements, refinements, contracts, macros and hashes another file or
crate needs to resolve against this one. It is the published API
([doc 86 §8.3](<../../../docs/86 - Voltaic 2.md#83-the-sidecar-is-the-published-api>)),
versioned since 4.0 ([doc 143 §1](<../../../docs/143 - The Workspace and the Freeze.md#1-529--one-interface-file-per-source-file>));
[`docs/INTERFACE.md`](../../../docs/INTERFACE.md) is the format's reference.
This page renders and reads that text, with [`interface_version`](interface_version.vlt.md)
reading its version and the kinds of line voltaic 4 added, compares two sidecars for `check --semver`, and lists
the published definitions that have no written signature
([doc 98 §1.3](<../../../docs/98 - 100 - The Signature Sidecar.md#13-the-format>),
[§1.4](<../../../docs/98 - 100 - The Signature Sidecar.md#14---require-signatures-and-the-project-dogfoods-it>)).

```voltaic
import std.fmt.{Display, Formatter, Result}

import crate.interface_version.{Fact, fact_line, interface_version}
import crate.ty.Ty
```

`HEADER` is the first line of every interface file, and names its version: `major.minor`,
`INTERFACE_MAJOR` and `INTERFACE_MINOR` for this reader. `LEGACY_HEADER` is the
unversioned voltaic 3 header, read as version 0. `EDITION` is the edition a file records.

```voltaic
pub HEADER : &str = "# voltaic interface 1.0 — generated, do not edit"
pub LEGACY_HEADER : &str = "# voltaic 2 signature sidecar — generated, do not edit"
pub INTERFACE_MAJOR : u32 = 1
pub INTERFACE_MINOR : u32 = 0
pub EDITION : &str = "4.0"
```

A `Published` row is a name and its judgement. A `Member` is a field or method of a declared
type, a `Required` a class requirement with its written signature when it has one, a
`Refines` a refinement type with its predicate and the function that checks it, and a
`VariantRow` one constructor of a published enum with its arity.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Published
  pub name      String
  pub judgement String

@derive Debug Clone PartialEq Eq
pub data Member
  pub owner    String
  pub name     String
  pub is_field bool

@derive Debug Clone PartialEq Eq
pub data Required
  pub class_name String
  pub name       String
  pub signature  (Option String)

@derive Debug Clone PartialEq Eq
pub data Refines
  pub type_name String
  pub predicate String
  pub check     String

@derive Debug Clone PartialEq Eq
pub data VariantRow
  pub owner String
  pub name  String
  pub arity usize
```

A `Sidecar` holds every kind of row, with the lazy cells and exports the driver adds, and
the facts the driver reads off the syntax tree: the edition, the variants, the instances as
class and type, the macros, and the hashes of the published definitions as hash and name.
`find`, `member` and `declares` look rows up.

```voltaic
@derive Debug Clone Default PartialEq Eq
pub data Sidecar
  pub published    (Vec Published)
  pub members      (Vec Member)
  pub requirements (Vec Required)
  pub refinements  (Vec Refines)
  pub contracts    (Vec crate.promise.Stated)
  pub lazies       (Vec String)
  pub exports      (Vec String)
  pub edition      String
  pub variants     (Vec VariantRow)
  pub instances    (Vec (String, String))
  pub macros       (Vec String)
  pub hashes       (Vec (String, String))

  pub find : &str -> Option (&Published)
  find name = ~published.iter!.find (row -> row.name == name)

  pub member : &str -> &str -> Option (&Member)
  member owner name = ~members.iter!.find (m -> m.owner == owner and m.name == name)

  pub declares : &str -> bool
  declares owner = members.iter!.any (m -> m.owner == owner)

  pub len : usize
  len = published.len!

  pub is_empty : bool
  is_empty = published.is_empty!

pub Sidecar.new : Self
Sidecar.new = Sidecar
  published: Vec.new!
  members: Vec.new!
  requirements: Vec.new!
  refinements: Vec.new!
  contracts: Vec.new!
  lazies: Vec.new!
  exports: Vec.new!
  edition: String.new!
  variants: Vec.new!
  instances: Vec.new!
  macros: Vec.new!
  hashes: Vec.new!
```

A `Change` is one difference between two sidecars. An addition and a widening break no
caller; a removal and a narrowing do, and a contract change says whether it breaks. It prints
as the line `--semver` reports.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Change
  = Added String
  | Removed String
  | Widened
    name   String
    before String
    after  String
  | Narrowed
    name   String
    before String
    after  String
  | Contract
    name     String
    clause   String
    verb     String
    before   String
    after    String
    breaking bool

  pub is_breaking : bool
  is_breaking =
    | it is Change.Added _                   = false
    | it is Change.Removed _                 = true
    | it is Change.Widened { .. }            = false
    | it is Change.Narrowed { .. }           = true
    | it is Change.Contract { breaking, .. } = *breaking

  pub name : &Self -> &str
  name =
    | it is Change.Added n               = n.as_str!
    | it is Change.Removed n             = n.as_str!
    | it is Change.Widened { name, .. }  = name.as_str!
    | it is Change.Narrowed { name, .. } = name.as_str!
    | it is Change.Contract { name, .. } = name.as_str!

  Display
    fmt : &Self -> &mut Formatter<'_> -> Result
    fmt it f =
      | it is Change.Added n                                            = write f "added    {n}"
      | it is Change.Removed n                                          = write f "removed  {n}"
      | it is Change.Widened { name, before, after, .. }                = write f "widened  {name}\n  was {before}\n  now {after}"
      | it is Change.Narrowed { name, before, after, .. }               = write f "narrowed {name}\n  was {before}\n  now {after}"
      | it is Change.Contract { name, clause, verb, before, after, .. } = write f "{verb} {name} {clause}\n  was {before}\n  now {after}"
```

A `Judgement` is a judgement read back into its parts: the type, the effect row, the needs and
the modes. `read` splits the text at ` @ `, ` needs ` and ` ! `, at the top level only, which
`top_level_split` finds.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Judgement
  pub ty    String
  pub row   (Vec String)
  pub needs (Vec String)
  pub modes (Vec (String, String))

pub Judgement.read : &str -> Self
Judgement.read text =
  head = text.trim!
  modes : Vec (String, String) = Vec.new!
  | head.split_once " @ " is Some halves =
    head = halves.0
    it = halves.1.split ", "
    loop
      Some part = it.next! else break
      | part.trim!.rsplit_once ' ' is Some pair = modes.push (read_binder $ pair.0.trim!, pair.1.trim!.to_string!)
  needs : Vec String = Vec.new!
  | top_level_split head " needs " is Some halves =
    head  = head[0..halves.0.len!].trim_end!
    needs = ((halves.1.split ", ").map (n -> n.trim!.to_string!)).collect!
  ty = head.trim!.to_string!
  row : Vec String = Vec.new!
  | top_level_split head " ! " is Some halves =
    ty      = halves.0.trim!.to_string!
    effects = halves.1.split " + "
    row     = (effects.map (e -> read_effect $ e.trim!)).collect!
  Judgement ty: ty row: row needs: needs modes: modes

pub top_level_split : &str -> &str -> Option (String, String)
top_level_split text separator =
  depth : i32 = 0
  previous    = ' '
  'done
    it = text.char_indices!
    loop
      Some pair = it.next! else break
      | pair.1 == '(' or pair.1 == '<' or pair.1 == '[' =
        depth += 1

      | pair.1 == ')' or pair.1 == ']' or pair.1 == '>' and previous != '-' =
        depth -= 1
      previous = pair.1
      | depth == 0 =
        halves = text.split_at pair.0
        | halves.1.strip_prefix separator is Some rest =
          break 'done Some (halves.0.to_string!, rest.to_string!)
    None
```

`narrows` decides whether a changed judgement asks more of a caller: a different type, an
effect or a need that was not there, or a parameter whose mode rose by `mode_rank`
([doc 98 §10.2](<../../../docs/98 - 100 - The Signature Sidecar.md#102---semver-catches-a-change-rust-cannot-see>)).

```voltaic
mode_rank : &str -> u8
mode_rank "shared" = 0
mode_rank "unique" = 1
mode_rank "owned"  = 2
mode_rank _        = 3

pub narrows : &str -> &str -> bool
narrows before after = 'done
  was = Judgement.read before
  now = Judgement.read after
  | was.ty != now.ty or now.row.iter!.any (e -> not was.row.contains e) or now.needs.iter!.any (e -> not was.needs.contains e) or was.modes.len! != now.modes.len! = true
  | _                                                                                                                                                              =
    it = now.modes.iter!
    loop
      Some entry = it.next! else break
      | was.modes.iter!.find (m -> m.0 == entry.0) is None      =
        break 'done true
      | was.modes.iter!.find (m -> m.0 == entry.0) is Some held =
        | mode_rank (&entry.1) > mode_rank (&held.1) =
          break 'done true
    false
```

`judgement_of` and `judgement_as` write a definition's judgement: its type as it is
[`stated`](generate.vlt.md), ` ! ` and its row,
` needs ` and its capabilities, and ` @ ` and its modes. The receiver is spelled `it`, which
`shown_binder`, `read_binder` and `read_effect` translate. `annotated` writes an effect
variable beside the parameter that carries it, through `marked` and `parameter_text`.

```voltaic
pub judgement_of : &crate.generate.Inferred -> &crate.driver.Outcome -> String
judgement_of definition outcome = judgement_as definition $ &definition.stated outcome

pub judgement_as : &crate.generate.Inferred -> &Ty -> String
judgement_as definition typed =
  shown = annotated typed (&definition.row) $ &definition.name
  | not definition.row.is_empty! = shown.push_str (&format " ! {definition.row}")

  | not definition.needs.is_empty! = shown.push_str (&format " needs {(.join ", " (.as_slice definition.needs))}")

  | not definition.modes.is_empty! =
    every = (definition.shown_modes!.iter!.map (m -> format "{(shown_binder (&m.0))} {m.1}")).collect! : Vec String
    shown.push_str (&format " @ {(.join ", " (.as_slice every))}")
  shown

pub shown_binder : &str -> &str
shown_binder "self" = "it"
shown_binder name   = name

read_binder : &str -> String
read_binder "self" = "it".to_string!
read_binder name   = name.to_string!

read_effect : &str -> String
read_effect "mut self" = "mut it".to_string!
read_effect text       = text.to_string!

pub annotated : &Ty -> &crate.row.Row -> &str -> String
annotated typed row owner =
  | not row.variables!.iter!.any (v -> v.owner == owner) = typed.to_string!
  | _                                                    =
    parts : Vec String = Vec.new!
    rest = typed.clone!
    index = 0
    loop
      | not rest.is_arrow! =
        break
      Ty::Con {
        args,
        ..
      } = rest.clone! else break
      parts.push (parameter_text (&args[0]) $ marked row owner index)
      rest = args[1].clone!
      index += 1
    parts.push rest.to_string!
    parts.join " -> "

marked : &crate.row.Row -> &str -> usize -> Option String
marked row owner index = 'done
  it = row.variables!.into_iter!
  loop
    Some v = it.next! else break
    | v.owner == owner and v.index == index =
      break 'done Some $ v.name.clone!
  None

parameter_text : &Ty -> Option String -> String
parameter_text param mark =
  | mark is Some name = format "({param} ! {name})"
  | _                 =
    | param.is_arrow! = format "({param})"
    | _               = param.to_string!
```

`signature_of` is the signature a fix would paste, when the judged type has no hole, with a
method's receiver spelled by its mode.

```voltaic
pub signature_of : &crate.generate.Inferred -> &crate.driver.Outcome -> Option String
signature_of definition outcome =
  typed = definition.judged outcome
  | not typed.holes!.is_empty! = None
  | _                          =
    receiver = ~definition.modes.iter!.find (m -> m.0 == "self")
    | definition.owner.is_some! and receiver is Some held and typed.is_arrow! and &typed is Ty.Con { args, .. } = Some $ format "{held.1.emits!}Self -> {args[1].spelled!}"
    | _                                                                                                         = Some $ typed.spelled!
```

`of_report` builds a sidecar from a walk: every definition that is not opaque, the published
constants, the declared members other than constants, the requirements with their written
heads from `head_text`, the refinements and the contracts.

```voltaic
pub of_report : &Report -> &crate.driver.Outcome -> Sidecar
of_report found outcome =
  rows = Vec.new!
  it = found.definitions.iter!
  loop
    Some definition = it.next! else break
    | definition.opaque = ()
    | _                 = rows.push (Published name: definition.name.clone! judgement: (judgement_of definition outcome))
  it = found.constants.iter!
  loop
    Some constant = it.next! else break
    rows.push (Published name: constant.0.clone! judgement: constant.1.to_string!)
  members : Vec Member = Vec.new!
  it = found.known.members.iter!
  loop
    Some m = it.next! else break
    | m.kind == crate.declarations.MemberKind.Constant = ()
    | _                                                =
      row = Member
        owner: m.owner.clone!
        name: m.name.clone!
        is_field: m.kind == crate.declarations.MemberKind.Field
      | not members.as_slice!.contains (&row) = members.push row
  requirements : Vec Required = Vec.new!
  it = found.known.requirements.iter!
  loop
    Some r = it.next! else break
    row = Required
      class_name: r.class_name.clone!
      name: r.name.clone!
      signature: r.head.as_ref!.and_then head_text
    | not requirements.as_slice!.contains (&row) = requirements.push row
  refinements = (found.known.refinements.iter!.map (c -> Refines type_name: c.type_name.clone! predicate: c.predicate.to_string! check: c.check.clone!)).collect!
  Sidecar
    published: rows
    members: members
    requirements: requirements
    refinements: refinements
    contracts: found.known.contracts.clone!
    lazies: Vec.new!
    exports: Vec.new!
    edition: EDITION.to_string!
    variants: Vec.new!
    instances: Vec.new!
    macros: Vec.new!
    hashes: Vec.new!

pub head_text : &voltaic_ast.SignatureHead -> Option String
head_text head =
  | head.r#given.is_some! or head.predicates.is_some! or head.is_const or head.is_async or head.is_unsafe or head.abi.is_some! or head.types.is_empty! = None
  | _                                                                                                                                                  =
    parts : Vec (&str) = (head.types.iter!.map (t -> t.text.as_str!)).collect!
    arrows             = parts.join " -> "
    | head.bounds.is_empty! = Some arrows
    | _                     =
      bounds : Vec String = (head.bounds.iter!.map (b -> format "{b.trait_name.text} {b.var.text}")).collect!
      Some $ format "{(.join ", " (.as_slice bounds))} => {arrows}"
```

`render_sidecar` writes the text, in the order of the rows: `render_body` every kind but the
hashes, and `render_hashes` the hash section, which is last so that a body edit shows only
there ([doc 143 §1.1](<../../../docs/143 - The Workspace and the Freeze.md#11-what-it-holds>)).
The driver puts the published templates between the two. `read_sidecar` reads it back,
recognising each line by its shape with `fact_line`, `contract_line`, `refines_line` and
`required_line`, and skipping lines it cannot read. A file of a newer major is not read at
all.

```voltaic
pub render_sidecar : &Sidecar -> String
render_sidecar sidecar = format "{(render_body sidecar)}{(render_hashes sidecar)}"

pub render_hashes : &Sidecar -> String
render_hashes sidecar =
  out = String.new!
  it = sidecar.hashes.iter!
  loop
    Some row = it.next! else break
    out.push_str (&format "hash {row.0} {row.1}\n")
  out

pub render_body : &Sidecar -> String
render_body sidecar =
  out = String.new!
  out.push_str HEADER
  out.push '\n'
  | not sidecar.edition.is_empty! = out.push_str (&format "edition {sidecar.edition}\n")
  it = sidecar.published.iter!
  loop
    Some row = it.next! else break
    out.push_str (&format "{row.name} : {row.judgement}\n")
  it = sidecar.lazies.iter!
  loop
    Some name = it.next! else break
    out.push_str (&format "@lazy {name}\n")
  it = sidecar.exports.iter!
  loop
    Some row = it.next! else break
    out.push_str (&format "@export {row}\n")
  it = sidecar.members.iter!
  loop
    Some m = it.next! else break
    kind =
      | m.is_field = "field"
      | _          = "method"
    out.push_str (&format "{m.owner}.{m.name} {kind}\n")
  it = sidecar.variants.iter!
  loop
    Some v = it.next! else break
    out.push_str (&format "{v.owner}.{v.name} variant {v.arity}\n")
  it = sidecar.instances.iter!
  loop
    Some pair = it.next! else break
    out.push_str (&format "instance {pair.0} {pair.1}\n")
  it = sidecar.requirements.iter!
  loop
    Some r = it.next! else break
    | &r.signature is Some written = out.push_str (&format "{r.class_name}.{r.name} requires {written}\n")
    | &r.signature is None         = out.push_str (&format "{r.class_name}.{r.name} requires\n")
  it = sidecar.refinements.iter!
  loop
    Some r = it.next! else break
    out.push_str (&format "{r.type_name} refines {r.predicate} by {r.check}\n")
  it = sidecar.contracts.iter!
  loop
    Some c = it.next! else break
    out.push_str (&format "{c.function} {(clause_word c.ensures)} {c.predicate}\n")
  it = sidecar.macros.iter!
  loop
    Some name = it.next! else break
    out.push_str (&format "{name} macro\n")
  out

clause_word : bool -> &'static str
clause_word ensures =
  | ensures = "ensures"
  | _       = "requires"

pub read_sidecar : &str -> Sidecar
read_sidecar text =
  | (interface_version text).major > INTERFACE_MAJOR = Sidecar.new!
  | _                                                =
    edition = String.new!
    variants : Vec VariantRow = Vec.new!
    instances : Vec (String, String) = Vec.new!
    macros : Vec String = Vec.new!
    hashes : Vec (String, String) = Vec.new!
    rows = Vec.new!
    members = Vec.new!
    requirements = Vec.new!
    refinements = Vec.new!
    contracts = Vec.new!
    lazies : Vec String = Vec.new!
    exports : Vec String = Vec.new!
    it = text.lines!
    loop
      Some line = it.next! else break
      trimmed = line.trim!
      | trimmed.is_empty! or trimmed.starts_with '#' or trimmed.starts_with '|' = ()
      | fact_line trimmed is Some fact                                          =
        | fact is Fact.EditionLine named =
          edition = named
          ()
        | fact is Fact.VariantLine row   = variants.push row
        | fact is Fact.InstanceLine pair = instances.push pair
        | fact is Fact.MacroLine named   = macros.push named
        | fact is Fact.HashLine pair     = hashes.push pair
      | _                                                                       =
        | trimmed.strip_prefix "@lazy " is Some named =
          lazies.push $ named.trim!.to_string!
          ()
        | _                                           =
          | trimmed.strip_prefix "@export " is Some row =
            exports.push $ row.trim!.to_string!
            ()
          | _                                           =
            | contract_line trimmed is Some found =
              contracts.push found
              ()
            | _                                   =
              | refines_line trimmed is Some found =
                refinements.push found
                ()
              | _                                  =
                | required_line trimmed is Some found =
                  requirements.push found
                  ()
                | _                                   =
                  | trimmed.split_once " : " is Some halves =
                    rows.push (Published
                      name: halves.0.trim!.to_string!
                      judgement: halves.1.trim!.to_string!)
                    ()
                  | _                                       =
                    | trimmed.split_once ' ' is Some halves and halves.0.split_once '.' is Some path =
                      rows_kind = halves.1.trim!
                      | rows_kind == "field" or rows_kind == "method" = members.push (Member
                        owner: path.0.to_string!
                        name: path.1.to_string!
                        is_field: rows_kind == "field")
    Sidecar
      published: rows
      members: members
      requirements: requirements
      refinements: refinements
      contracts: contracts
      lazies: lazies
      exports: exports
      edition: edition
      variants: variants
      instances: instances
      macros: macros
      hashes: hashes

pub(crate) contract_line : &str -> Option crate.promise.Stated
contract_line line =
  halves = line.split_once ' '
  | halves.0.contains '.' or halves.1.contains " : " = None
  | halves.1.strip_prefix "requires " is Some rest   = Some (crate.promise.Stated
    function: halves.0.to_string!
    ensures: false
    predicate: rest.trim!.to_string!)
  | _                                                =
    rest = halves.1.strip_prefix "ensures "
    Some (crate.promise.Stated
      function: halves.0.to_string!
      ensures: true
      predicate: rest.trim!.to_string!)

pub(crate) refines_line : &str -> Option Refines
refines_line line =
  halves = line.split_once " refines "
  parts  = (halves.1.rsplit_once " by ")?
  | halves.0.contains ' ' or halves.0.contains '.' = None
  | _                                              = Some (Refines
    type_name: halves.0.to_string!
    predicate: parts.0.trim!.to_string!
    check: parts.1.trim!.to_string!)

pub(crate) required_line : &str -> Option Required
required_line line =
  halves = line.split_once ' '
  path   = halves.0.split_once '.'
  rest   = halves.1.trim!
  | rest == "requires" = Some (Required class_name: path.0.to_string! name: path.1.to_string! signature: None)
  | _                  =
    written = rest.strip_prefix "requires "
    Some (Required
      class_name: path.0.to_string!
      name: path.1.to_string!
      signature: Some $ written.trim!.to_string!)
```

`compare` reports a removal, a narrowing or a widening for each name in the older sidecar,
then each addition, then the contract changes. `contract_change` compares one function's
`requires` or `ensures` clauses: dropping a precondition or adding a postcondition is
compatible, and anything else breaks.

```voltaic
pub compare : &Sidecar -> &Sidecar -> Vec Change
compare before after =
  found = Vec.new!
  it = before.published.iter!
  loop
    Some row = it.next! else break
    | after.find (&row.name) is None     = found.push (Change.Removed $ row.name.clone!)
    | after.find (&row.name) is Some now =
      | now.judgement != row.judgement =
        | narrows (&row.judgement) $ &now.judgement = found.push (Change.Narrowed
          name: row.name.clone!
          before: row.judgement.clone!
          after: now.judgement.clone!)
        | _                                         = found.push (Change.Widened
          name: row.name.clone!
          before: row.judgement.clone!
          after: now.judgement.clone!)
      ()
  it = after.published.iter!
  loop
    Some row = it.next! else break
    | (before.find (&row.name)).is_none! = found.push (Change.Added $ row.name.clone!)
  found.extend (contract_changes before after)
  found

contract_changes : &Sidecar -> &Sidecar -> Vec Change
contract_changes before after =
  names : Vec String = Vec.new!
  it = before.contracts.iter!.chain after.contracts.iter!
  loop
    Some c = it.next! else break
    | not names.contains (&c.function) and (before.find (&c.function)).is_some! and (after.find (&c.function)).is_some! = names.push c.function.clone!
  found = Vec.new!
  it = names.iter!
  loop
    Some name = it.next! else break
    found.extend (contract_change before after name false)
    found.extend (contract_change before after name true)
  found

contract_change : &Sidecar -> &Sidecar -> &str -> bool -> Option Change
contract_change before after name ensures =
  was = clauses_of before name ensures
  now = clauses_of after name ensures
  | was == now = None
  | _          =
    looser   = now.iter!.all (c -> was.contains c)
    stronger = was.iter!.all (c -> now.contains c)
    verb =
      | looser and not stronger = "weakened"
      | stronger and not looser = "strengthened"
      | _                       = "changed"
    breaking =
      | ensures = not stronger
      | _       = not looser
    Some (Change.Contract
      name: name.to_string!
      clause: (clause_word ensures).to_string!
      verb: verb.to_string!
      before: shown_clauses $ was
      after: shown_clauses $ now
      breaking: breaking)

clauses_of : &Sidecar -> &str -> bool -> Vec String
clauses_of sidecar name ensures = ((sidecar.contracts.iter!.filter (c -> c.function == name and c.ensures == ensures)).map (c -> c.predicate.clone!)).collect!

shown_clauses : &[String] -> String
shown_clauses every =
  | every.is_empty! = "nothing".to_string!
  | _               = every.join " and "
```

An `Unwritten` is a published definition with no written signature, with the judgement and
the signature that would fix it; `unwritten` lists them, leaving out opaque definitions and
methods whose receiver is implicit. `breaking` counts the breaking changes. The tests cover
the demand, the round trip through text, each kind of change, and what a sidecar publishes.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Unwritten
  pub name      String
  pub inferred  String
  pub signature (Option String)
  pub span      voltaic_ast.Span

pub unwritten : &Report -> &crate.driver.Outcome -> Vec Unwritten
unwritten found outcome =
  missing = Vec.new!
  it = found.definitions.iter!
  loop
    Some definition = it.next! else break
    | definition.published and not definition.opaque and definition.written.is_none! and not definition.receiverless = missing.push (Unwritten
      name: definition.name.clone!
      inferred: judgement_of definition outcome
      signature: signature_of definition outcome
      span: definition.span)
  missing

pub breaking : &[Change] -> usize
breaking every = (every.iter!.filter (c -> c.is_breaking!)).count!

test "a published definition with a written signature satisfies the demand"
  program = (voltaic_parser.parse_source "pub loose : u64\nloose = 1\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  assert $ (unwritten (&found) $ &outcome).is_empty!

test "a published definition whose type is only inferred is reported"
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64 }}\npub across p = p.x\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  missing = unwritten (&found) $ &outcome
  assert_eq missing.len! 1 "wave 1 made the signature optional, so the demand now bites"
  assert_eq missing[0].name "across"

test "the report names the inferred judgement, so the fix can be pasted"
  program = (voltaic_parser.parse_source "scaled : u64 -> u64\nscaled n = n * 2\n\npub applied n = scaled n\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  missing = unwritten (&found) $ &outcome
  assert_eq missing.len! 1
  assert_eq missing[0].name "applied"
  assert_eq missing[0].inferred "u64 -> u64 @ n owned" "inferred from the call alone"
  assert_eq missing[0].signature (Some $ "u64 -> u64".to_string!) "a written mode has no surface, so the pasted fix is the type alone"

test "a field access on an unannotated binder does not determine the receiver"
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64 }}\npub across p = p.x\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  missing = unwritten (&found) $ &outcome
  assert (missing[0].inferred.contains "?") "rustc cannot infer this either; the signature is load-bearing"
  assert_eq missing[0].signature None "a hole has no Rust spelling, so there is no line to paste"

test "a method's suggested signature spells its receiver the way it is borrowed"
  program = (voltaic_parser.parse_source_accepting_self "data Point = Point {{ x : f64 }}\n\ninstance Point\n  pub depth self = self.x\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  missing = unwritten (&found) $ &outcome
  assert_eq missing.len! 1
  assert_eq missing[0].signature (Some $ "&Self -> f64".to_string!) "the owner by value would emit `Self`, which consumes the receiver"

test "an unsigned private definition is not reported"
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64 }}\nacross p = p.x\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  assert (unwritten (&found) $ &outcome).is_empty! "the demand is on the published surface only"

test "a signed private definition is not asked for anything"
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64 }}\nacross : &Point -> f64\nacross p = p.x\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  assert (unwritten (&found) $ &outcome).is_empty! "the demand is on the published surface only"

test "visibility reaches the inferred definition, which is what the demand reads"
  program = (voltaic_parser.parse_source "pub shown : u64\nshown = 1\nhidden : u64\nhidden = 2\n").expect "should parse"
  found   = crate.generate.walk $ &program
  assert ((found.find "shown").expect "shown").published
  assert $ not ((found.find "hidden").expect "hidden").published

test "the report would name the inferred judgement, so the fix can be pasted"
  shown = Unwritten
    name: "across".to_string!
    inferred: "&Point -> f64 @ p shared".to_string!
    signature: Some $ "&Point -> f64".to_string!
    span: (0, 6)
  assert_eq shown.inferred "&Point -> f64 @ p shared"
  assert_eq shown.signature (Some $ "&Point -> f64".to_string!)

test "a rendered sidecar starts with the header and nothing else when empty"
  shown = render_sidecar $ &Sidecar.new!
  assert_eq shown (format "{HEADER}\n")

test "a sidecar round-trips through render and read"
  mut original = Sidecar.new!
  original.published.push (Published name: "peek".to_string! judgement: "Option<char> @ it shared".to_string!)
  original.published.push (Published name: "bump".to_string! judgement: "Option<char> ! mut it @ it unique".to_string!)
  assert_eq (read_sidecar $ &render_sidecar (&original)) original

test "reading ignores the header and blank lines"
  text  = "{HEADER}\n\nwidth : f64\n\n"
  found = read_sidecar $ &text
  assert_eq found.len! 1
  assert_eq found.published[0].name "width"

test "reading a line with no separator skips it rather than guessing"
  found = read_sidecar "# header\nnot a signature line\n"
  assert $ found.is_empty!

test "a name appearing only in the newer sidecar is an addition, and additions are not breaking"
  before  = Sidecar.new!
  after   = read_sidecar "width : f64\n"
  changes = compare (&before) $ &after
  assert_eq changes.len! 1
  assert_eq changes[0] (Change.Added $ "width".to_string!)
  assert_eq (breaking $ changes.as_slice!) 0

test "a name appearing only in the older sidecar is a removal, and removals break"
  before  = read_sidecar "width : f64\n"
  after   = Sidecar.new!
  changes = compare (&before) $ &after
  assert_eq changes[0] (Change.Removed $ "width".to_string!)
  assert_eq (breaking $ changes.as_slice!) 1

test "a changed type is a narrowing carrying both sides"
  before  = read_sidecar "width : f64\n"
  after   = read_sidecar "width : f32\n"
  changes = compare (&before) $ &after
  assert_eq changes.len! 1
  assert_eq changes[0] (Change.Narrowed name: "width".to_string! before: "f64".to_string! after: "f32".to_string!)
  assert_eq (breaking $ changes.as_slice!) 1

test "a mode change alone is an API change, because `shared` to `owned` is one"
  before  = read_sidecar "take : u64 @ n shared\n"
  after   = read_sidecar "take : u64 @ n owned\n"
  changes = compare (&before) $ &after
  assert_eq changes.len! 1 "the type is identical and the API is not"
  assert_eq (breaking $ changes.as_slice!) 1

test "an effect row change alone is an API change"
  before = read_sidecar "run : ()\n"
  after  = read_sidecar "run : () ! io\n"
  assert_eq (breaking $ (compare (&before) $ &after).as_slice!) 1

test "a parameter that asks for less is a widening, and widenings are not breaking"
  before  = read_sidecar "eat : &str -> Cursor -> bool @ s shared, self unique\n"
  after   = read_sidecar "eat : &str -> Cursor -> bool @ s shared, self shared\n"
  changes = compare (&before) $ &after
  assert_eq changes.len! 1
  assert_eq changes[0].name! "eat"
  assert (changes[0].to_string!.starts_with "widened  eat") "unique to shared asks the caller for less"
  assert_eq (breaking $ changes.as_slice!) 0

test "the same parameter asking for more is a narrowing"
  before  = read_sidecar "eat : &str -> Cursor -> bool @ s shared, self shared\n"
  after   = read_sidecar "eat : &str -> Cursor -> bool @ s shared, self unique\n"
  changes = compare (&before) $ &after
  assert $ changes[0].to_string!.starts_with "narrowed eat"
  assert_eq (breaking $ changes.as_slice!) 1

test "a shrinking row is a widening, a growing one a narrowing"
  wide   = read_sidecar "run : () ! io + fail String\n"
  narrow = read_sidecar "run : () ! io\n"
  assert (not (compare (&wide) $ &narrow)[0].is_breaking!) "the caller now handles fewer effects"
  assert $ (compare (&narrow) $ &wide)[0].is_breaking!

test "a widened row with a narrowed mode is a narrowing"
  before = read_sidecar "run : u64 -> () ! io @ n shared\n"
  after  = read_sidecar "run : u64 -> () @ n owned\n"
  assert (compare (&before) $ &after)[0].is_breaking! "one narrowing part makes the change breaking"

test "a judgement reads into its type, row and modes"
  read = Judgement.read "&str -> Cursor -> bool ! none + mut self @ s shared, self unique"
  assert_eq read.ty "&str -> Cursor -> bool"
  assert_eq (read.row.join "|") "none|mut it"
  assert_eq read.modes.len! 2
  assert_eq read.modes[1].0 "it"
  assert_eq read.modes[1].1 "unique"

test "a judgement spelled with the receiver's value name reads the same as the old spelling"
  now = Judgement.read "&str -> Cursor -> bool ! none + mut it @ s shared, it unique"
  was = Judgement.read "&str -> Cursor -> bool ! none + mut self @ s shared, self unique"
  assert_eq now was

test "an unchanged sidecar compares as no changes at all"
  text = "width : f64\nheight : f64\n"
  assert $ (compare (&read_sidecar text) $ &read_sidecar text).is_empty!

test "comparison reports removals before additions, so a rename reads as both"
  before  = read_sidecar "old : u64\n"
  after   = read_sidecar "new : u64\n"
  changes = compare (&before) $ &after
  assert_eq changes.len! 2
  assert_eq changes[0].name! "old"
  assert_eq changes[1].name! "new"

test "a sidecar is built from a report in source order"
  program = (voltaic_parser.parse_source "first : u64\nfirst = 1\nsecond : u64\nsecond = 2\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  built   = of_report (&found) $ &outcome
  assert_eq built.len! 2
  assert_eq built.published[0].name "first" "source order, not hash order"
  assert_eq built.published[1].name "second"
  assert_eq built.published[0].judgement "u64"

test "a judgement carries the modes, not only the type"
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64 }}\nacross : &Point -> f64\nacross p = p.x\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  built   = of_report (&found) $ &outcome
  assert_eq built.published[0].judgement "&Point -> f64 @ p shared" "a mode change is an API change, so the mode is in the sidecar"

test "rendering is byte-identical across two runs of the same report"
  program = (voltaic_parser.parse_source "a : u64\na = 1\n").expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  assert_eq (render_sidecar $ &of_report (&found) (&outcome)) (render_sidecar $ &of_report (&found) (&outcome)) "no timestamps, no hashes, no paths"

test "a sidecar publishes a declaration's members, so another crate can read them"
  source  = "data Point = Point {{ x : f64, y : f64 }}\n\nacross : &Point -> f64\nacross p = p.x\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  sidecar = of_report (&found) $ &outcome
  assert $ sidecar.declares "Point"
  assert $ (sidecar.member "Point" "x").is_some_and (m -> m.is_field)
  assert $ (sidecar.member "Point" "z").is_none!

test "an instance method is published as a method, not a field"
  source  = "data Cursor = Cursor {{ pos : usize }}\n\ninstance Cursor\n  pub depth : &Self -> usize\n  depth it = 1\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  sidecar = of_report (&found) $ &outcome
  assert $ (sidecar.member "Cursor" "pos").is_some_and (m -> m.is_field)
  assert $ (sidecar.member "Cursor" "depth").is_some_and (m -> not m.is_field)

test "the members survive a round trip through the text"
  source  = "data Point = Point {{ x : f64, y : f64 }}\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  written = render_sidecar $ &of_report (&found) (&outcome)
  read    = read_sidecar $ &written
  assert $ read.declares "Point"
  assert $ (read.member "Point" "y").is_some_and (m -> m.is_field)

test "an opaque definition is left out of the sidecar, and its neighbours are not"
  source  = "@voltaic::opaque\npub hidden : u64\nhidden = 1\n\npub shown : u64\nshown = 2\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  sidecar = of_report (&found) $ &outcome
  assert (sidecar.find "hidden").is_none! "doc 87 §11: opaque keeps the judgement out of the published set"
  assert $ (sidecar.find "shown").is_some!

test "an unsigned opaque definition is not asked for a signature"
  source  = "data Point = Point {{ x : f64 }}\n\n@voltaic::opaque\npub across p = p.x\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  assert (unwritten (&found) $ &outcome).is_empty! "an opaque definition publishes no type, so there is none to demand"

test "a Rust attribute is not opacity"
  source  = "@inline\npub shown : u64\nshown = 2\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  assert $ ((of_report (&found) $ &outcome).find "shown").is_some!

test "a class publishes each requirement with its written signature"
  source  = "class Shape\n  area : &Self -> f64\n  const SIDES : u32\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  written = render_sidecar $ &of_report (&found) (&outcome)
  assert (written.contains "Shape.area requires &self -> f64\n") "{written}"
  assert (written.contains "Shape.SIDES requires\n") "a requirement with no head is published bare: {written}"

test "requirements survive a round trip, and are not read as judgements"
  text = "{HEADER}\nShape.area requires &self -> f64\nShape.SIDES requires\n"
  read = read_sidecar $ &text
  assert read.is_empty! "a requirement line is not a published definition"
  assert_eq read.requirements.len! 2
  assert_eq read.requirements[0].signature (Some $ "&self -> f64".to_string!)
  assert_eq read.requirements[1].signature None
  assert_eq (render_sidecar $ &read) text

test "a bounded requirement publishes its bounds"
  source  = "class Render\n  shown : Display a => a -> String\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  found   = crate.generate.walk $ &program
  outcome = crate.driver.solve_with (&found.store) (&found.known)
  written = render_sidecar $ &of_report (&found) (&outcome)
  assert (written.contains "Render.shown requires Display a => a -> String\n") "{written}"

test "a sidecar with no declarations declares nothing, rather than everything"
  read = read_sidecar "# voltaic 2 signature sidecar\nf : u64 -> u64\n"
  assert $ not read.declares "Point"
  assert $ (read.member "Point" "x").is_none!
  assert_eq read.len! 1
```
