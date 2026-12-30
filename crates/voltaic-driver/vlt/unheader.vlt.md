# Removing `instance` headers, for the migrator

The current generation writes a member by naming its type in its own signature; the
previous one grouped members under an `instance` header. This module decides, for each
header in a file, whether it can go, and produces the members as top-level items when
it can. [`attach`](attach.vlt.md) is the inverse and puts them back for the emitter.
[doc 96, Structural Classes](<../../../docs/96 - 98 - Structural Classes.md>) is the design.

A `Header` is the verdict for one block. `Goes` means the members can stand alone.
`Keeps` means the header carries something a member cannot, and is still accepted.
`Stuck` means it should go and cannot, with the reason.

```voltaic
import voltaic_ast.{Span, TriviaKind, TypeApp}

import crate.attach.{attaching_class, published, requirements_of}
```

A `Kept` is a stuck block for the migration report, and a `Spread` a removed block
with the items that replace it.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Header
  = Goes
  | Keeps
  | Stuck String

@derive Debug Clone PartialEq Eq
pub data Kept
  pub span   Span
  pub target String
  pub reason String

@derive Debug Clone PartialEq Eq
pub data Spread
  pub span  Span
  pub items (Vec Item)
```

`unheader` returns the spreads and the stuck blocks of a program. `headers` returns
only the verdicts, each at the span of the `instance` keyword.

```voltaic
pub unheader : &Program -> &[Requirement] -> (Vec Spread, Vec Kept)
unheader program upstream =
  mut spreads = Vec.new!
  mut kept    = Vec.new!
  unheader_items (&program.items) (published upstream) spreads $ kept
  (spreads, kept)

pub headers : &Program -> &[Requirement] -> Vec (Span, Header)
headers program upstream =
  mut found = Vec.new!
  headers_in (&program.items) (published upstream) $ found
  found

headers_in : &[Item] -> Vec Known -> &mut Vec (Span, Header) -> ()
headers_in items known found =
  classes = known
  it = items.into_iter!
  loop
    Some item = it.next! else break
    | item is Item.Class c        = classes.push (requirements_of c)
    | item is Item.Module m       =
      | &m.items is Some nested = headers_in nested classes.clone! found
    | item is Item.Instance block = found.push ((block.span.0, block.span.0 + 8), header_of block $ classes.as_slice!)
    | _                           = ()

unheader_items : &[Item] -> Vec Known -> &mut Vec Spread -> &mut Vec Kept -> ()
unheader_items items known spreads kept =
  classes = known
  it = items.into_iter!
  loop
    Some item = it.next! else break
    | item is Item.Class c        = classes.push (requirements_of c)
    | item is Item.Module m       =
      | &m.items is Some nested = unheader_items nested classes.clone! spreads kept
    | item is Item.Instance block =
      | header_of block classes.as_slice! is Header.Goes         = spreads.push (Spread span: block.span items: (spread $ block.clone!))
      | header_of block classes.as_slice! is Header.Keeps        = ()
      | header_of block classes.as_slice! is Header.Stuck reason = kept.push (Kept span: block.span target: block.target.rust_text! reason: reason)
    | _                           = ()
```

`header_of` decides one block. It keeps a header that is `unsafe`, constrained,
attributed, over a type variable, or for a class with arguments or parameters, and a
block with no `instance` written at all, whose class starts where the block does: a
top-level class block for a type declared elsewhere, Voltaic 4's spelling (#530), or a
block under a type. It is
stuck when a member would attach to a different class once the header is gone, when a
member takes no `self` and the target cannot be written as an owner, or when the
target has arguments and no member's receiver can carry them.

```voltaic
pub(crate) header_of : &InstanceDecl -> &[Known] -> Header
header_of block classes = 'done
  | block.is_unsafe or not block.constraints.is_empty! or block.r#given.is_some! or block.members.is_empty! or block.leading.iter!.any (t -> t.kind == TriviaKind.Attribute) or block.r#class.as_ref!.is_some_and (named -> named.head.span.0 <= block.span.0) or (TypeApp.is_var $ &block.target.head.text) = Header.Keeps
  | _                                                                                                                                                                                                                                                                                                        =
    wanted =
      | &block.r#class is None       = None
      | &block.r#class is Some named =
        | not named.args.is_empty! =
          break 'done Header.Keeps
        Some held = classes.iter!.rev!.find (k -> k.class_name == named.head.text) else break 'done Header.Keeps
        | held.names.is_empty! or crate.attach.parameterised held =
          break 'done Header.Keeps
        Some $ named.head.text.clone!
    received = block.members.iter!.any takes_self
    | not block.target.args.is_empty! and not received = Header.Stuck $ String.from "no member takes `self`, so no receiver can carry the target's arguments"
    | _                                                =
      owned = block.target.head.text.chars!.next!.is_some_and char.is_uppercase
      it = block.members.iter!
      loop
        Some member = it.next! else break
        name = member_name member
        | attaching_class classes (&name) != wanted =
          break 'done Header.Stuck $ format "`{name}` would attach to a different impl without the header"

        | not owned and not takes_self member =
          break 'done Header.Stuck $ format "`{name}` takes no `self`, and `{block.target.head.text}` cannot be written as its owner"

        | member is ClassMember.AssocConst { value = None, .. } or ClassMember.AssocType { value = None, .. } =
          break 'done Header.Stuck $ format "`{name}` has no value"
        | _                                                                                                   = ()
      Header.Goes
```

`spread` turns a block's members into items. `unheaded` rewrites a method so its
receiver names the target type, and `owned_by` gives a member without a receiver the
type as its owner.

```voltaic
member_name : &ClassMember -> String
member_name member =
  | member is ClassMember.Method f                                                      = f.name.text.clone!
  | member is ClassMember.AssocConst { name, .. } or ClassMember.AssocType { name, .. } = name.text.clone!

takes_self : &ClassMember -> bool
takes_self (ClassMember.Method f) = (self_at f).is_some!
takes_self _ = false

self_at : &FnDecl -> Option usize
self_at f =
  first = f.clauses.first!
  ~first.patterns.iter!.position is_self

is_self : &Pattern -> bool
is_self (Pattern.Binding binder) = binder.text == "self"
is_self _ = false

receiver_type : &TypeApp -> String
receiver_type target =
  | target.args.is_empty! = target.head.text.clone!
  | _                     =
    args : Vec (&str) = (target.args.iter!.map (a -> a.text.as_str!)).collect!
    format "{target.head.text}<{(.join ", " args)}>"

spread : InstanceDecl -> Vec Item
spread block =
  head  = block.target.head.clone!
  shown = receiver_type $ &block.target
  out   = Vec.new!
  it = block.members.into_iter!
  loop
    Some member = it.next! else break
    out.extend (item_of member (&head) $ shown)
  out

item_of : ClassMember -> &Ident -> &str -> Option Item
item_of member head shown =
  | member is ClassMember.Method f                                                         = Some $ Item.Fn $ unheaded f head shown
  | member is ClassMember.AssocConst { name, ty, value = Some value, visibility, leading } = Some $ Item.Const (ConstDecl
    span: name.span
    name: name
    owner: Some $ head.clone!
    ty: ty
    value: value
    is_static: false
    inferred: false
    visibility: visibility
    leading: leading)
  | member is ClassMember.AssocType { name, generics, value = Some value, leading }        = Some $ Item.Type (TypeAlias
    span: name.span
    name: name
    generics: generics
    owner: Some $ head.clone!
    ty: value
    visibility: Visibility.Private
    leading: leading)
  | _                                                                                      = None

unheaded : FnDecl -> &Ident -> &str -> FnDecl
unheaded f head shown =
  mut decl = f
  | (self_at $ decl) is Some at =
    it = decl.clauses.iter_mut!
    loop
      Some clause = it.next! else break
      | clause.patterns.get_mut at is Some slot and bound_self slot is Some binder =
        *slot = Pattern.Receiver
          ty: TypeExpr text: shown.to_string! span: binder.span
          span: binder.span
          binder: binder
    decl
  | _                           = owned_by decl head

owned_by : FnDecl -> &Ident -> FnDecl
owned_by f head =
  decl = f
  decl.owner = Some $ head.clone!
  decl

bound_self : &Pattern -> Option Ident
bound_self pattern =
  | pattern is Pattern.Binding binder and binder.text == "self" = Some $ binder.clone!
  | _                                                           = None
```
