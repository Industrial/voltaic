# Declarations

Before any expression is typed, Lattice reads what a program declares: the fields of
each type, the methods of each instance, the requirements of each class, type aliases,
and the contracts stated on functions. A `Declarations` holds all of it, together with
what a dependency's signatures add, and answers the lookups the constraint walk and the
solver make: what type a field has, whether a name is a method, what an alias expands
to. What a dependency's sidecar contributes is
[doc 112 §3](<../../../docs/112 - 114 - Dependency Signatures.md#3-what-is-imported-and-what-is-opaque>);
a class as a list of requirements is
[doc 96 leaf 1](<../../../docs/96 - 98 - Structural Classes.md#leaf-1--class-as-a-requirement-list>).

```voltaic
import crate::annotation
import crate::ty::Ty
```

A `MemberKind` says whether a member is a field, a method or a constant, and a `Member`
is one member of a type, with its type.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data MemberKind
  = Field
  | Method
  | Constant

@derive Debug Clone PartialEq Eq
pub data Member
  pub owner String
  pub name  String
  pub ty    Ty
  pub kind  MemberKind
```

A `Requirement` is one thing a class asks of an instance: a method, with the signature
head the class states for it, or an associated constant. A requirement with a default
need not be written. `Requirement::of_class` reads them from a class declaration.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Requirement
  pub class_name String
  pub name       String
  pub head       (Option SignatureHead)
  pub defaulted  bool

pub Requirement::of_class : &ClassDecl -> Vec Self
Requirement::of_class c =
  mut found = Vec::new ()
  mut it = c.members.iter ()
  loop
    Some member = it.next () else break
    | member is ClassMember::Method f                       =
      stated = c.heads.iter ().rev ().find (\pair -> pair.0 == f.name.text)
      found.push (Requirement {
        class_name = c.name.text.clone (),
        name = f.name.text.clone (),
        head = stated.map (\pair -> pair.1.clone ()),
        defaulted = !f.clauses.is_empty (),
      })
      ()
    | member is ClassMember::AssocConst { name, value, .. } =
      found.push (Requirement {
        class_name = c.name.text.clone (),
        name = name.text.clone (),
        head = None,
        defaulted = value.is_some (),
      })
      ()
    | member is ClassMember::AssocType { .. }               = ()
  found
```

An `Alias` is a `type` declaration, with its parameters when it is a synonym that takes
arguments.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Alias
  pub name   String
  pub ty     Ty
  pub params (Vec String)
```

`Declarations` holds the members and requirements, the declared types and aliases, the
higher-kinded classes, and what came from elsewhere: the fallible functions, the
refinement types and stated contracts, the signatures of external functions with their
type variables, the `From` conversions, the dependencies, the members of foreign types,
each generic type's parameters, and which type implements which trait. Its methods:

- `alias` and `synonym` look up an alias with no parameters, or with a given number;
- `field_at` is a field's type at the receiver's type arguments, and `foreign_method_at`
  a foreign method's; `foreign_scheme` is a foreign method's member scheme, a row whose
  type is an arrow from the receiver
  ([doc 112 §14](<../../../docs/112 - 114 - Dependency Signatures.md#14-member-schemes-deref-and-the-default-std-import-623-2026-12-23>));
- `expand` replaces every alias in a type with its definition;
- `member`, `kind_of`, `is_field`, `is_method` and `members_of` read the members, a
  local declaration first, then a foreign one;
- `requires`, `satisfies` and `missing` say what a class requires, and whether a type
  provides all of it.

```voltaic
@derive Debug Clone Default
pub data Declarations
  pub members      (Vec Member)
  pub requirements (Vec Requirement)
  pub types        (Vec String)
  pub aliases      (Vec Alias)
  pub kinded       (Vec String)
  pub fallible     (Vec (String, u8))
  pub refinements  (Vec crate::contract::Checked)
  pub external     (Vec (String, Ty, Vec String))
  pub contracts    (Vec crate::promise::Stated)
  pub conversions  (Vec (String, String))
  pub dependencies (Vec String)
  pub foreign      (Vec Member)
  pub generics     (Vec (String, Vec String))
  pub implements   (Vec (String, String))

  pub alias : &str -> Option (&Ty)
  alias name =
    mut each = aliases.iter ()
    loop
      Some held = each.next () else break
      | held.name == name && held.params.is_empty () =
        return Some $ &held.ty
    None

  pub synonym : &str -> usize -> Option (&Alias)
  synonym name arity = aliases.iter ().find (\held -> held.name == name && arity > 0 && held.params.len () == arity)

  pub field_at : &Self -> &str -> &str -> &[Ty] -> Option Ty
  field_at owner name args =
    declared = (it.member owner name)?
    | !members.iter ().any (\m -> m.owner == owner && m.name == name) && declared.is_arrow () =
      return None

    | !members.iter ().any (\m -> m.owner == owner && m.name == name) =
      return ~placed declared args
    Some held = generics.iter ().find (\w -> w.0 == owner) else return Some $ declared.clone ()
    | held.1.len () != args.len () =
      return Some $ declared.clone ()
    Some $ it.expand (&instantiated declared (held.1.as_slice ()) args)

  pub expand : &Self -> &Ty -> Ty
  expand t = expand_within t it $ Vec::new ()

  pub is_higher_kinded : &str -> bool
  is_higher_kinded class_name = kinded.iter ().any (\k -> k == class_name)

  pub constructors_of : &voltaic_ast::Signature -> Vec String
  constructors_of sig = crate::kind::constructor_variables sig (kinded.as_slice ())

  pub knows : &str -> bool
  knows name = types.iter ().any (\t -> t == name)

  pub member : &str -> &str -> Option (&Ty)
  member owner name = ((members.iter ().chain (foreign.iter ())).find (\m -> m.owner == owner && m.name == name)).map (\m -> &m.ty)

  pub foreign_method_at : &Self -> &str -> &str -> &[Ty] -> Option Ty
  foreign_method_at owner name args = ((it.foreign_method owner name).filter (\declared -> !declared.is_arrow ())).and_then (\declared -> placed declared args)

  pub foreign_scheme : &str -> &str -> Option (&Ty)
  foreign_scheme owner name = (it.foreign_method owner name).filter (\declared -> declared.is_arrow ())

  pub foreign_method : &str -> &str -> Option (&Ty)
  foreign_method owner name = (foreign.iter ().find (\m -> m.owner == owner && m.name == name)).map (\m -> &m.ty)

  pub kind_of : &str -> &str -> Option MemberKind
  kind_of owner name = ((members.iter ().chain (foreign.iter ())).find (\m -> m.owner == owner && m.name == name)).map (\m -> m.kind)

  pub is_field : &str -> &str -> bool
  is_field owner name = it.kind_of owner name == Some MemberKind::Field

  pub is_method : &str -> &str -> bool
  is_method owner name = it.kind_of owner name == Some MemberKind::Method

  pub members_of : &str -> Vec (&Member)
  members_of owner = (members.iter ().filter (\m -> m.owner == owner)).collect ()

  pub requires : &str -> Vec (&Requirement)
  requires class_name = (requirements.iter ().filter (\r -> r.class_name == class_name)).collect ()

  pub satisfies : &str -> &str -> bool
  satisfies owner class_name = !(it.requires class_name).is_empty () && (it.missing owner class_name).is_empty ()

  pub missing : &Self -> &str -> &str -> Vec String
  missing owner class_name =
    mut absent = Vec::new ()
    mut each = (it.requires class_name).into_iter ()
    loop
      Some requirement = each.next () else break
      | !requirement.defaulted && (it.member owner (&requirement.name)).is_none () = absent.push (requirement.name.clone ())
    absent

  pub len : usize
  len = members.len ()

  pub is_empty : bool
  is_empty = members.is_empty ()
```

`Declarations::empty` is the starting point of a collection.

```voltaic
pub Declarations::empty : Self
Declarations::empty = Declarations {
  members = Vec::new (),
  requirements = Vec::new (),
  types = Vec::new (),
  aliases = Vec::new (),
  kinded = Vec::new (),
  fallible = Vec::new (),
  refinements = Vec::new (),
  external = Vec::new (),
  contracts = Vec::new (),
  conversions = Vec::new (),
  dependencies = Vec::new (),
  foreign = Vec::new (),
  generics = Vec::new (),
  implements = Vec::new (),
}
```

`placed` reads a foreign member's declared type at the receiver's type arguments. A
dependency's signatures name the receiver's parameters `a`, `b` and so on by position,
so `position_of` maps a one-letter name to its index. A trailing parameter the receiver
does not supply is dropped when it is defaulted, and any other gap answers nothing, as
does a type that keeps a variable inside one name (`hides`), which Lattice could not
substitute.

```voltaic
pub placed : &Ty -> &[Ty] -> Option Ty
placed t args =
  Ty::Con {
    name,
    args = inner,
    ..
  } = t else return Some $ t.clone ()
  | inner.is_empty () && position_of name is Some at =
    return ~(args.get at).cloned ()

  | hides name =
    return None
  mut mapped = Vec::new ()
  mut at     = 0
  loop
    | !(at < inner.len ()) =
      break

    | placed (&inner[at]) args is Some held =
      mapped.push held
      at += 1
      continue

    | at > 0 && is_named name && inner[at..inner.len ()].iter ().all (\rest -> is_beyond rest args) =
      break
    return None
  Some $ Ty::applied name mapped

position_of : &str -> Option usize
position_of name =
  mut letters = name.chars ()
  first       = letters.next ()?
  | letters.next ().is_some () || !first.is_ascii_lowercase () =
    return None
  Some $ first as usize - 'a' as usize

is_beyond : &Ty -> &[Ty] -> bool
is_beyond t args =
  | t is Ty::Con { name, args = inner, .. } = inner.is_empty () && (position_of name).is_some_and (\at -> at >= args.len ())
  | _                                       = false

hides : &str -> bool
hides name = is_named name && (name.split is_separator).any (\word -> (position_of word).is_some ())

is_separator : char -> bool
is_separator c = !(c.is_alphanumeric () || c == '_')

is_named : &str -> bool
is_named name = name != crate::ty::ARROW && name != crate::ty::TUPLE && name != "&" && name != "&mut"
```

`instantiated` replaces a generic type's parameters with its arguments in a member's
type, including inside a name such as an associated type, which `respelled` rewrites
word by word. A parameter applied to arguments becomes the argument applied to them.
`expand_within` expands aliases and synonyms, and tracks the names on the current path
so a cyclic alias stops.

```voltaic
instantiated : &Ty -> &[String] -> &[Ty] -> Ty
instantiated t generics args =
  Ty::Con {
    name,
    args = inner,
    ..
  } = t else return t.clone ()
  mapped : Vec Ty = (inner.iter ().map (\a -> instantiated a generics args)).collect ()
  Some at = generics.iter ().position (\g -> g == name) else return Ty::applied (&respelled name generics args) mapped
  | mapped.is_empty () =
    return args[at].clone ()

  | &args[at] is Ty::Con { name = head, args = rest, .. } =
    mut all = rest.clone ()
    all.extend mapped
    return Ty::applied head all

  | &args[at] is Ty::Hole v =
    return Ty::apply (*v) mapped
  Ty::applied name mapped

respelled : &str -> &[String] -> &[Ty] -> String
respelled name generics args =
  mut out    = String::new ()
  mut word   = String::new ()
  mut quoted = false
  mut it = name.chars ()
  loop
    Some c = it.next () else break
    | c.is_alphanumeric () || c == '_' =
      word.push c
      continue
    out.push_str (&respelled_word (&word) quoted generics args)
    word.clear ()
    quoted := c == '\''
    out.push c
  out.push_str (&respelled_word (&word) quoted generics args)
  out

respelled_word : &str -> bool -> &[String] -> &[Ty] -> String
respelled_word word quoted generics args =
  | !quoted && generics.iter ().position (\g -> g == word) is Some at && args[at].holes ().is_empty () =
    return args[at].to_string ()
  word.to_string ()

expand_within : &Ty -> &Declarations -> Vec String -> Ty
expand_within t known seen =
  | t is Ty::Con { name, args, .. } =
    | args.is_empty () && !seen.contains name && known.alias name is Some defined =
      mut deeper = seen.clone ()
      deeper.push (name.clone ())
      return expand_within defined known deeper

    | !seen.contains name && known.synonym name (args.len ()) is Some defined =
      mut deeper = seen.clone ()
      deeper.push (name.clone ())
      body = instantiated (&defined.ty) (defined.params.as_slice ()) $ args.as_slice ()
      return expand_within (&body) known deeper
    Ty::applied name ((args.iter ().map (\a -> expand_within a known $ seen.clone ())).collect ())
  | _                               = t.clone ()
```

`collect_with` collects a program and adds what its dependencies declare: external
signatures, conversions, dependencies, implementations, fallible functions, and the
members of every type the program does not declare itself
([doc 92 §15](<../../../docs/92 - 94 - The Lattice Crate.md#15-requirement-types-declared-in-another-file-industrialvoltaic624-2026-12-22>)).

```voltaic
pub collect_with : &Program -> &Declarations -> Declarations
collect_with program imported =
  mut found = collect program
  found.external.extend (imported.external.iter ().cloned ())
  found.conversions.extend (imported.conversions.iter ().cloned ())
  found.dependencies.extend (imported.dependencies.iter ().cloned ())
  found.implements.extend (imported.implements.iter ().cloned ())
  found.fallible.extend (imported.fallible.iter ().cloned ())
  mut it = imported.members.iter ()
  loop
    Some m = it.next () else break
    | !found.knows (&m.owner) && (found.member (&m.owner) (&m.name)).is_none () = found.foreign.push (m.clone ())
  mut it = imported.foreign.iter ()
  loop
    Some m = it.next () else break
    | !found.knows (&m.owner) && (found.member (&m.owner) (&m.name)).is_none () = found.foreign.push (m.clone ())
  found
```

`collect` reads a program's own declarations: the higher-kinded classes first, then the
fields of every record and tuple constructor, each class's requirements, the methods
with written return types and the constants of every instance not of a higher-kinded
class, and the aliases. It ends with the program's refinement types and stated
contracts. The tests after it cover collection, alias expansion, and reading imported
signatures and members, with `imported_probe` as a dependency's declarations.

```voltaic
pub collect : &Program -> Declarations
collect program =
  mut found = Declarations::empty ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Class c && crate::kind::is_higher_kinded c = found.kinded.push (c.name.text.clone ())
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Data d         =
      found.types.push (d.name.text.clone ())
      | !d.generics.is_empty () = found.generics.push (d.name.text.clone (), d.generics.clone ())
      mut it1 = d.constructors.iter ()
      loop
        Some constructor = it1.next () else break
        | &constructor.fields is ConstructorFields::Record fields =
          mut it2 = fields.iter ()
          loop
            Some field = it2.next () else break
            found.members.push (Member {
              owner = d.name.text.clone (),
              name = field.name.text.clone (),
              ty = annotation::read $ &field.ty,
              kind = MemberKind::Field,
            })
          ()
        | &constructor.fields is ConstructorFields::Tuple every   =
          mut it2 = every.iter ().enumerate ()
          loop
            Some pair = it2.next () else break
            found.members.push (Member {
              owner = d.name.text.clone (),
              name = (format! \-> "{pair.0}").to_string (),
              ty = annotation::read pair.1,
              kind = MemberKind::Field,
            })
          ()
        | &constructor.fields is ConstructorFields::Unit          = ()
      ()
    | item is Item::Class c        =
      found.types.push (c.name.text.clone ())
      found.requirements.extend (Requirement::of_class c)
      ()
    | item is Item::Instance block =
      owner  = block.target.head.text.clone ()
      kinded = block.r#class.as_ref ().is_some_and (\named -> found.is_higher_kinded (&named.head.text))
      mut it1 = block.members.iter ()
      loop
        Some member = it1.next () else break
        | !kinded && member is ClassMember::Method f && f.sig.ret.as_ref () is Some written = found.members.push (Member {
          owner = owner.clone (),
          name = f.name.text.clone (),
          ty = annotation::read written,
          kind = MemberKind::Method,
        })

        | !kinded && member is ClassMember::AssocConst { name, ty, .. } = found.members.push (Member {
          owner = owner.clone (),
          name = name.text.clone (),
          ty = annotation::read ty,
          kind = MemberKind::Constant,
        })
      ()
    | item is Item::Type a         =
      params : Vec String =
        | a.owner.is_none () && a.generics.as_ref ().is_some_and (\g -> !g.starts_with '<') = (a.generics.iter ().flat_map (\g -> g.split_whitespace ().map str::to_string)).collect ()
        | _                                                                                 = Vec::new ()
      found.aliases.push (Alias {
        name = a.name.text.clone (),
        ty = annotation::read $ &a.ty,
        params,
      })
      ()
    | _                            = ()
  found.refinements.extend ((crate::contract::checked_types program).into_iter ().filter_map (\r -> r.ok ()))
  found.contracts.extend (crate::promise::stated_contracts program)
  found

test "a data declaration's fields are fields, and an instance's methods are methods"
  source  = "data Cursor = Cursor {{ src : String, pos : usize }}\n\ninstance Cursor\n  bump : &mut Self -> usize\n  bump it = it.pos\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert! \-> found.is_field "Cursor" "pos"
  assert! \-> found.is_field "Cursor" "src"
  assert! \-> found.is_method "Cursor" "bump"
  assert! \-> !found.is_field "Cursor" "bump"
  assert! \-> !found.is_method "Cursor" "pos"

test "a name the solver has never seen is neither a field nor a method"
  found = Declarations::empty ()
  assert_eq! \-> found.kind_of "Cursor" "pos" \-> None
  assert! \-> !found.is_field "Cursor" "pos"
  assert! \-> !found.is_method "Cursor" "pos"

test "a tuple field is a field, addressed by its index"
  source  = "data Pair = Pair u64 u64\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert! \-> found.is_field "Pair" "0"
  assert! \-> found.is_field "Pair" "1"
  assert_eq! \-> found.kind_of "Pair" "2" \-> None

test "a type alias is recorded and expands to its definition"
  source  = "type Depth = f64\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert_eq! \-> found.alias "Depth" \-> Some $ &Ty::named "f64"
  assert_eq! \-> found.expand (&Ty::named "Depth") \-> Ty::named "f64"

test "a name with no alias expands to itself"
  found = Declarations::empty ()
  assert_eq! \-> found.expand (&Ty::named "u64") \-> Ty::named "u64"

test "an alias inside an applied type is expanded too"
  source  = "type Depth = f64\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  written = Ty::applied "Vec" (vec! \-> Ty::named "Depth")
  assert_eq! \-> (found.expand (&written)).to_string () \-> "Vec<f64>"

test "a chain of aliases expands all the way down"
  source  = "type Depth = Fathoms\ntype Fathoms = f64\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert_eq! \-> found.expand (&Ty::named "Depth") \-> Ty::named "f64"

test "the same alias twice in one type expands both times"
  source  = "type Depth = f64\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  written = Ty::arrow (Ty::named "Depth") (Ty::named "Depth")
  assert_eq! \-> (found.expand (&written)).to_string () \-> "f64 -> f64" \-> "the cycle guard is per-path, not per-type"

test "a cyclic alias stops rather than looping"
  source  = "type Loop = Loop\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert_eq! \-> found.expand (&Ty::named "Loop") \-> Ty::named "Loop" \-> "rustc rejects the cycle; Lattice only has to terminate"

test "a newtype is not an alias, because it is a distinct type"
  source  = "newtype Meters = Meters f64\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert_eq! \-> found.alias "Meters" \-> None
  assert_eq! \-> found.member "Meters" "0" \-> Some $ &Ty::named "f64"

test "a record's fields become members of its type"
  source  = "data Point = Point {{ x : f64, y : f64 }}\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert! \-> found.knows "Point"
  assert_eq! \-> found.member "Point" "x" \-> Some $ &Ty::named "f64"
  assert_eq! \-> found.member "Point" "y" \-> Some $ &Ty::named "f64"
  assert_eq! \-> found.member "Point" "z" \-> None

test "a tuple constructor's fields are numbered"
  source  = "data Tag = Tag String\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert_eq! \-> found.member "Tag" "0" \-> Some $ &Ty::named "String"

test "a unit constructor contributes a type and no members"
  source  = "data Closed = Closed\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert! \-> found.knows "Closed"
  assert! \-> found.is_empty ()

test "a class's methods become its requirements"
  source  = "class Shape\n  area : &Self -> f64\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = collect $ &program
  assert_eq! \-> (found.requires "Shape").len () \-> 1
  assert_eq! \-> (found.requires "Shape")[0].name \-> "area"

test "an unknown type is not known"
  found = Declarations::empty ()
  assert! \-> !found.knows "Nothing"
  assert! \-> found.is_empty ()

test "satisfaction is false for a class nobody declared"
  found = Declarations::empty ()
  assert! \-> !found.satisfies "Square" "Shape"

@cfg test
imported_probe : Declarations
imported_probe =
  mut found = Declarations::empty ()
  found.external.push ("probe::parse".to_string (), crate::annotation::from_text "&str -> Option<u64>", Vec::new ())
  found.external.push ("probe::wrap".to_string (), crate::annotation::from_text "a -> Vec<a>", vec! \-> "a".to_string ())
  found.members.push (Member {
    owner = "Point".to_string (),
    name = "x".to_string (),
    ty = Ty::named "f64",
    kind = MemberKind::Field,
  })
  found

test "a call into a dependency takes the type its imported signature declares"
  program = (voltaic_parser::parse_source "read s = probe::parse s\n").expect "should parse"
  found   = crate::generate::walk_with (&program) (&imported_probe ())
  outcome = crate::driver::solve_with (&found.store) (&found.known)
  read    = (found.find "read").expect "read"
  assert_eq! \-> (read.judged (&outcome)).to_string () \-> "&str -> Option<u64>"

test "without the import the same call stays a fresh hole"
  program = (voltaic_parser::parse_source "read s = probe::parse s\n").expect "should parse"
  found   = crate::generate::walk $ &program
  outcome = crate::driver::solve_with (&found.store) (&found.known)
  read    = (found.find "read").expect "read"
  assert! \-> (read.judged (&outcome)).to_string ().contains "?"

test "an imported generic signature is instantiated afresh at every use"
  program = (voltaic_parser::parse_source "flag b = probe::wrap (b && true)\n\ntext s = probe::wrap (probe::parse s)\n").expect "should parse"
  found   = crate::generate::walk_with (&program) (&imported_probe ())
  outcome = crate::driver::solve_with (&found.store) (&found.known)
  assert_eq! \-> (((found.find "flag").expect "flag").judged (&outcome)).to_string () \-> "bool -> Vec<bool>"
  assert_eq! \-> (((found.find "text").expect "text").judged (&outcome)).to_string () \-> "&str -> Vec<Option<u64>>"

test "an imported field is known on its owner, and a local declaration of the owner wins"
  program = (voltaic_parser::parse_source "data Point = Point {{ x : u8 }}\n").expect "should parse"
  local   = collect_with (&program) $ &imported_probe ()
  assert_eq! \-> local.member "Point" "x" \-> Some $ &Ty::named "u8"
  empty   = (voltaic_parser::parse_source "f : u8\nf = 1\n").expect "should parse"
  foreign = collect_with (&empty) $ &imported_probe ()
  assert_eq! \-> foreign.member "Point" "x" \-> Some $ &Ty::named "f64"
  assert! \-> foreign.members.is_empty ()

test "an imported field is not published as a member of the file that reads it"
  program = (voltaic_parser::parse_source "across p = p.x\n").expect "should parse"
  found   = crate::generate::walk_with (&program) (&imported_probe ())
  outcome = crate::driver::solve_with (&found.store) (&found.known)
  sidecar = crate::sidecar::of_report (&found) (&outcome)
  assert! \-> !(crate::sidecar::render_sidecar $ &sidecar).contains "Point.x"

test "a dependency type's method takes its imported return type, read as a field or called"
  mut imported = imported_probe ()
  imported.external.push ("probe::origin".to_string (), crate::annotation::from_text "() -> Point", Vec::new ())
  imported.foreign.push (Member {
    owner = "Point".to_string (),
    name = "norm".to_string (),
    ty = Ty::named "f64",
    kind = MemberKind::Method,
  })
  program = (voltaic_parser::parse_source "read u = (probe::origin ()).norm + u\n\ncalled u = .norm (probe::origin ()) + u\n").expect "should parse"
  found   = crate::generate::walk_with (&program) (&imported)
  outcome = crate::driver::solve_with (&found.store) (&found.known)
  assert_eq! \-> (((found.find "read").expect "read").judged (&outcome)).to_string () \-> "f64 -> f64"
  assert_eq! \-> (((found.find "called").expect "called").judged (&outcome)).to_string () \-> "f64 -> f64"
  assert! \-> found.known.is_method "Point" "norm"

test "an imported member is read at the receiver's arguments, by position"
  one = vec! \-> Ty::named "u8"
  two = vec! \-> Ty::named "u8" \-> Ty::named "String"
  assert_eq! \-> placed (&crate::annotation::from_text "Option<&b>") $ two.as_slice () \-> Some $ crate::annotation::from_text "Option<&String>"
  assert_eq! \-> placed (&crate::annotation::from_text "a") $ one.as_slice () \-> Some $ Ty::named "u8"
  assert_eq! \-> placed (&crate::annotation::from_text "usize") $ &[] \-> Some $ Ty::named "usize"

test "a defaulted trailing parameter the receiver does not write is dropped, and any other missing one refuses"
  one = vec! \-> Ty::named "u8"
  assert_eq! \-> placed (&crate::annotation::from_text "std::vec::IntoIter<a, b>") $ one.as_slice () \-> Some $ crate::annotation::from_text "std::vec::IntoIter<u8>"
  assert_eq! \-> placed (&crate::annotation::from_text "&b") $ one.as_slice () \-> None
  assert_eq! \-> placed (&crate::annotation::from_text "(a, b)") $ one.as_slice () \-> None

test "a variable inside a type Lattice keeps as one name is not read past"
  one = vec! \-> Ty::named "u8"
  assert_eq! \-> placed (&crate::annotation::from_text "&[a]") $ one.as_slice () \-> None
```
