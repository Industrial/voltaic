# Dotted paths

In Voltaic 4 a `.` separates modules, types, associated items, fields and methods alike:
`std.fs.read_to_string path`, `Vec.new!`, `Keyword.Mut.text!`, `c.pos`
([#512](<../../../docs/141 - Names, Records and Declarations.md#1-512--dotted-paths>)).
Types, imports, patterns and associated definitions are always paths, so the parser builds
their Rust text directly. An expression is the one position with a choice, and choosing
needs scope, so the parser leaves `a.b.c` as the `Field` and `Dot` chain it always built
and this pass, which runs before every other, turns a chain whose head is a bare name into
the `Path` node `a::b::c` builds. Inside the compiler a path keeps its Rust text with `::`,
so nothing after this pass can tell the spellings apart and the generated Rust is the same
by construction.

The head is read by [doc 141 §1.3](<../../../docs/141 - Names, Records and Declarations.md#13-the-resolution-order>)'s
order, first match winning:

1. **a value in scope**: a parameter, a local, a pattern binder, a `where` binding, a
   receiver's field or `it` inside a member, a function, constant or constructor of the
   file, or an imported constant. The chain stays a field or method access, as in 3.x;
2. **a module**: `crate`, `super`, `self`, `std`, `core` or `alloc`, a `module` of the
   file, a lowercase name an `import` brings in (`{self}` included), a sibling module of
   the crate, or a direct dependency named in `Cargo.lock`, read by
   [`dependency`](dependency.vlt.md);
3. **a type**: a `data`, `class`, `type` or `errors` of the file, an imported or prelude
   type, a type [`names`](names.vlt.md) resolves from its standard table, a primitive, or
   `Self`;
4. **by case**, for a name none of those knows: an `UpperCamel` name is a type and an
   `ALL_CAPS` name a constant, so a value. A lowercase one is a path when the file has a
   glob import, which may have brought it, and otherwise `VLT0503`. While the 4.0 window
   is open, a file that still writes an expression path with `::` is a 3.x file, where an
   unknown lowercase head was a field access rustc answered for, so `resolve_dotted` keeps
   that reading and raises no `VLT0503`: the window refuses nothing a 3.x file wrote. It
   learns which kind of file it has from a first walk, `detect`, that only looks for such a
   path. A text with no file behind it, which the language server and `voltaic sig` analyse,
   has no `Cargo.lock` to name its dependencies, so there an unknown lowercase head is read
   as the crate it most likely is.

Where a path ends is read off the page without types, which is what #509's `!` buys:
after a module a lowercase segment is another module until the chain says otherwise, an
`ALL_CAPS` segment is a constant that closes the path, and an `UpperCamel` one is a type
with one more segment to come; after a type exactly one segment, the associated item,
belongs to the path; and a call, `!` or arguments, closes it, so `std.env.args!.count!` is
`std::env::args().count()`. A self-named unit struct, `data Server = Server`, is both a
type and a value, so its member decides: one declared with a receiver is a method on the
value, and any other is a path.

Value-first is the order in which adding a module, a dependency or an import cannot
change what an existing expression means. The one collision it cannot settle silently, a
value in scope whose name the file also claims as a module or type by importing or
declaring it, is `VLT0502`, naming both. A dependency the file never claims does not
collide: the local wins
([§13 Q2](<../../../docs/141 - Names, Records and Declarations.md#13-open-questions-each-with-a-recommendation>)).
No 3.x program changes meaning, because rustc refuses a field access on a module or a type.

`Reach` is how far a path the pass built may still grow. `DotScope` is what the hook reads
for one item: the file's modules, types and values, which of those the file claims, the
members of its self-named unit structs, the names bound inside the item with their
extents from [`scope`](scope.vlt.md), and, as the walk goes, the paths it has built and
the refusals it found.

```voltaic
import voltaic_ast.{Ident, Span}

import crate.annotate.Unresolved
import crate.visit.Pass

PRIMITIVES : &[&str] = &["u8", "u16", "u32", "u64", "u128", "usize", "i8", "i16", "i32", "i64", "i128", "isize", "f32", "f64", "bool", "char", "str"]
PRELUDE_TYPES : &[&str] = &["Vec", "String", "Option", "Result", "Box", "Iterator", "IntoIterator", "Default", "Clone", "From", "Into", "TryFrom", "TryInto", "ToString", "ToOwned", "PartialEq", "PartialOrd", "Ord", "Eq", "AsRef", "AsMut", "Extend", "FromIterator", "Self"]
PRELUDE_VALUES : &[&str] = &["Some", "None", "Ok", "Err"]

@derive Debug Clone Copy PartialEq Eq
pub data Reach
  = Modules
  | Member
  | Closed

@derive Debug Clone Copy PartialEq Eq
pub data Head
  = Module
  | Type
  | Value

@derive Debug PartialEq Eq
pub data DotScope
  pub modules     (Vec String)
  pub types       (Vec String)
  pub values      (Vec String)
  pub claimed     (Vec (String, Span))
  pub globbed     bool
  pub units       (Vec String)
  pub members     (Vec (String, String, bool))
  pub bound       (Vec (String, Span))
  pub built       (RefCell (Vec (Span, Reach)))
  pub found       (RefCell (Vec Unresolved))
  pub hatched     (RefCell (Vec String))
  pub legacy      (RefCell bool)
  pub detect      bool
  pub settled     bool
  pub contextless bool
```

`resolve_dotted` runs the pass over a program read from `from`, an empty path when there is
no file and so no crate to look beside. Each item gets its own scope, with the names bound
inside it; a `module`'s items are walked with the file's.

```voltaic
pub resolve_dotted : &mut Program -> &Path -> Vec Unresolved
resolve_dotted program from =
  modules : Vec String = (crate.resolve.FOREIGN.iter!.map (m -> m.to_string!)).collect!
  modules.extend (sibling_modules from)
  modules.extend (crate.dependency.direct_dependencies from)
  file = FileNames
    root: crate.resolve.vlt_above from
    contextless: from.as_os_str!.is_empty!
    ...FileNames.default!
  gather (&program.items) $ file
  modules.extend (file.modules.iter!.cloned!)
  types  = file.types.clone!
  legacy = RefCell.new false
  _      = dotted_in (&mut program.items) modules (&types) file (&legacy) true
  file.legacy = legacy.into_inner!
  dotted_in (&mut program.items) modules (&types) file (&RefCell.new false) false

dotted_in : &mut [Item] -> &[String] -> &[String] -> &FileNames -> &RefCell bool -> bool -> Vec Unresolved
dotted_in items modules types file legacy detect =
  out = Vec.new!
  it = items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Module m =
      | &mut m.items is Some nested = out.extend (dotted_in nested modules types file legacy detect)
      ()
    | _                     =
      mut values = file.values.clone!
      | item is Item.Fn f and f.member and crate.scope.receives f =
        values.push (String.from "it")
        values.extend (file.fields.iter!.cloned!)
      scope = DotScope
        modules: modules.to_vec!
        types: types.to_vec!
        values: values
        claimed: file.claimed.clone!
        globbed: file.globbed
        units: file.units.clone!
        members: file.members.clone!
        bound: crate.scope.bound_in item
        built: RefCell.new $ Vec.new!
        found: RefCell.new $ Vec.new!
        hatched: RefCell.new $ Vec.new!
        legacy: RefCell.new false
        detect: detect
        settled: file.legacy
        contextless: file.contextless
      crate.visit.rewrite_item item $ Pass.Dotted $ &scope
      | scope.legacy.replace false =
        legacy.replace true
        ()
      out.extend scope.found.into_inner!
  out
```

`FileNames` is what the file declares and imports, gathered once. `gather` reads every
item, a nested `module`'s included: functions, constants and constructors are values;
`data`, `class`, `type` and `errors` are types; a `module` is a module. An import's names
are read by `imported`. A function with an owner is a member of that type, not a value:
`owner_of` reads the owner from `Type.name`, from a receiver equation's type
(`describe (it Marker)`), or, for a member written under a `data`, from the last `data`
above it, which is where the parser places it. A top-level `rust` block declares names no
Voltaic item lists: `declared_after` reads its `mod`s as modules and its `fn`s, `static`s
and `const`s as values.

```voltaic
@derive Debug Clone Default
data FileNames
  modules     (Vec String)
  types       (Vec String)
  values      (Vec String)
  fields      (Vec String)
  claimed     (Vec (String, Span))
  globbed     bool
  units       (Vec String)
  members     (Vec (String, String, bool))
  root        (Option PathBuf)
  contextless bool
  legacy      bool

gather : &[Item] -> &mut FileNames -> ()
gather items file =
  last : Option String = None
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f                         =
      | owner_of f last is Some owner = file.members.push (owner, f.name.text.clone!, crate.scope.receives f)
      | _                             = file.values.push f.name.text.clone!
    | item is Item.Const c and c.owner.is_none! = file.values.push c.name.text.clone!
    | item is Item.Data d                       =
      last = Some $ d.name.text.clone!
      declared file $ &d.name
      file.types.push d.name.text.clone!
      file.fields.extend ((crate.scope.record_fields d).into_iter!.map (field -> field.text))
      it1 = d.constructors.iter!
      loop
        Some c = it1.next! else break
        | c.name.text == d.name.text and &c.fields is ConstructorFields.Unit = file.units.push c.name.text.clone!
        | c.name.text != d.name.text                                         = file.values.push c.name.text.clone!
      ()
    | item is Item.Class c                      =
      declared file $ &c.name
      file.types.push c.name.text.clone!
    | item is Item.Type a and a.owner.is_none!  =
      declared file $ &a.name
      file.types.push a.name.text.clone!
    | item is Item.Errors e                     =
      declared file $ &e.name
      file.types.push e.name.text.clone!
    | item is Item.Import i                     = imported i.path.as_str! i.alias.as_ref! i.span file
    | item is Item.InlineRust r                 =
      file.modules.extend (declared_after (&r.code) "mod ")
      file.values.extend (declared_after (&r.code) "fn ")
      file.values.extend (declared_after (&r.code) "static ")
      file.values.extend (declared_after (&r.code) "const ")
    | item is Item.Module m                     =
      declared file $ &m.name
      file.modules.push m.name.text.clone!
      | &m.items is Some nested = gather nested file
    | _                                         = ()

declared : &mut FileNames -> &Ident -> ()
declared file name = file.claimed.push (name.text.clone!, name.span)

declared_after : &str -> &str -> Vec String
declared_after code keyword =
  out  = Vec.new!
  rest = code
  loop
    Some at = rest.find keyword else break
    before_ok     = at == 0 or not rest[0..at].chars!.next_back!.is_some_and (c -> c.is_alphanumeric! or c == '_')
    after         = &rest[at + keyword.len!..rest.len!]
    word : String = ((after.trim_start_matches "mut ").chars!.take_while (c -> c.is_alphanumeric! or *c == '_')).collect!
    | before_ok and not word.is_empty! = out.push word
    rest = after
  out

owner_of : &FnDecl -> &Option String -> Option String
owner_of f last =
  | &f.owner is Some owner = Some $ owner.text.clone!
  | _                      =
    receiver = (f.clauses.iter!.flat_map (c -> c.patterns.iter!)).find_map receiver_type
    | receiver is Some named = Some named
    | _                      =
      | f.member = last.clone!
      | _        = None

receiver_type : &Pattern -> Option String
receiver_type p = 'done
  Pattern::Receiver {
    ty,
    ..
  } = p else break 'done None
  word = ~(ty.text.rsplit ((c : char) -> not (c.is_alphanumeric! or c == '_'))).find (w -> not w.is_empty!)
  word.map (w -> w.to_string!)
```

`imported` reads one import's text, which is already Rust's (`std::fmt::{self, Write}`),
and `bind` sorts each name it binds. `ALL_CAPS` is a constant and `UpperCamel` a type. A
lowercase name may be a module or a value, a function or a static, and the import's path
says which by `is_module`: `{self}` and a crate's bare name are modules; under `std`,
`core` or `alloc` a lowercase item is a module, since a dotted use of a function would be a
field of a function; under `crate` it is a module when the crate's sources hold a file or
directory of that path; anything else is a value, so `import crate::table::primes` keeps
`primes.len!` a method call. `*` marks the file as globbed. Only `{self}`, of the
lowercase names, claims a module for `VLT0502`: a local beside a module imported any other
way shadows nothing Rust can see. A type always claims its name.

```voltaic
imported : &str -> Option (&Ident) -> Span -> &mut FileNames -> ()
imported path alias span file =
  pair    = (path.split_once " as ").unwrap_or (path, "")
  written = pair.0.trim!
  renamed =
    | alias is Some a            = a.text.clone!
    | not pair.1.trim!.is_empty! = pair.1.trim!.to_string!
    | _                          = String.new!
  | written.find '{' is Some open =
    prefix = written[0..open].trim_end_matches "::"
    inner  = written[open + 1..written.len!].trim_end_matches '}'
    it = inner.split ','
    loop
      Some piece = it.next! else break
      one = piece.trim!
      | one.is_empty! = ()
      | _             =
        inside = (one.split_once " as ").unwrap_or (one, "")
        whole  = inside.0.trim! == "self"
        full =
          | whole = prefix.to_string!
          | _     = format "{prefix}::{(inside.0.trim!)}"
        named =
          | not inside.1.trim!.is_empty! = inside.1.trim!.to_string!
          | _                            = last_segment $ &full
        bind file named (&full) span whole
    ()
  | _                             =
    named =
      | not renamed.is_empty! = renamed
      | _                     = last_segment written
    bind file named written span false
    ()

bind : &mut FileNames -> String -> &str -> Span -> bool -> ()
bind file named full span whole =
  | named == "*" or full.ends_with "::*" =
    file.globbed = true
    ()
  | _                                    =
    | named.is_empty! = ()
    | _               =
      | shouting $ named =
        file.values.push named
        ()
      | _                =
        lower = named.chars!.next!.is_some_and char.is_lowercase
        | whole or not lower = file.claimed.push (named.clone!, span)
        moduled = whole or is_module file full
        | not lower = file.types.push named
        | moduled   = file.modules.push named
        | _         = file.values.push named
        ()
      ()
    ()

is_module : &FileNames -> &str -> bool
is_module file full =
  segments : Vec (&str) = (full.split "::").collect!
  | segments.len! == 1 or ["std", "core", "alloc"].contains (&segments[0]) = true
  | segments[0] != "crate"                                                 = false
  | _                                                                      =
    | &file.root is Some root =
      inner = segments[1..segments.len!].join "/"
      stem  = root.join (&inner)
      stem.is_dir! or ["vlt", "vlt.md", "rs"].iter!.any (ext -> (root.join (format "{inner}.{ext}")).is_file!)
    | _                       = false

last_segment : &str -> String
last_segment path = ((path.rsplit "::").next!.unwrap_or path).trim!.to_string!

shouting : &str -> bool
shouting name = name.chars!.any char.is_alphabetic and not name.chars!.any (c -> c.is_ascii_lowercase!)
```

`sibling_modules` lists the modules beside the file in its crate: every `.vlt`, `.vlt.md`
and `.rs` in the directory above it that holds the crate's sources, by stem.

```voltaic
sibling_modules : &Path -> Vec String
sibling_modules from =
  | from.as_os_str!.is_empty! = Vec.new!
  | _                         =
    | crate.resolve.vlt_above from is Some dir =
      | (std.fs.read_dir $ &dir) is Ok entries =
        out = Vec.new!
        it = entries.flatten!
        loop
          Some entry = it.next! else break
          name = entry.file_name!.to_string_lossy!.to_string!
          stem : Option String =
            | name.ends_with ".vlt.md" = Some $ (name.trim_end_matches ".vlt.md").to_string!
            | name.ends_with ".vlt"    = Some $ (name.trim_end_matches ".vlt").to_string!
            | name.ends_with ".rs"     = Some $ (name.trim_end_matches ".rs").to_string!
            | _                        = None
          | stem is Some stem and stem != "lib" and stem != "main" and not stem.is_empty! = out.push stem
        out
      | _                                      = Vec.new!
    | _                                        = Vec.new!
```

`dotted_site` is the hook. A `Field` or `Dot` written receiver-first whose receiver is a
bare name the head rule reads as a module or type, or a path this pass built that may still
grow, becomes a `Path`, or a `Call` of one when it carries arguments.

```voltaic
pub(crate) dotted_site : &mut Expr -> &DotScope -> ()
dotted_site e scope =
  | e is Expr.RustHatch { code, .. } =
    scope.hatched.borrow_mut!.extend (let_names code)
    ()
  | _                                =
    | scope.detect and legacy_path e =
      scope.legacy.replace true
      ()
    | _                              =
      | scope.detect = ()
      | _            =
        | reading e scope is Some replaced =
          *e = replaced
          ()
        | _                                = ()
        ()
      ()
    ()

reading : &Expr -> &DotScope -> Option Expr
reading e scope =
  | e is Expr.Field { recv, name, .. }       =
    | recv.span!.1 > name.span.0 = None
    | _                          =
      grown = grow scope recv.as_ref! name
      scope.built.borrow_mut!.push (grown.1, grown.2)
      Some (Expr.Path text: grown.0 span: grown.1)
  | e is Expr.Dot { recv, name, args, span } =
    | recv.span!.1 > name.span.0 = None
    | _                          =
      grown = grow scope recv.as_ref! name
      Some (Expr.Call
        callee: Box.new (Expr.Path text: grown.0 span: grown.1)
        args: args.clone!
        is_dollar: false
        span: *span)
  | _                                        = None
```

A `rust` hatch inside a body binds its own locals, which no Voltaic binder lists, so the
hook records every name a hatch's `let` binds, `let_names`, and reads it as a value from
there on; the walk visits a block's statements in order, so a hatch is seen before the
lines after it.

```voltaic
pub(crate) let_names : &str -> Vec String
let_names code =
  out  = Vec.new!
  rest = code
  loop
    Some at = rest.find "let " else break
    before_ok = at == 0 or not rest[0..at].chars!.next_back!.is_some_and (c -> c.is_alphanumeric! or c == '_')
    after     = &rest[at + 4..rest.len!]
    end       = (after.find (['=', ':', ';'])).unwrap_or after.len!
    | before_ok = out.extend (rust_words $ &after[0..end])
    rest = after
  out

rust_words : &str -> Vec String
rust_words text =
  words = text.split ((c : char) -> not (c.is_alphanumeric! or c == '_'))
  ((words.filter (w -> not w.is_empty! and *w != "mut" and *w != "ref")).map (w -> w.to_string!)).collect!
```

`grow` extends a receiver by one segment, answering the path's text, its span and how far
it may still reach. A bare name is read by `head`; a path this pass built grows by the reach
it was recorded with; anything else, a 3.x `::` path included, is a value and is left alone.
`joined` is the span from one segment's start to another's end; its signature is what lets
Lattice read `grow`'s span as a `Span` rather than a pair of unknowns. `after_module` is the
reach a segment leaves behind it when a module precedes it.

```voltaic
grow : &DotScope -> &Expr -> &Ident -> Option (String, Span, Reach)
grow scope recv name =
  | name.text.chars!.next!.is_some_and (c -> c.is_ascii_digit!) = None
  | _                                                           =
    | recv is Expr.Ident id            =
      read = head scope id name
      | read is Head.Module = Some (format "{id.text}::{name.text}", joined id.span name.span, after_module $ &name.text)
      | read is Head.Type   = Some (format "{id.text}::{name.text}", joined id.span name.span, Reach.Closed)
      | read is Head.Value  = None
    | recv is Expr.Path { text, span } =
      reach = (scope.built.borrow!.iter!.find (b -> b.0 == *span)).map_or Reach.Closed (b -> b.1)
      | reach == Reach.Modules = Some (format "{text}::{name.text}", joined (*span) name.span, after_module $ &name.text)
      | reach == Reach.Member  = Some (format "{text}::{name.text}", joined (*span) name.span, Reach.Closed)
      | _                      = None
    | _                                = None

joined : Span -> Span -> Span
joined from to = (from.0, to.1)

after_module : &str -> Reach
after_module segment =
  | shouting segment                                   = Reach.Closed
  | segment.chars!.next!.is_some_and char.is_uppercase = Reach.Member
  | _                                                  = Reach.Modules
```

`head` is the resolution order for a bare name before a `.member`. `bound_at` asks whether
a binder of that name is in scope at the name, and `ambiguous` and `unknown` word the two
refusals.

```voltaic
head : &DotScope -> &Ident -> &Ident -> Head
head scope id member = 'done
  name     = id.text.as_str!
  is_value = bound_at scope name id.span or scope.values.iter!.any (v -> v == name) or PRELUDE_VALUES.contains (&name) or scope.hatched.borrow!.iter!.any (h -> h == name)
  | is_value                                 =
    | scope.claimed.iter!.find (c -> c.0 == name) is Some claim and not PRELUDE_VALUES.contains (&name) = scope.found.borrow_mut!.push (ambiguous id claim)
    Head.Value
  | scope.modules.iter!.any (m -> m == name) = Head.Module
  | _                                        =
    | scope.units.iter!.any (u -> u == name) =
      receives = scope.members.iter!.any (m -> m.0 == name and m.1 == member.text and m.2)
      | receives = break 'done Head.Value
      | _        = break 'done Head.Type

    | scope.types.iter!.any (t -> t == name) or PRIMITIVES.contains (&name) or PRELUDE_TYPES.contains (&name) or (crate.names.std_path name).is_some! = Head.Type
    | shouting name                                                                                                                                   = Head.Value
    | name.chars!.next!.is_some_and char.is_uppercase                                                                                                 = Head.Type
    | scope.globbed or scope.contextless and not scope.settled                                                                                        = Head.Module
    | scope.settled                                                                                                                                   = Head.Value
    | _                                                                                                                                               =
      scope.found.borrow_mut!.push (unknown id)
      Head.Value

legacy_path : &Expr -> bool
legacy_path e = 'done
  Expr::Path {
    text,
    span,
  } = e else break 'done false
  text.contains "::" and span.1 - span.0 == text.len!

bound_at : &DotScope -> &str -> Span -> bool
bound_at scope name at = scope.bound.iter!.any (b -> b.0 == name and b.1.0 <= at.0 and at.0 <= b.1.1)

ambiguous : &Ident -> &(String, Span) -> Unresolved
ambiguous id claim = Unresolved
  name: "rename the local, or alias the import: `import std.fmt as format` makes `format.Result` the module's".to_string!
  shown: format "`{id.text}` is both a value in scope here and a module or type this file claims; `{id.text}.…` reads the value's field"
  span: id.span
  code: Code.DottedHeadAmbiguous
  related: vec (claim.1, format "`{id.text}` is claimed here")

unknown : &Ident -> Unresolved
unknown id = Unresolved
  name: "a dotted path starts at a module this crate knows: `crate`, `std`, a `module` or `import` of this file, a sibling module, or a dependency in `Cargo.toml`".to_string!
  shown: format "`{id.text}` is not a local, a module of this crate, or a dependency in `Cargo.toml`"
  span: id.span
  code: Code.UnknownDottedHead
  related: Vec.new!
```
