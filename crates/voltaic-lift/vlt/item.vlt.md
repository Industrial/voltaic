# Items

`Members` is what an `impl` block lifts to: the members written beside their type, and
those that stay Rust. `visibility` lifts a visibility, and `lift_attrs` the attributes into
the `@` spelling.

```voltaic
import quote.ToTokens
import syn.spanned.Spanned
import syn.{AttrStyle, Fields, FnArg, ImplItem, Item, Meta, Pat, ReceiverKind, ReturnType, Safety, Type, UseTree, Visibility}

import crate.expr.lift_expr
import crate.pat.lift_pat
import crate.stmt.lift_block
import crate.text.{Forced, Hatch, has_comment, slice}
import crate.ty.{atom, lift_type, type_path}

@derive Debug Clone PartialEq Eq
pub data Members
  pub ty    String
  pub under (Vec String)
  pub top   (Vec String)

pub visibility : &syn.Visibility -> Result String String
visibility vis =
  | vis is Visibility.Inherited    = Ok $ String.new!
  | vis is Visibility.Public _     = Ok $ String.from "pub "
  | vis is Visibility.Restricted r =
    shown = r.path.to_token_stream!.to_string!.replace " " ""
    | r.in_token.is_some! = Ok $ format "pub(in {shown}) "
    | _                   = Ok $ format "pub({shown}) "

pub lift_attrs : &str -> &[syn.Attribute] -> usize -> Result (Vec String) String
lift_attrs source attrs indent =
  pad = " ".repeat indent
  out : Vec String = Vec.new!
  it = attrs.iter!
  loop
    Some attr = it.next! else break
    line = lift_attr source attr $ &pad
    out.push line
  Ok out

lift_attr : &str -> &syn.Attribute -> &str -> Result String String
lift_attr source attr pad =
  range = attr.span!.byte_range!
  text  = slice source range.start range.end
  | &attr.style is AttrStyle.Inner _                  = Err $ String.from "an inner attribute has no lifted form yet"
  | text.starts_with "///"                            =
    rest = (text.get (3..text.len!)).unwrap_or ""
    Ok $ format "{pad}-- |{(rest.trim_end!)}"
  | text.starts_with "/" or attr.path!.is_ident "doc" = Err $ String.from "a doc attribute not written as `///` has no lifted form yet"
  | &attr.meta is Meta.Path p                         =
    shown = type_path p
    Ok $ format "{pad}@{shown}"
  | &attr.meta is Meta.List l                         =
    shown = type_path $ &l.path
    words = attr_words (&l.tokens.to_string!) $ &text
    Ok $ format "{pad}@{shown} {(words.join " ")}"
  | _                                                 = Err $ format "the attribute `{text}` has no lifted form yet"

attr_words : &str -> &str -> Result (Vec String) String
attr_words inner text =
  words : Vec String = (((inner.split ',').map (word -> word.trim!.replace " " "")).filter (held -> not held.is_empty!)).collect!
  | words.iter!.all (held -> held.chars!.all (c -> c.is_alphanumeric! or c == '_' or c == ':')) = Ok words
  | _                                                                                           = Err $ format "the attribute `{text}` has no lifted form yet"
```

The helpers below read a function's signature: `no_generics` refuses what the fragment
cannot write, `signature_markers` refuses `unsafe`, which Voltaic 4 writes only in a
`rust` block
([#524](<../../../docs/MIGRATION.md#union-extern-static-and-unsafe-move-to-rust-blocks-524>)),
and writes no `const` and no `async`, which Voltaic 4 infers: `lift_fn` puts `@async` above
an `async fn`'s signature, and a `const fn` is lifted bare, so the round trip keeps it only
where inference writes the `const` back, a private, pure, total function over primitives,
and keeps any other one, a published `const fn` among them, as Rust
([doc 140 §10](<../../../docs/140 - 141 - What Is Implicit.md#10-521--const-is-inferred-for-pure-total-bindings>)).
`returned` reads the result type, and `params` the parameters with their patterns and types.

```voltaic
pub has_derive : &[syn.Attribute] -> bool
has_derive attrs = attrs.iter!.any (a -> a.path!.is_ident "derive")

pub attrs_end : &[syn.Attribute] -> usize -> usize
attrs_end attrs start =
  | attrs.last! is Some a = a.span!.byte_range!.end
  | _                     = start

no_generics : &syn.Generics -> Result () String
no_generics generics =
  | not generics.params.is_empty! or generics.where_clause.is_some! = Err $ String.from "a generic item has no lifted form yet"
  | _                                                               = Ok ()

signature_markers : &syn.Signature -> Result String String
signature_markers sig =
  | sig.abi.is_some! or sig.variadic.is_some! = Err $ String.from "an `extern` or variadic function has no lifted form yet"
  | &sig.safety is Safety.Unsafe _            = Err $ String.from "an `unsafe` function is written in a `rust` block in Voltaic 4"
  | not default_safety (&sig.safety)          = Err $ String.from "a `safe` function has no lifted form yet"
  | _                                         = Ok String.new!

pub returned : &syn.ReturnType -> Result (String, bool) String
returned output =
  | output is ReturnType.Type _ ty =
    | is_unit ty = Ok (String.from "()", true)
    | _          =
      shown = lift_type ty
      Ok (shown, false)
  | _                              = Ok (String.from "()", true)

is_unit : &syn.Type -> bool
is_unit (Type.Tuple t) = t.elems.is_empty!
is_unit _ = false

inherited : &syn.Visibility -> bool
inherited (Visibility.Inherited) = true
inherited _ = false

default_safety : &syn.Safety -> bool
default_safety (Safety.Default) = true
default_safety _ = false

@derive Debug Clone PartialEq Eq
data Params
  types    (Vec String)
  names    (Vec String)
  receiver (Option String)

params : &syn.Signature -> Result Params String
params sig =
  types : Vec String       = Vec.new!
  names : Vec String       = Vec.new!
  receiver : Option String = None
  it = sig.inputs.iter!
  loop
    Some arg = it.next! else break
    | arg is FnArg.Receiver r =
      mode     = receiver_mode r
      receiver = Some mode
    | arg is FnArg.Typed t    =
      pair = typed_param t
      names.push pair.0
      types.push pair.1
  Ok (Params types: types names: names receiver: receiver)

receiver_mode : &syn.Receiver -> Result String String
receiver_mode r =
  | not r.attrs.is_empty!                                   = Err $ String.from "an attributed receiver has no lifted form yet"
  | &r.kind is ReceiverKind.Value and r.mutability.is_some! = Ok $ String.from "mut Self"
  | &r.kind is ReceiverKind.Value                           = Ok $ String.from "Self"
  | &r.kind is ReceiverKind.Reference _ None None           = Ok $ String.from "&Self"
  | &r.kind is ReceiverKind.Reference _ None (Some _)       = Ok $ String.from "&mut Self"
  | _                                                       = Err $ String.from "a receiver with a lifetime or a written type has no lifted form yet"

typed_param : &syn.PatType -> Result (String, String) String
typed_param t =
  | not t.attrs.is_empty!                                  = Err $ String.from "an attributed parameter has no lifted form yet"
  | t.pat.as_ref! is Pat.Ident p and p.mutability.is_some! = Err $ String.from "a `mut` parameter has no lifted form yet"
  | _                                                      =
    bound = lift_pat $ &t.pat
    shown = lift_type $ &t.ty
    name  = atom $ &bound
    Ok (name, shown)
```

`lift_fn` lifts a function to a signature line and one equation, its body lifted as a
block or, under `--idiomatic`, rewritten by [`binds`](idiom.vlt.md).

```voltaic
pub lift_fn : &str -> &Forced -> &syn.ItemFn -> String -> usize -> bool -> &mut Vec Hatch -> Result (Vec String) String
lift_fn source forced f name indent member hatches =
  attrs = f.attrs.as_slice!
  vis   = &f.vis
  sig   = &f.sig
  block = f.block.as_ref!
  | name.contains "__vlt_" = Err $ String.from crate.text.RESERVED
  | _                      =
    markers = signature_markers sig
    bound   = (crate.impls.binder source $ &sig.generics)?
    wheres  = (crate.impls.where_text source $ &sig.generics)?
    start   = attrs_end attrs (sig.span!.byte_range!.start)
    head    = block.brace_token.span.open!.byte_range!.start
    | has_comment $ &slice source start head = Err $ String.from "a comment inside a signature has nowhere to go in the lifted form"
    | _                                      =
      pad = " ".repeat indent
      out = lift_attrs source attrs indent
      shown_vis = visibility vis
      found = params sig
      result = returned $ &sig.output
      arrows : Vec String = Vec.new!
      | &found.receiver is Some mode and member = arrows.push mode.clone!

      | found.receiver.is_some! and not member = Err $ String.from "a receiver outside an `impl` has no lifted form"
      | _                                      =
        arrows.extend (found.types.iter!.map (t -> crate.ty.spine t))
        arrows.push (crate.ty.spine $ &result.0)
        spelled = arrows.join " -> "
        | sig.asyncness.is_some! = out.push (format "{pad}@async")

        out.push (format "{pad}{shown_vis}{name} : {bound}{markers}{spelled}{wheres}")
        heading = name.clone!
        | not found.types.is_empty! =
          heading.push ' '
          heading.push_str (&found.names.join " ")

        | crate.idiom.binds source forced sig block (indent + 2) hatches is Some rows =
          out.push (format "{pad}{heading} = do")
          out.extend rows
          Ok out
        | _                                                                           =
          body = ~lift_block source forced block (indent + 2) result.1 hatches

          single = body.len! == 1 and not body[0].trim_start!.starts_with '|' and not body[0].trim_start!.starts_with "rust" and not body[0].trim_start!.starts_with "loop" and not body[0].trim_start!.starts_with "--"
          | single and not result.1 = out.push (format "{pad}{heading} = {(body[0].trim!)}")
          | _                       =
            out.push (format "{pad}{heading} =")
            out.extend body
          Ok out
```

`lift_data` lifts a `struct` or `enum` to a `data` declaration, with its members after it:
the inherent members beneath the type, then its class blocks (`blocks`, written by
[`lift_class`](impls.vlt.md)), then the members written as receiver equations.
`data_struct`, `data_enum` and `variant_fields` do each shape.

```voltaic
pub lift_data : &str -> &syn.Item -> Option (&Members) -> &[String] -> Result (Vec String) String
lift_data source item members blocks =
  out = data_head source item
  | members is Some held and not held.under.is_empty! =
    out.push String.new!
    out.extend (held.under.iter!.cloned!)

  | not blocks.is_empty! =
    out.push String.new!
    out.extend (blocks.iter!.cloned!)

  | members is Some held and not held.top.is_empty! =
    out.push String.new!
    out.extend (held.top.iter!.cloned!)

  Ok out

data_head : &str -> &syn.Item -> Result (Vec String) String
data_head source (Item.Struct s) = data_struct source s
data_head source (Item.Enum e) = data_enum source e
data_head _ _ = Err $ String.from "not a type"

data_struct : &str -> &syn.ItemStruct -> Result (Vec String) String
data_struct source s =
  vars = crate.impls.type_vars $ &s.generics
  | not has_derive (&s.attrs) = Err $ String.from "Voltaic computes the derives of a `data` with none written, so a type that derives nothing has no `data` spelling"
  | _                         =
    start = attrs_end (&s.attrs) (s.span!.byte_range!.start)
    | has_comment $ &slice source start (s.span!.byte_range!.end) = Err $ String.from "a comment inside a type has nowhere to go in the lifted form"
    | _                                                           =
      out       = lift_attrs source (&s.attrs) 0
      shown_vis = visibility $ &s.vis
      name      = s.ident.to_string!
      | &s.fields is Fields.Unit      =
        out.push (format "{shown_vis}data {name} = {name}")
        Ok out
      | &s.fields is Fields.Unnamed u =
        parts : Vec String = Vec.new!
        it = u.unnamed.iter!
        loop
          Some field = it.next! else break
          part = tuple_field field $ &vars
          parts.push part
        out.push (format "{shown_vis}data {name} {(parts.join " ")}")
        Ok out
      | &s.fields is Fields.Named n   =
        out.push (format "{shown_vis}data {name}")
        it = n.named.iter!
        loop
          Some field = it.next! else break
          line = named_field field $ &vars
          out.push line
        Ok out

tuple_field : &syn.Field -> &[(String, String)] -> Result String String
tuple_field field vars =
  | not field.attrs.is_empty! or not inherited (&field.vis) = Err $ String.from "a tuple field with an attribute or a visibility has no lifted form yet"
  | _                                                       =
    raw   = lift_type $ &field.ty
    shown = crate.impls.rename_vars (&raw) vars
    Ok $ atom $ &shown

named_field : &syn.Field -> &[(String, String)] -> Result String String
named_field field vars =
  | not field.attrs.is_empty! = Err $ String.from "a field with an attribute has no lifted form yet"
  | _                         =
    field_vis = visibility $ &field.vis
    | &field.ident is Some ident =
      raw   = lift_type $ &field.ty
      shown = crate.impls.rename_vars (&raw) vars
      Ok $ format "  {field_vis}{ident} {(atom (&shown))}"
    | _                          = Err $ String.from "a named field with no name"

data_enum : &str -> &syn.ItemEnum -> Result (Vec String) String
data_enum source e =
  vars = crate.impls.type_vars $ &e.generics
  | not has_derive (&e.attrs) = Err $ String.from "Voltaic computes the derives of a `data` with none written, so a type that derives nothing has no `data` spelling"
  | _                         =
    start = attrs_end (&e.attrs) (e.span!.byte_range!.start)
    | has_comment $ &slice source start (e.span!.byte_range!.end) = Err $ String.from "a comment inside a type has nowhere to go in the lifted form"
    | e.variants.is_empty!                                        = Err $ String.from "an enum with no variants has no lifted form yet"
    | _                                                           =
      out       = lift_attrs source (&e.attrs) 0
      shown_vis = visibility $ &e.vis
      out.push (format "{shown_vis}data {e.ident}")
      it = e.variants.iter!.enumerate!
      loop
        Some pair = it.next! else break
        line = enum_variant pair.0 pair.1 $ &vars
        out.push line
      Ok out

enum_variant : usize -> &syn.Variant -> &[(String, String)] -> Result String String
enum_variant index variant vars =
  | not variant.attrs.is_empty! or variant.discriminant.is_some! = Err $ String.from "a variant with an attribute or a discriminant has no lifted form yet"
  | _                                                            =
    lead =
      | index == 0 = "="
      | _          = "|"
    fields = variant_fields (&variant.fields) vars
    Ok $ format "  {lead} {variant.ident}{fields}"

variant_fields : &syn.Fields -> &[(String, String)] -> Result String String
variant_fields fields vars =
  | fields is Fields.Unit      = Ok $ String.new!
  | fields is Fields.Unnamed u =
    out = String.new!
    it = u.unnamed.iter!
    loop
      Some field = it.next! else break
      raw   = lift_type $ &field.ty
      shown = crate.impls.rename_vars (&raw) vars
      out.push ' '
      out.push_str (&atom (&shown))
    Ok out
  | fields is Fields.Named n   =
    parts : Vec String = Vec.new!
    it = n.named.iter!
    loop
      Some field = it.next! else break
      part = field_part field vars
      parts.push part
    Ok $ format " {{ {(parts.join ", ")} }}"

field_part : &syn.Field -> &[(String, String)] -> Result String String
field_part field vars =
  | &field.ident is Some ident =
    raw   = lift_type $ &field.ty
    shown = crate.impls.rename_vars (&raw) vars
    Ok $ format "{ident} : {shown}"
  | _                          = Err $ String.from "a named field with no name"
```

`impl_type` names the type an inherent `impl` belongs to, and `lift_impl` lifts its
members, writing each method's receiver the way Voltaic does.

```voltaic
pub impl_type : &syn.ItemImpl -> Option String
impl_type i =
  | i.trait_.is_some! or not i.generics.params.is_empty! or i.generics.where_clause.is_some! or i.unsafety.is_some!                = None
  | i.self_ty.as_ref! is Type.Path p and p.qself.is_none! and p.path.segments.len! == 1 and p.path.segments[0].arguments.is_empty! = Some $ p.path.segments[0].ident.to_string!
  | _                                                                                                                              = None

pub lift_impl : &str -> &Forced -> &syn.ItemImpl -> &mut Vec Hatch -> Result Members String
lift_impl source forced i hatches =
  | impl_type i is Some ty =
    | not i.attrs.is_empty! or i.modifiers.defaultness.is_some! = Err $ String.from "an attributed impl has no lifted form yet"
    | _                                                         =
      open = i.brace_token.span.open!.byte_range!.end
      from = open
      methods : Vec (&syn.ImplItemFn) = Vec.new!
      it = i.items.iter!
      loop
        Some held = it.next! else break
        f    = impl_method held
        from = past_member source from (f.span!.byte_range!)
        methods.push f
      | has_comment $ &slice source from (i.brace_token.span.close!.byte_range!.start) = Err $ String.from "a comment between members has nowhere to go in the lifted form"
      | _                                                                              =
        receivers          = (methods.iter!.filter (f -> f.sig.receiver!.is_some!)).count!
        leading            = (methods.iter!.take_while (f -> f.sig.receiver!.is_some!)).count!
        under_type         = receivers == leading
        under : Vec String = Vec.new!
        top : Vec String   = Vec.new!
        each = methods.into_iter!
        loop
          Some f = each.next! else break
          named = plain_name f
          | f.sig.receiver!.is_some! and under_type =
            lines = lift_fn source forced (&as_item f) named 2 true hatches
            | not under.is_empty! = under.push String.new!
            under.extend lines
          | f.sig.receiver!.is_some!                =
            lines = lift_fn source forced (&as_item f) named 0 true hatches
            | not top.is_empty! = top.push String.new!
            top.extend (receiver_form lines $ &ty)
          | _                                       =
            lines = lift_fn source forced (&as_item f) (format "{ty}.{named}") 0 false hatches
            | not top.is_empty! = top.push String.new!
            top.extend lines
        Ok (Members ty: ty under: under top: top)
  | _                      = Err $ String.from "a trait impl or a generic impl has no lifted form yet"

method : &syn.ImplItem -> Option (&syn.ImplItemFn)
method (ImplItem.Fn f) = Some f
method _ = None

impl_method : &syn.ImplItem -> Result (&syn.ImplItemFn) String
impl_method held =
  | method held is Some f = Ok f
  | _                     = Err $ String.from "an impl holding a constant, a type or a macro has no lifted form yet"

plain_name : &syn.ImplItemFn -> Result String String
plain_name f =
  | f.modifiers.defaultness.is_some! = Err $ String.from "a `default` member has no lifted form yet"
  | _                                = Ok $ f.sig.ident.to_string!

pub past_member : &str -> usize -> std.ops.Range usize -> Result usize String
past_member source from range =
  | has_comment $ &slice source from range.start = Err $ String.from "a comment between members has nowhere to go in the lifted form"
  | _                                            = Ok range.end

receiver_form : Vec String -> &str -> Vec String
receiver_form lines ty =
  out : Vec String = Vec.new!
  seen_signature   = false
  done             = false
  it = lines.into_iter!
  loop
    Some line = it.next! else break
    | done or line.starts_with ' ' or line.starts_with '-' or line.starts_with '@' =
      out.push line
      ()
    | not seen_signature                                                           =
      seen_signature = true
      out.push line
      ()
    | _                                                                            =
      | line.find ' ' is Some space =
        name = (line.get (0..space)).unwrap_or ""
        rest = (line.get (space..line.len!)).unwrap_or ""
        out.push (format "{name} (it {ty}){rest}")
        done = true
      | _                           = out.push line
  out
```

`lift_use` lifts a `use` to an `import`, its path dotted, a group `.{a, b}` and a glob `.*`;
a `use` from the crate root, `use ::a`, has no 4.0 spelling. `lift_const` lifts a `const` to
the module-scope value `NAME : T = v`, which is a `const` without the keyword (doc 140
§10.9), and `lift_alias` a `type`. `as_item` treats a method as a free function for lifting.

```voltaic
pub lift_use : &syn.ItemUse -> Result (Vec String) String
lift_use u =
  | not u.attrs.is_empty! = Err $ String.from "an attributed `use` has no lifted form yet"
  | _                     =
    shown_vis = visibility $ &u.vis
    | u.leading_colon.is_some! = Err $ String.from "a `use` from the crate root, `use ::name`, has no Voltaic 4 spelling"
    | _                        =
      tree = use_tree $ &u.tree
      Ok $ vec $ format "{shown_vis}import {tree}"

use_tree : &syn.UseTree -> Result String String
use_tree tree =
  | tree is UseTree.Path p   =
    rest = use_tree $ &p.tree
    Ok $ format "{p.ident}.{rest}"
  | tree is UseTree.Name n   = Ok $ n.ident.to_string!
  | tree is UseTree.Rename r = Ok $ format "{r.ident} as {r.rename}"
  | tree is UseTree.Glob _   = Ok $ String.from "*"
  | tree is UseTree.Group g  =
    parts : Vec String = Vec.new!
    it = g.items.iter!
    loop
      Some one = it.next! else break
      shown = use_tree one
      parts.push shown
    Ok $ format "{{{(parts.join ", ")}}}"

pub lift_const : &str -> &syn.ItemConst -> Result (Vec String) String
lift_const source c =
  (no_generics $ &c.generics)?
  | has_comment $ &slice source (attrs_end (&c.attrs) (c.span!.byte_range!.start)) (c.span!.byte_range!.end) = Err $ String.from "a comment inside a constant has nowhere to go in the lifted form"
  | _                                                                                                        =
    out       = lift_attrs source (&c.attrs) 0
    shown_vis = visibility $ &c.vis
    shown_ty  = lift_type $ &c.ty
    value     = lift_expr $ &c.expr
    out.push (format "{shown_vis}{c.ident} : {shown_ty} = {value}")
    Ok out

pub lift_alias : &str -> &syn.ItemType -> Result (Vec String) String
lift_alias source t =
  vars = crate.impls.type_vars $ &t.generics
  out = lift_attrs source (&t.attrs) 0
  shown_vis = visibility $ &t.vis
  raw = lift_type $ &t.ty
  shown_ty = crate.impls.rename_vars (&raw) $ &vars
  names : Vec String = (vars.iter!.map (v -> format " {v.1}")).collect!
  spelled = names.concat!
  out.push (format "{shown_vis}type {t.ident}{spelled} = {shown_ty}")
  Ok out

pub as_item : &syn.ImplItemFn -> syn.ItemFn
as_item f = syn.ItemFn
  attrs: f.attrs.clone!
  vis: f.vis.clone!
  modifiers: f.modifiers.clone!
  sig: f.sig.clone!
  block: Box.new $ f.block.clone!
```
