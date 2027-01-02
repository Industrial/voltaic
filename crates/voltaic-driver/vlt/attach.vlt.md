# Members written at the top level

A method is written as a top-level function whose receiver parameter names its type, and
an associated constant or type as a top-level declaration with an owner. Rust wants each
inside an `impl`. `attach` moves them: it builds the instance blocks, chooses the class a
member belongs to by its name, and leaves everything else where it was.
[doc 96, Structural Classes](<../../../docs/96 - 98 - Structural Classes.md>) is the design.

`Rename` records a receiver binder that a body shadows. `Attached` describes one block
that was built: its class, the class's arguments, the target type, and whether it is a
blanket instance. `Known` is what is known about one class, namely its members' names,
its parameter count and its constants. `Placed` is one member on its way into a block.

```voltaic
import std.cell.RefCell

import voltaic_ast.{Constraint, Span}

@derive Debug Clone PartialEq Eq
pub data Rename
  pub binder   String
  pub shadowed (Vec Span)

@derive Debug Clone PartialEq Eq
pub data Attached
  at             usize
  pub class_name (Option String)
  pub class_args (Vec String)
  pub target     String
  pub owner      String
  pub blanket    bool
  pub span       Span

@derive Debug Clone PartialEq Eq
pub(crate) data Known
  pub(crate) class_name String
  pub(crate) names      (Vec String)
  pub(crate) params     (Option usize)
  constants             (Vec (String, TypeExpr))

data Placed
  member  ClassMember
  name    String
  target  TypeApp
  r#given (Option String)
  span    Span
```

`attach` starts from the classes published by upstream crates. `attach_items` first
scans for the classes this file declares, so a member may precede its class, and then
moves each item: a function with a receiver through `member_of` and `place`, an owned
constant or type directly, a module recursively. At the end the type variables of each
block's target are unbound and the bounds declared on state-indexed types are copied on.

```voltaic
pub attach : &mut Program -> &[Requirement] -> Vec Attached
attach program upstream = attach_items (&mut program.items) $ published upstream

pub(crate) published : &[Requirement] -> Vec Known
published upstream =
  classes : Vec Known = Vec.new!
  it = upstream.into_iter!
  loop
    Some r = it.next! else break
    | classes.iter_mut!.find (held -> held.class_name == r.class_name) is Some held =
      held.names.push r.name.clone!
      ()
    | _                                                                             = classes.push (Known
      class_name: r.class_name.clone!
      names: vec $ r.name.clone!
      params: None
      constants: Vec.new!)
  classes

attach_items : &mut Vec Item -> Vec Known -> Vec Attached
attach_items items known =
  taken = std.mem.take items
  classes = known.clone!
  ahead = known
  blocks : Vec Attached = Vec.new!
  scan = taken.iter!
  loop
    Some item = scan.next! else break
    | item is Item.Class c = ahead.push (requirements_of c)
    | _                    = ()
  it = taken.into_iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f                         =
      chosen = f.class_block.clone!
      pool   = pool_for (&chosen) classes.as_slice! $ ahead.as_slice!
      it1 = (split_receivers f).into_iter!
      loop
        Some group = it1.next! else break
        | member_of group pool.as_slice! items is Some placed = place items blocks pool.as_slice! placed $ chosen.clone!
    | item is Item.Const c and c.owner.is_some! =
      owner = c.owner.clone!.expect "the guard checked the owner"
      place items blocks classes.as_slice! (Placed
        name: c.name.text.clone!
        target: target_of (&owner.text) owner.span
        r#given: None
        span: c.span
        member: ClassMember.AssocConst
          name: c.name
          ty: c.ty
          value: Some c.value
          visibility: c.visibility
          leading: c.leading) None
    | item is Item.Type a and a.owner.is_some!  =
      owner = a.owner.clone!.expect "the guard checked the owner"
      place items blocks classes.as_slice! (Placed
        name: a.name.text.clone!
        target: target_of (&owner.text) owner.span
        r#given: None
        span: a.span
        member: ClassMember.AssocType
          name: a.name
          generics: a.generics
          value: Some a.ty
          leading: a.leading) None
    | item is Item.Class c                      =
      classes.push (requirements_of $ &c)
      items.push (Item.Class c)
    | item is Item.Module m                     =
      mut inner = m
      | &mut inner.items is Some nested =
        _ = attach_items nested $ classes.clone!
      items.push (Item.Module inner)
    | item is other                             = items.push other
  it = blocks.iter!
  loop
    Some block = it.next! else break
    | &mut items[block.at] is Item.Instance held = unbind_target_vars held
  declared = state_bounds $ items.as_slice!
  each = items.iter_mut!
  loop
    Some item = each.next! else break
    | item is Item.Instance held = constrain held $ declared
  blocks
```

A `data` declared in a function body keeps its class blocks in the body, as members
following it (#786). `attach_locals` visits every block with `Pass.Locals`, and
`local_block` attaches the members of one: it hands `attach_items` the classes and types
the block declares beside the members, so a class declared in the same body is known, and
puts the instances it builds where the first member stood. `Locals` holds the classes
known at module scope and collects what `class_block_problems` finds in each block.

```voltaic
@derive Debug PartialEq Eq
pub data Locals
  known    (Vec Known)
  problems (RefCell (Vec (String, String, Span)))

pub(crate) attach_locals : &mut Program -> &[Requirement] -> Vec (String, String, Span)
attach_locals program upstream =
  known = published upstream
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Class c = known.push (requirements_of c)
  plan = Locals known: known problems: (RefCell.new $ Vec.new!)
  crate.visit.rewrite_program program (crate.visit.Pass.Locals $ &plan)
  plan.problems.into_inner!

pub(crate) local_block : &mut Block -> &Locals -> ()
local_block block plan = 'done
  | not block.stmts.iter!.any (s -> local_member $ &s.expr) =
    break 'done ()
  items : Vec Item = Vec.new!
  each = block.stmts.iter!
  loop
    Some stmt = each.next! else break
    | &stmt.expr is Expr.Item { item, .. } and item.as_ref! is Item.Class c = items.push (Item.Class c.clone!)
    | &stmt.expr is Expr.Item { item, .. } and item.as_ref! is Item.Data d  = items.push (Item.Data d.clone!)
    | _                                                                     = ()
  kept : Vec Stmt      = Vec.new!
  first : Option usize = None
  taken = (std.mem.take $ &mut block.stmts).into_iter!
  loop
    Some stmt = taken.next! else break
    | local_member (&stmt.expr) and stmt.expr is Expr.Item { item, .. } =
      | first.is_none! =
        first = Some kept.len!
      items.push (*item)
    | _                                                                 = kept.push stmt
  plan.problems.borrow_mut!.extend (class_block_problems items.as_slice! $ plan.known.clone!)
  _ = attach_items (&mut items) $ plan.known.clone!
  built : Vec Stmt = Vec.new!
  out = items.into_iter!
  loop
    Some item = out.next! else break
    | item is Item.Class _ or Item.Data _ = ()
    | _                                   =
      span = item.span!
      built.push (Stmt
        expr: Expr.Item item: (Box.new item) span: span
        span: span
        leading: Vec.new!
        trailing: None)
  at = first.unwrap_or kept.len!
  ordered : Vec Stmt = Vec.new!
  placed = kept.into_iter!.enumerate!
  loop
    Some pair = placed.next! else break
    | pair.0 == at = ordered.extend (std.mem.take $ &mut built)
    ordered.push pair.1
  ordered.extend built
  block.stmts = ordered

local_member : &Expr -> bool
local_member e =
  | e is Expr.Item { item, .. } and item.as_ref! is Item.Fn f = f.member
  | _                                                         = false
```

`member_of` turns a function into a `Placed` member when it has a receiver, and `place`
finds or creates the block for its target and class.

```voltaic
unbind_target_vars : &mut InstanceDecl -> ()
unbind_target_vars block =
  vars : Vec String = (block.target.vars!.iter!.map (v -> TypeApp.rust_name v)).collect!
  | vars.is_empty! = ()
  | _              =
    it = block.members.iter_mut!
    loop
      Some member = it.next! else break
      | member is ClassMember.Method f = f.sig.generics.retain (g -> not vars.contains g)
    ()

member_of : FnDecl -> &[Known] -> &mut Vec Item -> Option Placed
member_of f classes items =
  decl = f
  | receiver_of decl is Some found =
    as_member decl found.0 $ &found.1.text
    bound = ~found.1.text.strip_prefix "impl "
    param = type_parameter $ &found.2
    target =
      | bound.is_some! = target_of param found.1.span
      | _              = target_of (&found.1.text) found.1.span
    Some (Placed
      name: decl.name.text.clone!
      target: target
      r#given: bound.map (b -> format "<{param}: {(.trim b)}>")
      span: decl.span
      member: ClassMember.Method decl)
  | _                              =
    | decl.owner.clone! is Some owner =
      decl.owner = None
      Some (Placed
        name: decl.name.text.clone!
        target: target_of (&owner.text) owner.span
        r#given: None
        span: decl.span
        member: ClassMember.Method decl)
    | _                               =
      | constant_of decl classes is Some placed = Some placed
      | _                                       =
        items.push (Item.Fn decl)
        None

place : &mut Vec Item -> &mut Vec Attached -> &[Known] -> Placed -> Option String -> ()
place items blocks classes placed chosen =
  class_name = chosen_class classes chosen $ &placed.name
  args       = written_args chosen $ class_name
  bound      = placed.r#given.clone!.unwrap_or_default!
  shown      = placed.target.rust_text!
  key        = format "{bound}{shown}"
  head       = placed.target.head.text.clone!
  bare       = placed.target.args.is_empty! and placed.r#given.is_none!
  exact      = blocks.iter!.position (b -> b.class_name == class_name and b.class_args == args and b.target == key)
  akin       = blocks.iter!.position (b -> b.class_name == class_name and b.class_args == args and not b.blanket and b.owner == head and (bare or b.target == head))
  | exact.or akin is Some found and &mut items[blocks[found].at] is Item.Instance existing =
    existing.span = (existing.span.0, placed.span.1)
    existing.members.push placed.member
    | not bare and existing.target.args.is_empty! =
      existing.target = placed.target
      blocks[found].target = key
    ()
  | _                                                                                      =
    blocks.push (Attached
      at: items.len!
      class_name: class_name.clone!
      class_args: args.clone!
      target: key
      owner: placed.target.head.text.clone!
      blanket: placed.r#given.is_some!
      span: placed.span)
    block = instance_of class_name args placed.target placed.span placed.member
    block.r#given = placed.r#given
    items.push (Item.Instance block)
    ()
```

`receiver_of` gives the position, type and binder of a function's receiver pattern.

```voltaic
pub receiver_of : &FnDecl -> Option (usize, TypeExpr, String)
receiver_of f = 'done
  first = f.clauses.first!
  it = first.patterns.iter!.enumerate!
  loop
    Some entry = it.next! else break
    | entry.1 is Pattern.Receiver { binder, ty, .. } =
      break 'done Some (entry.0, ty.clone!, binder.text.clone!)
  None

type_parameter : &str -> String
type_parameter binder =
  | binder == "self" = "S".to_string!
  | _                =
    chars = binder.chars!
    | chars.next! is Some first = format "{(.to_uppercase first)}{(.as_str chars)}"
    | _                         = "S".to_string!

constant_of : &FnDecl -> &[Known] -> Option Placed
constant_of decl classes =
  | not is_constant_name (&decl.name.text) = None
  | _                                      =
    | decl.clauses.as_slice! is [clause] =
      | clause.patterns.as_slice! is [Pattern.Binding owner] =
        | not owner.text.chars!.next!.is_some_and char.is_uppercase = None
        | _                                                         =
          | &clause.body is ClauseBody.Plain block =
            | block.stmts.as_slice! is [stmt] =
              ty = constant_type classes $ &decl.name.text
              Some (Placed
                name: decl.name.text.clone!
                target: target_of (&owner.text) owner.span
                r#given: None
                span: decl.span
                member: ClassMember.AssocConst
                  name: decl.name.clone!
                  ty: ty
                  value: Some $ stmt.expr.clone!
                  visibility: Visibility.Private
                  leading: decl.leading.clone!)
            | _                               = None
          | _                                      = None
      | _                                                    = None
    | _                                  = None

is_constant_name : &str -> bool
is_constant_name name = name.chars!.next!.is_some_and (c -> c.is_ascii_uppercase!) and name.chars!.all (c -> c.is_ascii_uppercase! or c.is_ascii_digit! or c == '_')

constant_type : &[Known] -> &str -> Option TypeExpr
constant_type classes name = 'done
  it = classes.iter!.rev!
  loop
    Some held = it.next! else break
    | not parameterised held and held.constants.iter!.find (pair -> pair.0 == name) is Some pair =
      break 'done Some $ pair.1.clone!
  None
```

The questions asked of the known classes: which class declares a member of this name,
what a class's head and arguments are, and which class a member was written under.
`class_block_problems` reports a member written under a class that does not declare it.

```voltaic
pub(crate) requirements_of : &ClassDecl -> Known
requirements_of c =
  names     = Vec.new!
  constants = Vec.new!
  it = c.members.iter!
  loop
    Some member = it.next! else break
    | member is ClassMember.Method f                    = names.push f.name.text.clone!
    | member is ClassMember.AssocConst { name, ty, .. } =
      names.push name.text.clone!
      constants.push (name.text.clone!, ty.clone!)
    | member is ClassMember.AssocType { name, .. }      = names.push name.text.clone!
  Known
    class_name: c.name.text.clone!
    names: names
    params: Some $ c.params.len!
    constants: constants

pub(crate) parameterised : &Known -> bool
parameterised held = held.params.is_some_and (n -> n > 0)

pub(crate) attaching_class : &[Known] -> &str -> Option String
attaching_class classes member = 'done
  it = classes.iter!.rev!
  loop
    Some held = it.next! else break
    | not parameterised held and held.names.iter!.any (n -> n == member) =
      break 'done Some $ held.class_name.clone!
  None

pool_for : &Option String -> &[Known] -> &[Known] -> Vec Known
pool_for chosen classes ahead =
  | chosen.is_some! = ahead.to_vec!
  | _               = classes.to_vec!

pub(crate) class_head : &str -> String
class_head written =
  head  = ((written.split_once '<').map (pair -> pair.0)).unwrap_or written
  first = head.split_whitespace!.next!
  (first.unwrap_or $ head.trim!).to_string!

pub(crate) class_args : &str -> Vec String
class_args written =
  | written.split_once '<' is Some pair =
    tail  = pair.1
    inner = (tail.strip_suffix '>').unwrap_or tail
    args  = Vec.new!
    piece = String.new!
    depth = 0
    it = inner.chars!
    loop
      Some c = it.next! else break
      | c == ',' and depth == 0 =
        args.push (piece.trim!.to_string!)
        piece = String.new!
      | _                       =
        | c == '<' or c == '(' or c == '[' =
          depth += 1
        | c == '>' or c == ')' or c == ']' =
          depth -= 1
        piece.push c
    | not piece.trim!.is_empty! = args.push (piece.trim!.to_string!)
    args
  | _                                   = Vec.new!

written_args : &Option String -> &Option String -> Vec String
written_args chosen class_name =
  | chosen is Some written and class_name.as_ref! == Some (&class_head written) = class_args written
  | _                                                                           = Vec.new!

chosen_class : &[Known] -> &Option String -> &str -> Option String
chosen_class classes chosen member = 'done
  | chosen is Some written =
    named = class_head written
    | classes.iter!.any (k -> k.class_name == named and k.names.iter!.any (n -> n == member)) =
      break 'done Some named
  ~attaching_class classes member

pub(crate) class_block_problems : &[Item] -> Vec Known -> Vec (String, String, Span)
class_block_problems items known =
  classes = known
  scan = items.iter!
  loop
    Some item = scan.next! else break
    | item is Item.Class c = classes.push (requirements_of c)
    | _                    = ()
  found : Vec (String, String, Span) = Vec.new!
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and &f.class_block is Some written =
      named  = class_head written
      member = f.name.text.clone!
      | state_indexed items $ &named                                                                                                        = ()
      | not classes.iter!.any (k -> k.class_name == named)                                                                                  = found.push (named.clone!, format "`{named}` is not a class, so `{member}` cannot be implemented under it", f.span)
      | not classes.iter!.any (k -> k.class_name == named and k.names.iter!.any (n -> n == &member))                                        = found.push (named.clone!, format "`{member}` is not a member of the class `{named}`", f.span)
      | classes.iter!.rev!.find (k -> k.class_name == named) is Some held and held.params.is_some_and (n -> n != (class_args written).len!) =
        wanted = held.params.unwrap_or_default!
        count  = (class_args written).len!
        found.push (named.clone!, format "`{named}` takes {wanted} type arguments and the block gives it {count}, so `{member}` cannot be implemented under it", f.span)
    | item is Item.Module m and &m.items is Some nested    = found.extend (class_block_problems nested.as_slice! $ classes.clone!)
    | _                                                    = ()
  found
```

`as_member` rewrites a function into the member form, with its receiver as `self`.

```voltaic
target_of : &str -> Span -> TypeApp
target_of text span =
  args = Vec.new!
  head = text
  | text.split_once '<' is Some pair =
    head = pair.0
    it = (pair.1.trim_end_matches '>').split ','
    loop
      Some arg = it.next! else break
      args.push (Ident text: (arg.trim!.to_string!) span: span)
  TypeApp head: (Ident text: head.to_string! span: span) args: args span: span

as_member : &mut FnDecl -> usize -> &str -> ()
as_member decl at target =
  binders : Vec String = Vec.new!
  it = decl.clauses.iter_mut!
  loop
    Some clause = it.next! else break
    | clause.patterns.get_mut at is Some slot =
      named =
        | slot is Pattern.Receiver { binder, .. } = Some $ binder.clone!
        | slot is Pattern.Wildcard span           = Some (Ident text: "self".to_string! span: (*span))
        | _                                       = None
      | named is Some binder =
        | binder.text != "self" and not binders.contains (&binder.text) = binders.push binder.text.clone!
        *slot = Pattern.Binding (Ident text: "self".to_string! span: binder.span)
  | decl.sig.params.get_mut at is Some param =
    param.name.text = "self".to_string!
    | &mut param.ty is Some ty =
      written  = ty.text.clone!
      stripped = (written.trim_start_matches "&mut ").trim_start_matches '&'
      | stripped == target =
        ty.text = format "{(written.strip_suffix target).unwrap_or_default!}self"
  voltaic_parser.as_method $ &mut decl.sig
  rename_receivers decl $ binders.as_slice!
```

`it_items` settles the receiver of each member in an instance or class block: an unsigned
member's first parameter becomes `self`, and a clause may bind it as `it`. Then
`rename_site` renames uses of a receiver binder where no inner binding shadows it.

```voltaic
pub local_site : &mut Expr -> ()
local_site e =
  | e is Expr.Item { item, .. } = it_items $ std.slice.from_mut $ item.as_mut!

pub it_items : &mut [Item] -> ()
it_items items =
  each = items.iter_mut!
  loop
    Some item = each.next! else break
    | item is Item.Instance block = it_members $ &mut block.members
    | item is Item.Class c        = it_members $ &mut c.members
    | item is Item.Module m       =
      | &mut m.items is Some nested = it_items nested
    | _                           = ()

it_members : &mut [ClassMember] -> ()
it_members members =
  each = members.iter_mut!
  loop
    Some member = each.next! else break
    | member is ClassMember.Method decl = it_receiver decl

it_receiver : &mut FnDecl -> ()
it_receiver decl = 'done
  signed   = decl.sig.params.iter!.position (p -> ["self", "&self", "&mut self", "mut self"].contains (&p.name.text.as_str!))
  unsigned = signed.is_none! and unsigned_it decl
  at =
    | signed is Some found = found
    | unsigned             = 0
    | _                    =
      break 'done ()
  | unsigned and decl.sig.params.get_mut 0 is Some first =
    first.name.text = "self".to_string!
  wanted = false
  each = decl.clauses.iter_mut!
  loop
    Some clause = each.next! else break
    | clause.patterns.get_mut at is Some slot and slot is Pattern.Binding binder and binder.text == "it" =
      wanted = true
      *slot = Pattern.Binding (Ident text: "self".to_string! span: binder.span)
  | wanted = rename_receivers decl $ &["it".to_string!]

unsigned_it : &FnDecl -> bool
unsigned_it decl =
  | decl.sig.params.iter!.any (p -> p.ty.is_some!) = false
  | _                                              =
    | decl.clauses.first! is Some clause =
      | clause.patterns.first! is Some (Pattern.Binding binder) = binder.text == "it"
      | _                                                       = false
    | _                                  = false

rename_receivers : &mut FnDecl -> &[String] -> ()
rename_receivers decl binders =
  shadows = crate.scope.bound_in_fn decl
  it = binders.into_iter!
  loop
    Some binder = it.next! else break
    rename = Rename
      binder: binder.clone!
      shadowed: ((shadows.iter!.filter (pair -> &pair.0 == binder)).map (pair -> pair.1)).collect!
    crate.visit.rewrite_fn decl (Pass.Receiver $ &rename)

pub rename_site : &mut Expr -> &Rename -> ()
rename_site e rename =
  | e is Expr.Ident id and id.text == rename.binder and not rename.shadowed.iter!.any (s -> s.0 <= id.span.0 and id.span.1 <= s.1) =
    id.text = "self".to_string!

instance_of : Option String -> Vec String -> TypeApp -> Span -> ClassMember -> InstanceDecl
instance_of class_name args target span member =
  at = target.span
  InstanceDecl
    r#class: class_name.map (named -> TypeApp
      head: Ident text: named span: at
      args: (args.iter!.map (a -> Ident text: a.clone! span: at)).collect!
      span: at)
    target: target
    constraints: Vec.new!
    r#given: None
    members: vec member
    is_unsafe: false
    span: span
    leading: Vec.new!
```

A function whose clauses name different receiver types is several members.
`split_receivers` cuts it into one function per run of clauses with the same receiver. A
constant's equations, `SIDES Square = 4` and `SIDES Circle = 0`, are cut the same way, by
the type each names, so that each fills its own type's constant (#521).

```voltaic
pub split_receivers : FnDecl -> Vec FnDecl
split_receivers f =
  starts = group_starts $ f
  | starts.len! < 2 = vec f
  | _               =
    shell = f
    clauses = std.mem.take $ &mut shell.clauses
    groups : Vec FnDecl = Vec.new!
    it = clauses.into_iter!.enumerate!
    loop
      Some pair = it.next! else break
      clause = pair.1
      | starts.contains (&pair.0)     =
        group = shell.clone!
        group.span = clause.span
        | pair.0 > 0 =
          group.leading = clause.leading.clone!
          rename_params (&mut group) $ &clause
        group.clauses.push (unled clause)
        groups.push group
      | groups.last_mut! is Some last =
        last.span = (last.span.0, clause.span.1)
        last.clauses.push clause
    groups[0].span = (shell.span.0, groups[0].span.1)
    groups

group_starts : &FnDecl -> Vec usize
group_starts f =
  starts : Vec usize   = Vec.new!
  held : Option String = None
  it = f.clauses.iter!.enumerate!
  loop
    Some pair = it.next! else break
    key = receiver_key pair.1 $ is_constant_name $ &f.name.text
    | pair.0 == 0       =
      starts.push 0
      held = key
    | key is Some named =
      | held.as_ref! is Some was and was != &named = starts.push pair.0
      held = Some named
  starts

unled : Clause -> Clause
unled clause =
  bare = clause
  bare.leading = Vec.new!
  bare

receiver_key : &Clause -> bool -> Option String
receiver_key clause constant = 'done
  it = clause.patterns.iter!
  loop
    Some pattern = it.next! else break
    | pattern is Pattern.Receiver { ty, .. } =
      break 'done Some $ ty.text.clone!
  | constant and clause.patterns.as_slice! is [Pattern.Binding owner] and owner.text.chars!.next!.is_some_and char.is_uppercase = Some owner.text.clone!
  | _                                                                                                                           = None

rename_params : &mut FnDecl -> &Clause -> ()
rename_params decl clause =
  it = clause.patterns.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | decl.sig.params.get_mut pair.0 is Some param =
      param.name.text =
        | pair.1 is Pattern.Binding binder or Pattern.Receiver { binder, .. } = binder.text.clone!
        | _                                                                   = format "__vlt_a{pair.0}"
```

`state_bounds` and `constrain` carry the constraints of a type indexed by a state onto
the instances built for it.

```voltaic
state_indexed : &[Item] -> &str -> bool
state_indexed items named = items.iter!.any (i -> indexes i named)

indexes : &Item -> &str -> bool
indexes (Item.Data d) named = d.name.text == named and not d.params.is_empty!
indexes _ _ = false

state_bounds : &[Item] -> Vec (String, Vec Ident, Vec Constraint)
state_bounds items =
  found = Vec.new!
  walk = items.iter!
  loop
    Some item = walk.next! else break
    | item is Item.Data d and not d.bounds.is_empty! = found.push (d.name.text.clone!, d.params.clone!, d.bounds.clone!)
  found

constrain : &mut InstanceDecl -> &[(String, Vec Ident, Vec Constraint)] -> ()
constrain block declared =
  | block.r#given.is_some! = ()
  | _                      =
    | declared.iter!.find (d -> d.0 == block.target.head.text) is Some held =
      added : Vec Constraint = Vec.new!
      at : usize             = 0
      loop
        Some arg = block.target.args.get at else break
        Some param = held.1.get at else break
        at += 1
        | not TypeApp.is_var (&arg.text) = ()
        | _                              =
          bounds = held.2.iter!
          loop
            Some c = bounds.next! else break
            fresh = not block.constraints.iter!.any (k -> k.var.text == arg.text and k.trait_name.text == c.trait_name.text)
            | c.var.text == param.text and fresh = added.push (Constraint trait_name: c.trait_name.clone! var: arg.clone! span: c.span)
      block.constraints.extend added
      ()
    | _                                                                     = ()
    ()
```
