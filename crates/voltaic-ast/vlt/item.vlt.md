# Items

A `Program` is the items of one file, the comments after the last one, the argument labels
the file declares, and its unit dimensions. `Item` is every top-level declaration, and the
rest of this file is the declaration types it wraps.

```voltaic
import crate::{Block, Expr, Ident, Pattern, TypeExpr}

@derive Debug Clone PartialEq Eq
pub data Program
  pub items    (Vec Item)
  pub span     Span
  pub trailing (Vec Trivia)
  pub labels   (Vec ArgLabel)
  pub units    (Vec crate::Dimension)

@derive Debug Clone PartialEq Eq
pub data ArgLabel
  pub name Ident
  pub span Span
```

`Item::span` and `leading`, further down, read the span and the comments above any item
without matching on its kind.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Item
  = Fn FnDecl
  | Data DataDecl
  | Type TypeAlias
  | Class ClassDecl
  | Instance InstanceDecl
  | Errors ErrorsDecl
  | Test TestDecl
  | Import ImportDecl
  | Module ModuleDecl
  | Const ConstDecl
  | InlineRust InlineRust
  | Extern ExternBlock
  | PatternSynonym PatternSynonym
  | OperatorDecl OperatorDecl
  | UnitDecl crate::UnitDecl

  pub span : Span
  span =
    | it is Item::UnitDecl u       = u.span
    | it is Item::Fn f             = f.span
    | it is Item::Data d           = d.span
    | it is Item::Type a           = a.span
    | it is Item::Class c          = c.span
    | it is Item::Instance i       = i.span
    | it is Item::Errors e         = e.span
    | it is Item::Test t           = t.span
    | it is Item::Import i         = i.span
    | it is Item::Module m         = m.span
    | it is Item::Const c          = c.span
    | it is Item::InlineRust r     = r.span
    | it is Item::Extern e         = e.span
    | it is Item::PatternSynonym p = p.span
    | it is Item::OperatorDecl o   = o.span
```

`ClassDecl` is a `class` with its parameters, superclasses and members, and the signature
heads of its members by name, which an instance member borrows. A `ClassMember` is an
associated type, an associated constant or a method. A `Clause` is one equation of a
function: its parameters as patterns, a `ClauseBody`, its `where` entries and the
refinements on its parameters.

```voltaic
@derive Debug Clone PartialEq Eq
pub data ClassDecl
  pub name       Ident
  pub params     (Vec Ident)
  pub supers     (Vec Ident)
  pub members    (Vec ClassMember)
  pub heads      (Vec (String, SignatureHead))
  pub visibility Visibility
  pub is_unsafe  bool
  pub span       Span
  pub leading    (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data ClassMember
  = AssocType
    name     Ident
    generics (Option String)
    value    (Option TypeExpr)
    leading  (Vec Trivia)
  | AssocConst
    name       Ident
    ty         TypeExpr
    value      (Option Expr)
    visibility Visibility
    leading    (Vec Trivia)
  | Method FnDecl

@derive Debug Clone PartialEq Eq
pub data Clause
  pub patterns    (Vec Pattern)
  pub body        ClauseBody
  pub wheres      (Vec crate::Stmt)
  pub span        Span
  pub trailing    (Option Trivia)
  pub leading     (Vec Trivia)
  pub refinements (Vec Refinement)
```

`INTEGER_WIDTHS` gives each integer type's range, which a ranged integer `data` is checked
against ([doc 111](<../../../docs/111 - 113 - Ranged Integers.md>)). `IntRange` is such a
range, `integer_value` reads a literal and `width_limits` looks a type up. `Refinement` is
a predicate attached to a type or a result
([doc 95](<../../../docs/95 - 97 - Refinements.md>)).

```voltaic
pub const INTEGER_WIDTHS : &[(&str, i128, i128)] = &[("u8", 0, 255), ("u16", 0, 65535), ("u32", 0, 4294967295), ("u64", 0, 18446744073709551615), ("u128", 0, i128::MAX), ("i8", -128, 127), ("i16", -32768, 32767), ("i32", -2147483648, 2147483647), ("i64", -9223372036854775808, 9223372036854775807), ("i128", i128::MIN, i128::MAX)]

@derive Debug Clone PartialEq Eq
pub data IntRange
  pub low  String
  pub high String
  pub repr (Option Ident)
  pub span Span

  pub bounds : Option (i128, i128)
  bounds =
    least = (integer_value $ &low)?
    most  = (integer_value $ &high)?
    Some (least, most)

  pub width : Option String
  width =
    | &repr is Some written =
      return Some $ written.text.clone ()
    bounds = it.bounds ()?
    signed = bounds.0.is_negative ()
    found  = INTEGER_WIDTHS.iter ().find (\w -> w.1.is_negative () == signed && w.1 <= bounds.0 && bounds.1 <= w.2)
    found.map (\w -> w.0.to_string ())

pub integer_value : &str -> Option i128
integer_value text = (text.replace "_" "").parse ().ok ()

pub width_limits : &str -> Option (i128, i128)
width_limits name = (INTEGER_WIDTHS.iter ().find (\w -> w.0 == name)).map (\w -> (w.1, w.2))

@derive Debug Clone PartialEq Eq
pub data Refinement
  pub param     usize
  pub name      Ident
  pub predicate Expr
  pub span      Span
```

`ClauseBody` is either a plain body or a run of guarded alternatives. `ConstDecl` is a
`const` or `static`, `inferred` when it was written `NAME : T = v` with no keyword and its
`const` is #521's; `Constraint` a class bound on a type parameter; `SignatureHead` a class
member's signature as written in the class: its types, bounds and markers.

```voltaic
@derive Debug Clone PartialEq Eq
pub data ClauseBody
  = Plain Block
  | Guarded (Vec Guard)

  pub plain : Option (&Block)
  plain =
    | it is Plain block = Some block
    | it is Guarded _   = None

@derive Debug Clone PartialEq Eq
pub data ConstDecl
  pub name       Ident
  pub owner      (Option Ident)
  pub ty         TypeExpr
  pub value      Expr
  pub is_static  bool
  pub inferred   bool
  pub visibility Visibility
  pub span       Span
  pub leading    (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data Constraint
  pub trait_name Ident
  pub var        Ident
  pub span       Span

@derive Debug Clone PartialEq Eq
pub data SignatureHead
  pub types      (Vec TypeExpr)
  pub bounds     (Vec Constraint)
  pub r#given    (Option String)
  pub predicates (Option String)
  pub ensures    (Option Refinement)
  pub is_const   bool
  pub is_async   bool
  pub is_unsafe  bool
  pub abi        (Option String)
```

`Constructor` is one alternative of a `data`, with unit, tuple or record fields. `from` marks
an error variant written `Parse from T "msg"`, whose one field converts into the type
([#522](<../../../docs/141 - Names, Records and Declarations.md#31-the-40-spelling>)).

```voltaic
@derive Debug Clone PartialEq Eq
pub data Constructor
  pub name             Ident
  pub fields           ConstructorFields
  pub field_visibility (Vec Visibility)
  pub message          (Option String)
  pub from             bool
  pub leading          (Vec Trivia)
  pub span             Span

@derive Debug Clone PartialEq Eq
pub data ConstructorFields
  = Unit
  | Tuple (Vec TypeExpr)
  | Record (Vec FieldDecl)
```

`DataDecl` is a `data` or `newtype`: its constructors, derives, generics, and the options a
declaration can carry, a refinement, a range or type parameters with bounds. `is_states`
marks a `@states` declaration, and `phantoms` lists the type parameters no constructor
mentions, which the emitter must carry in a marker field.

```voltaic
@derive Debug Clone PartialEq Eq
pub data DataDecl
  pub name         Ident
  pub generics     (Vec String)
  pub constructors (Vec Constructor)
  pub derives      (Vec Ident)
  pub no_copy      bool
  pub is_newtype   bool
  pub is_union     bool
  pub visibility   Visibility
  pub span         Span
  pub leading      (Vec Trivia)
  pub refinement   (Option Refinement)
  pub params       (Vec Ident)
  pub bounds       (Vec Constraint)
  pub range        (Option IntRange)

  pub is_states : bool
  is_states = leading.iter ().any (\t -> t.kind == TriviaKind::Attribute && t.text.trim () == "states")

  pub phantoms : Vec String
  phantoms =
    mut found : Vec String = Vec::new ()
    mut walk = params.iter ()
    loop
      Some param = walk.next () else break
      named = param.text.to_uppercase ()
      used  = constructors.iter ().any (\c -> mentions_word (&c.fields) $ &named)
      | !used = found.push named
    found

mentions_word : &ConstructorFields -> &str -> bool
mentions_word fields word =
  texts : Vec (&str) =
    | fields is ConstructorFields::Unit      = Vec::new ()
    | fields is ConstructorFields::Tuple ts  = (ts.iter ().map (\t -> t.text.as_str ())).collect ()
    | fields is ConstructorFields::Record fs = (fs.iter ().map (\f -> f.ty.text.as_str ())).collect ()
  texts.iter ().any (\text -> (text.split (\c -> !(char::is_alphanumeric c || c == '_'))).any (\w -> w == word))
```

`ErrorsDecl` is an `errors` block, each `ErrorVariant` a case with its fields, message and
whether it converts from its field. `ExternBlock` is an `extern` block of `ForeignFn`s.
`FieldDecl` is a record field.

```voltaic
@derive Debug Clone PartialEq Eq
pub data ErrorVariant
  pub name    Ident
  pub fields  (Vec TypeExpr)
  pub from    bool
  pub message String
  pub leading (Vec Trivia)
  pub span    Span

@derive Debug Clone PartialEq Eq
pub data ErrorsDecl
  pub name       Ident
  pub variants   (Vec ErrorVariant)
  pub visibility Visibility
  pub inferred   bool
  pub span       Span
  pub leading    (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data ExternBlock
  pub abi     String
  pub decls   (Vec ForeignFn)
  pub span    Span
  pub leading (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data FieldDecl
  pub name       Ident
  pub ty         TypeExpr
  pub visibility Visibility
  pub leading    (Vec Trivia)
  pub span       Span
```

`Fixity` is an operator declaration's associativity, read from `infixl`, `infixr` or
`infix` ([doc 84](<../../../docs/84 - 90 - Operator Declaration.md>)).

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Fixity
  = LeftAssoc
  | RightAssoc
  | NonAssoc

  pub powers : Self -> u8 -> (u8, u8)
  powers precedence =
    left = 2 * precedence + 2
    | it is Fixity::LeftAssoc or Fixity::NonAssoc = (left, left + 1)
    | it is Fixity::RightAssoc                    = (left, left)

  pub keyword : Self -> &'static str
  keyword =
    | it is Fixity::LeftAssoc  = "infixl"
    | it is Fixity::RightAssoc = "infixr"
    | it is Fixity::NonAssoc   = "infix"

pub Fixity::from_keyword : &str -> Option Self
Fixity::from_keyword "infixl" = Some Fixity::LeftAssoc
Fixity::from_keyword "infixr" = Some Fixity::RightAssoc
Fixity::from_keyword "infix"  = Some Fixity::NonAssoc
Fixity::from_keyword _        = None
```

`FnDecl` is a function: its signature, its clauses, its visibility, the type it is a member
of when it has an owner, and the comments around it.
`Guard` is one guarded alternative. `ImportDecl`, `InlineRust` and `InstanceDecl` are an
`import`, a top-level `rust` block and an instance with its class, target and members.

```voltaic
@derive Debug Clone PartialEq Eq
pub data FnDecl
  pub name        Ident
  pub owner       (Option Ident)
  pub sig         Signature
  pub clauses     (Vec Clause)
  pub visibility  Visibility
  pub span        Span
  pub leading     (Vec Trivia)
  pub trailing    (Option Trivia)
  pub member      bool
  pub class_block (Option String)

@derive Debug Clone PartialEq Eq
pub data ForeignFn
  pub name    Ident
  pub sig     Signature
  pub span    Span
  pub leading (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data Guard
  pub condition (Option crate::Condition)
  pub body      Block
  pub span      Span

@derive Debug Clone PartialEq Eq
pub data ImportDecl
  pub path       String
  pub alias      (Option Ident)
  pub visibility Visibility
  pub span       Span
  pub leading    (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data InlineRust
  pub code    String
  pub span    Span
  pub leading (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data InstanceDecl
  pub r#class     (Option TypeApp)
  pub target      TypeApp
  pub constraints (Vec Constraint)
  pub r#given     (Option String)
  pub members     (Vec ClassMember)
  pub is_unsafe   bool
  pub span        Span
  pub leading     (Vec Trivia)
```

`via_derive` reads `@derive A B via C D`, the derives before `via` and the wrappers after it.

```voltaic
pub leading : &Item -> &[Trivia]
leading item =
  | item is Item::UnitDecl u       = &u.leading
  | item is Item::Fn f             = &f.leading
  | item is Item::Data d           = &d.leading
  | item is Item::Type a           = &a.leading
  | item is Item::Class c          = &c.leading
  | item is Item::Instance i       = &i.leading
  | item is Item::Errors e         = &e.leading
  | item is Item::Test t           = &t.leading
  | item is Item::Import i         = &i.leading
  | item is Item::Module m         = &m.leading
  | item is Item::Const c          = &c.leading
  | item is Item::InlineRust r     = &r.leading
  | item is Item::Extern e         = &e.leading
  | item is Item::PatternSynonym p = &p.leading
  | item is Item::OperatorDecl o   = &o.leading

pub via_derive : &Trivia -> Option (Vec String, Vec String)
via_derive t =
  | t.kind != TriviaKind::Attribute =
    return None
  list = ((t.text.trim ().strip_prefix "derive(").and_then (\s -> s.strip_suffix ")"))?
  names : Vec String = ((list.split ',').map (\n -> n.trim ().to_string ())).collect ()
  at = (names.iter ().position (\n -> n == "via"))?
  parts = names.split_at at
  Some (parts.0.to_vec (), (parts.1.iter ().skip 1).cloned ().collect ())
```

`ModuleDecl`, `OperatorDecl`, `Param` and `PatternSynonym` are a `module`, an operator's
declaration, a parameter, and a named pattern. `primitive_type` tells Rust's primitive type
names from type variables.

```voltaic
@derive Debug Clone PartialEq Eq
pub data ModuleDecl
  pub name       Ident
  pub items      (Option (Vec crate::Item))
  pub visibility Visibility
  pub span       Span
  pub leading    (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data OperatorDecl
  pub spelling   Ident
  pub fixity     Fixity
  pub precedence u8
  pub target     String
  pub span       Span
  pub leading    (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data Param
  pub name Ident
  pub ty   (Option TypeExpr)
  pub span Span

@derive Debug Clone PartialEq Eq
pub data PatternSynonym
  pub name    Ident
  pub params  (Vec Ident)
  pub body    Pattern
  pub span    Span
  pub leading (Vec Trivia)

pub primitive_type : &str -> bool
primitive_type ("i8" or "i16" or "i32" or "i64" or "i128" or "isize") = true
primitive_type ("u8" or "u16" or "u32" or "u64" or "u128" or "usize") = true
primitive_type ("f32" or "f64" or "bool" or "char" or "str") = true
primitive_type _ = false
```

`Signature` is a function's type: its parameters, result, generics and bounds, the effect
row after `given`, an `ensures` refinement, and its `const`, `async`, `unsafe` and ABI
markers.

```voltaic
@derive Debug Clone PartialEq Eq Default
pub data Signature
  pub params     (Vec Param)
  pub ret        (Option TypeExpr)
  pub generics   (Vec String)
  pub bounds     (Vec (String, String))
  pub r#given    (Option String)
  pub predicates (Option String)
  pub ensures    (Option (Box Refinement))
  pub is_const   bool
  pub is_async   bool
  pub is_unsafe  bool
  pub abi        (Option String)
  pub span       Span

  pub returns_unit : bool
  returns_unit = ret.as_ref ().is_none_or (\ret_local -> ret_local.text == "()")
```

`TestDecl` is a `test` block and `TypeAlias` a `type`. `TypeApp` is a class or type applied
to names, as in an instance head: `rust_text` writes it with a lowercase variable in Rust's
uppercase, `vars` lists its variables, and `TypeApp::is_var` decides what counts as one.
`Visibility` is a declaration's visibility with its Rust spelling.

```voltaic
@derive Debug Clone PartialEq Eq
pub data TestDecl
  pub description String
  pub body        Block
  pub span        Span
  pub leading     (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data TypeAlias
  pub name       Ident
  pub generics   (Option String)
  pub owner      (Option Ident)
  pub ty         TypeExpr
  pub visibility Visibility
  pub span       Span
  pub leading    (Vec Trivia)

@derive Debug Clone PartialEq Eq
pub data TypeApp
  pub head Ident
  pub args (Vec Ident)
  pub span Span

  pub rust_text : String
  rust_text =
    | args.is_empty () =
      return head.text.clone ()
    args_local : Vec String = (args.iter ().map (\a -> TypeApp::rust_name $ &a.text)).collect ()
    format! \-> "{head.text}<{(.join ", " args_local)}>"

  pub vars : Vec (&str)
  vars =
    mut seen : Vec (&str) = Vec::new ()
    mut each = (&args).into_iter ()
    loop
      Some a = each.next () else break
      | TypeApp::is_var (&a.text) && !seen.contains (&a.text.as_str ()) = seen.push (&a.text)
    seen

pub TypeApp::is_lifetime : &str -> bool
TypeApp::is_lifetime text = text.starts_with '\'' && text != "'static" && text != "'_"

pub TypeApp::is_var : &str -> bool
TypeApp::is_var text =
  | TypeApp::is_lifetime text =
    return true
  text.chars ().next ().is_some_and char::is_lowercase && !primitive_type text

pub TypeApp::rust_name : &str -> String
TypeApp::rust_name text =
  | text.starts_with '\'' =
    return text.to_string ()

  | TypeApp::is_var text =
    return text.to_uppercase ()
  text.to_string ()

@derive Debug Clone PartialEq Eq Default
pub data Visibility
  @default
  = Private
  | Public
  | Crate
  | Super
  | In String

  pub rust_text : String
  rust_text =
    | it is Private = String::new ()
    | it is Public  = "pub ".to_string ()
    | it is Crate   = "pub(crate) ".to_string ()
    | it is Super   = "pub(super) ".to_string ()
    | it is In path = format! \-> "pub(in {path}) "
```
