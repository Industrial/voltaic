# Open records

A parameter typed `{ name String .. }` accepts any record that has those fields. Rust
has no such type. The parameter becomes a generic bounded by a generated trait with a
getter per field, and each record type that reaches the function gets an
implementation. The work is in two halves, around inference: `open` rewrites the
signatures before Lattice runs, and `close` generates the trait implementations from
what Lattice found.

A `Field` is a name and a type. An `Opening` is one open parameter: its function and
position, the generic and trait generated for it, and whether the function must be
copied per record. `Plan` is the state of the walk over one function's body, and
`Renames` the call sites to redirect to a copy.

```voltaic
import std.cell.RefCell
import std.path.Path

import voltaic_ast.{BinaryOp, Expr, FnDecl, Ident, InlineRust, Item, Pattern, Program, Span, StrInterpPart, TypeExpr, UnaryOp, Visibility, primitive_type}
import voltaic_diag.Code
import voltaic_lattice.{Declarations, Outcome, Store, Ty}

import crate.annotate.Unresolved
import crate.visit.Pass

@derive Debug Clone PartialEq Eq
pub data Field
  pub name String
  pub ty   String

@derive Debug Clone PartialEq Eq
pub data Opening
  pub function   String
  pub index      usize
  pub generic    String
  pub prefix     String
  pub fields     (Vec Field)
  pub trait_name String
  pub span       Span
  pub copies     bool
  pub public     bool

  pub shown : String
  shown =
    spelled : Vec String = (fields.iter!.map (x -> format "{x.name} {x.ty}")).collect!
    format "{{ {(spelled.join " ")} .. }}"

@derive Debug PartialEq Eq
pub data Plan
  pub binders (Vec String)
  pub fields  (Vec Field)
  pub rewrite bool
  pub seen    (RefCell (Vec (Span, String)))
  pub safe    (RefCell (Vec Span))

@derive Debug PartialEq Eq
pub data Renames
  pub sites (Vec (Span, String))
  pub named (Option (String, String))
```

The help texts of the refusals.

```voltaic
SHAPE_HELP : &str
SHAPE_HELP = "an open record, `{{ name String .. }}`, is the whole type of a function's parameter or a reference to one, as in `&{{ name String .. }}`. Each field's type is written out, and is not itself an open record (#143)."

COPY_HELP : &str
COPY_HELP = "a function over an open record that moves a field out of a parameter it takes by value is copied once per record it is called with, so each use must be a call whose argument fixes the record. Bind the argument to a name of a record type first, or take the parameter by reference, `&{{ .. }}`, which needs no copies (#143)."

PUBLISH_HELP : &str
PUBLISH_HELP = "a copy is made in the file that calls it, once per record, so it has no one name another file could import. Take the parameter by reference, `&{{ .. }}`, and read the field through it: that lowers to one generic function another file can call. Or keep the function private (#143)."

FIELD_HELP : &str
FIELD_HELP = "a record reaches a function over an open record only if it has every field the record type names, at the type it names. Add the field to the record, or call the function with a record that has it (#143)."
```

`open` finds every parameter whose type is an open record and replaces it with a fresh
generic. It refuses an open record anywhere but as a whole parameter type or a
reference to one. A function that moves a field out of a parameter taken by value
cannot go through getters, so it is marked to be copied; a public function in that
position is refused, because a copy has no name another file could import.

```voltaic
pub(crate) open : &mut Program -> (Vec Opening, Vec Unresolved)
open program =
  openings : Vec Opening        = Vec.new!
  refused : Vec Unresolved      = Vec.new!
  traits : Vec (String, String) = Vec.new!
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Fn f =
      | f.sig.ret.as_ref!.is_some_and (r -> r.text.contains '{') =
        refused.push (refusal f.sig.span (format "`{f.name.text}` returns an open record, and an open record is a parameter's type") $ SHAPE_HELP.to_string!)
        ()
      | _                                                        =
        mut index = 0
        loop
          | not (index < f.sig.params.len!) =
            break
          at = index
          index += 1
          | f.sig.params[at].ty.clone! is Some written =
            | not written.text.contains '{' = ()
            | _                             =
              parsed = parse_record $ &written.text
              | &parsed is Err shown          = refused.push (refusal written.span shown.clone! $ SHAPE_HELP.to_string!)
              | parsed is Ok (prefix, fields) =
                generic = fresh_generic $ &f.sig.generics
                keyed : Vec String = (fields.iter!.map (x -> format "{x.name}: {x.ty}")).collect!
                key = keyed.join ", "
                trait_name =
                  | traits.iter!.find (t -> t.0 == key) is Some held = held.1.clone!
                  | _                                                =
                    made = trait_for fields.as_slice! $ traits.as_slice!
                    traits.push (key.clone!, made.clone!)
                    made
                copies = prefix.is_empty! and moves f at fields.as_slice!
                f.sig.params[at].ty = Some (TypeExpr text: (format "{prefix}{generic}") span: written.span)
                f.sig.generics.push generic.clone!
                f.sig.bounds.push (generic.clone!, trait_name.clone!)
                openings.push (Opening
                  function: f.name.text.clone!
                  index: at
                  generic: generic
                  prefix: prefix
                  fields: fields
                  trait_name: trait_name
                  span: written.span
                  copies: copies
                  public: f.visibility != Visibility.Private)
  (openings, refused)
```

`close` asks the outcome which record type reaches each opening at each call. A record
lacking a named field is refused with the field. Otherwise it declares the trait and
an implementation per record, or makes a copy of the function per record and renames
the calls.

```voltaic
pub(crate) close : &mut Program -> &[Opening] -> &Store -> &Outcome -> &Declarations -> Vec Unresolved
close program openings store outcome known =
  | openings.is_empty! = Vec.new!
  | _                  =
    refused : Vec Unresolved = Vec.new!
    owners : Vec (String, Vec String) = Vec.new!
    fallback : Vec String = Vec.new!
    copied : Vec (usize, Vec String) = Vec.new!
    sites : Vec (Span, String) = Vec.new!
    named : RefCell (Vec (String, Span)) = RefCell.new $ Vec.new!
    crate.visit.rewrite_program program (Pass.Mentions $ &named)
    mentions : Vec (String, Span) = named.into_inner!
    at = 0
    loop
      | not (at < openings.len!) =
        break
      opening = &openings[at]
      at += 1
      | (span_of program $ &opening.function) is Some home =
        | opening.copies and (opening.public or (openings.iter!.filter (o -> o.function == opening.function)).count! > 1) =
          shown =
            | opening.public = format "`{opening.function}` moves a field out of its record, so it is copied once per record, and a copy cannot be published"
            | _              = format "`{opening.function}` moves fields out of two records, and a copy is made for one record at a time"
          help =
            | opening.public = PUBLISH_HELP.to_string!
            | _              = COPY_HELP.to_string!
          refused.push (refusal opening.span shown help)
          ()
        | _                                                                                                               =
          mut found : Vec String = Vec.new!
          each = mentions.iter!
          loop
            Some one = each.next! else break
            place = one.1
            | one.0 != opening.function or home.0 <= place.0 and place.1 <= home.1 = ()
            | _                                                                    =
              | owner_at store outcome known opening one.1 is Some owner =
                | lacking opening (&owner) known is Some shown = refused.push (Unresolved
                  name: FIELD_HELP.to_string!
                  shown: shown
                  span: one.1
                  code: Code.MissingField
                  related: vec (opening.span, format "`{opening.function}`'s record type"))
                | _                                            =
                  | opening.copies = sites.push (one.1, copy_name (&opening.function) $ &owner)

                  | not found.contains (&owner) = found.push owner
              | _                                                        =
                | opening.copies = refused.push (refusal one.1 (format "Lattice cannot tell which record reaches `{opening.function}` here, and `{opening.function}` is copied once per record") $ COPY_HELP.to_string!)

                | not fallback.contains (&opening.trait_name) = fallback.push opening.trait_name.clone!
          | opening.copies                                                      =
            copied.push (at - 1, found)
            ()
          | owners.iter_mut!.find (o -> o.0 == opening.trait_name) is Some held =
            mut each = found.into_iter!
            loop
              Some owner = each.next! else break
              | not held.1.contains (&owner) = held.1.push owner
            ()
          | _                                                                   = owners.push (opening.trait_name.clone!, found)
    | not refused.is_empty! = refused
    | _                     =
      it = openings.iter!
      loop
        Some opening = it.next! else break
        | opening.copies = ()
        | _              =
          each = program.items.iter_mut!
          loop
            Some item = each.next! else break
            | item is Item.Fn f and f.name.text == opening.function = rewrite_with f opening.index $ opening.fields.clone!
      it = copied.into_iter!
      loop
        Some pair = it.next! else break
        copy_out program (&openings[pair.0]) $ pair.1.as_slice!
      | not sites.is_empty! = crate.visit.rewrite_program program (Pass.Rename $ &Renames sites: sites named: None)
      it = owners.into_iter!
      loop
        Some pair = it.next! else break
        mut every = pair.1
        | fallback.contains (&pair.0) = every.extend (candidates openings (&pair.0) known $ every.as_slice!)
        declare program openings (&pair.0) $ every.as_slice!
      refused
```

The hooks. `record_site` rewrites a field read on an open parameter into a getter
call, and `rename_site` points a call at its copy.

```voltaic
pub(crate) record_site : &mut Expr -> &Plan -> ()
record_site e plan = 'done
  | not plan.rewrite =
    note e plan
    ()
  | _                =
    | field_of e plan is Some found =
      Expr::Field {
        recv,
        name,
        ..
      } = e else break 'done ()
      receiver = (**recv).clone!
      accessor = Ident
        text: format "__vlt_{name.text}"
        span: name.span
      at = found.0
      *e = Expr.Paren
        inner: Box.new (Expr.Unary
          op: UnaryOp.Deref
          operand: Box.new (Expr.Dot recv: (Box.new receiver) name: accessor args: Vec.new! span: at)
          span: at)
        span: at
      ()
    | _                             = ()
    ()

pub(crate) rename_site : &mut Expr -> &Renames -> ()
rename_site e renames =
  | e is Expr.Ident id =
    | &renames.named is Some (from, to) and id.text == *from      =
      id.text = to.clone!
    | renames.sites.iter!.find (s -> s.0 == id.span) is Some site =
      id.text = site.1.clone!
    ()
  | _                  = ()
```

What the body walk records: which fields are read, and which reads are safe to turn
into getters.

```voltaic
note : &Expr -> &Plan -> ()
note e plan =
  | field_of e plan is Some found                                                         = plan.seen.borrow_mut!.push found
  | e is Expr.Dot { recv, .. }                                                            = mark recv plan
  | e is Expr.Index { recv, .. }                                                          = mark recv plan
  | e is Expr.Unary { op, operand, .. } and (*op == UnaryOp.Ref or *op == UnaryOp.RefMut) = mark operand plan
  | e is Expr.Binary { op, lhs, rhs, .. } and compares (*op)                              =
    mark lhs plan
    mark rhs plan
  | e is Expr.StrInterp { parts, .. }                                                     =
    it = parts.iter!
    loop
      Some part = it.next! else break
      | part is StrInterpPart.Interp { expr, .. } = mark expr plan
    ()
  | _                                                                                     = ()

mark : &Expr -> &Plan -> ()
mark e plan =
  | e is Expr.Paren { inner, .. } = mark inner plan
  | field_of e plan is Some found = plan.safe.borrow_mut!.push found.0
  | _                             = ()

compares : BinaryOp -> bool
compares (BinaryOp.Eq or BinaryOp.Ne or BinaryOp.Lt or BinaryOp.Gt or BinaryOp.Le or BinaryOp.Ge) = true
compares _ = false

field_of : &Expr -> &Plan -> Option (Span, String)
field_of e plan = 'done
  Expr::Field {
    recv,
    name,
    span,
  } = e else break 'done None
  | &**recv is Expr.Ident id =
    | plan.binders.contains (&id.text) and plan.fields.iter!.any (x -> x.name == name.text) = Some (*span, name.text.clone!)
    | _                                                                                     = None
  | _                        = None

binders_of : &FnDecl -> usize -> Vec String
binders_of f index =
  found : Vec String = Vec.new!
  it = f.clauses.iter!
  loop
    Some clause = it.next! else break
    | clause.patterns.get index is Some (Pattern.Binding id) and not found.contains (&id.text) = found.push id.text.clone!
  | found.is_empty! and f.sig.params.get index is Some param = found.push param.name.text.clone!
  found

moves : &FnDecl -> usize -> &[Field] -> bool
moves f index fields =
  plan = Plan
    binders: binders_of f index
    fields: fields.to_vec!
    rewrite: false
    seen: RefCell.new $ Vec.new!
    safe: RefCell.new $ Vec.new!
  scratch = f.clone!
  crate.visit.rewrite_fn (&mut scratch) (Pass.Record $ &plan)
  safe = plan.safe.into_inner!
  seen = plan.seen.into_inner!
  seen.iter!.any (s -> not safe.contains (&s.0) and not fields.iter!.any (x -> x.name == s.1 and copyable (&x.ty)))

rewrite_with : &mut FnDecl -> usize -> Vec Field -> ()
rewrite_with f index fields =
  plan = Plan
    binders: binders_of f index
    fields: fields
    rewrite: true
    seen: RefCell.new $ Vec.new!
    safe: RefCell.new $ Vec.new!
  crate.visit.rewrite_fn f (Pass.Record $ &plan)

copyable : &str -> bool
copyable ty = primitive_type ty or ty == "()" or ty.starts_with '&' and not ty.starts_with "&mut"
```

`parse_record` reads the fields out of an open record's text.

```voltaic
parse_record : &str -> Result (String, Vec Field) String
parse_record text = 'done
  | text.find '{' is Some open =
    | text.rfind '}' is Some close =
      prefix = text[0..open].to_string!
      after  = text[close + 1..text.len!].trim!
      | not after.is_empty! or not reference_prefix (&prefix) = Err $ "an open record is a parameter's whole type, or a reference to one".to_string!
      | _                                                     =
        inner = text[open + 1..close].trim!
        | inner.strip_suffix ".." is Some listed =
          fields : Vec Field = Vec.new!
          it = (split_top listed).into_iter!
          loop
            Some one = it.next! else break
            | one.split_once ": " is Some (name, ty) =
              | ty.contains '{' =
                break 'done Err $ format "the field `{name.trim!}` is itself an open record, and a field's type is written out"
              fields.push (Field name: (name.trim!.to_string!) ty: (ty.trim!.to_string!))
          | fields.is_empty! = Err $ "this open record names no field".to_string!
          | _                = Ok (prefix, fields)
        | _                                      = Err $ "an open record ends in `..`".to_string!
    | _                            = Err $ "this open record is not closed".to_string!
  | _                          = Err $ "this type is not an open record".to_string!

split_top : &str -> Vec String
split_top text =
  found : Vec String = Vec.new!
  mut current        = String.new!
  depth : i32        = 0
  it = text.chars!
  loop
    Some c = it.next! else break
    | c == ',' and depth == 0 =
      | not current.trim!.is_empty! = found.push (current.trim!.to_string!)
      current.clear!
    | _                       =
      | c == '<' or c == '(' or c == '[' or c == '{' =
        depth += 1

      | c == '>' or c == ')' or c == ']' or c == '}' =
        depth -= 1
      current.push c
  | not current.trim!.is_empty! = found.push (current.trim!.to_string!)
  found

reference_prefix : &str -> bool
reference_prefix prefix =
  | prefix.is_empty! = true
  | _                =
    | prefix.strip_prefix '&' is Some rest =
      words : Vec (&str) = rest.split_whitespace!.collect!
      | words.as_slice! is [] or ["mut"]     = true
      | words.as_slice! is [lifetime]        = lifetime.starts_with '\''
      | words.as_slice! is [lifetime, "mut"] = lifetime.starts_with '\''
      | _                                    = false
    | _                                    = false
```

The generated names, and the lookups over the outcome: the record type at a span, the
field a record lacks, and the records that reach an opening.

```voltaic
fresh_generic : &[String] -> String
fresh_generic taken = 'done
  | not taken.iter!.any (t -> t == "R") = "R".to_string!
  | _                                   =
    n = 1
    loop
      made = format "R{n}"
      | not taken.contains (&made) =
        break 'done made
      n += 1

trait_for : &[Field] -> &[(String, String)] -> String
trait_for fields taken = 'done
  names : Vec String = (fields.iter!.map (x -> x.name.clone!)).collect!
  base = format "__vlt_record_{(names.join "_")}"
  | not taken.iter!.any (t -> t.1 == base) = base
  | _                                      =
    n = 2
    loop
      made = format "{base}_{n}"
      | not taken.iter!.any (t -> t.1 == made) =
        break 'done made
      n += 1

span_of : &Program -> &str -> Option Span
span_of program name = 'done
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and f.name.text == name =
      break 'done Some f.span
  None

owner_at : &Store -> &Outcome -> &Declarations -> &Opening -> Span -> Option String
owner_at store outcome known opening at =
  one  = store.uses!.iter!.find (u -> u.function == opening.function and u.span == at)
  held = one.variables.iter!.find (v -> v.0 == opening.generic)
  record_of (&outcome.resolved (&held.1)) known

names : &Item -> &str -> bool
names (Item.Fn f) function = f.name.text == function
names _ _ = false

record_of : &Ty -> &Declarations -> Option String
record_of resolved known =
  | not resolved.is_resolved! = None
  | _                         =
    owner = (voltaic_lattice.owner_of resolved)?
    | known.knows (&owner) and (known.members_of (&owner)).iter!.any (m -> m.kind == voltaic_lattice.MemberKind.Field) = Some owner
    | _                                                                                                                = None

lacking : &Opening -> &str -> &Declarations -> Option String
lacking opening owner known = 'done
  it = opening.fields.iter!
  loop
    Some field = it.next! else break
    | not known.is_field owner (&field.name)        =
      break 'done Some $ format "`{owner}` has no field `{field.name}`, and `{opening.function}` reads it: its parameter is `{(opening.shown!)}`"
    | known.member owner (&field.name) is Some held =
      has  = (known.expand held).to_string!
      want = (known.expand (&voltaic_lattice.from_text (&field.ty))).to_string!
      | has != want =
        break 'done Some $ format "`{owner}`'s field `{field.name}` is `{has}`, and `{opening.function}` reads it as `{want}`: its parameter is `{(opening.shown!)}`"
  None

candidates : &[Opening] -> &str -> &Declarations -> &[String] -> Vec String
candidates openings trait_name known taken =
  | openings.iter!.find (o -> o.trait_name == trait_name) is Some opening =
    found : Vec String = Vec.new!
    it = known.types.iter!
    loop
      Some owner = it.next! else break
      | not taken.contains owner and not found.contains owner and not (known.members_of owner).is_empty! and (lacking opening owner known).is_none! = found.push owner.clone!
    found
  | _                                                                     = Vec.new!
```

`copy_out` clones a function for one record type, and `declare` appends the generated
trait and its implementations to the program as Rust.

```voltaic
copy_name : &str -> &str -> String
copy_name function owner =
  mut snake = String.new!
  it = owner.chars!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.1.is_uppercase! and pair.0 > 0 = snake.push '_'
    snake.push_str (&pair.1.to_lowercase!.to_string!)
  format "__vlt_{function}_{snake}"

copy_out : &mut Program -> &Opening -> &[String] -> ()
copy_out program opening owners =
  | program.items.iter!.position (i -> names i $ &opening.function) is Some at =
    | program.items.remove at is Item.Fn template =
      made : Vec Item = Vec.new!
      it = owners.iter!
      loop
        Some owner = it.next! else break
        mut copy = template.clone!
        | not made.is_empty! = copy.leading.clear!
        name = copy_name (&opening.function) owner
        copy.name.text = name.clone!
        copy.sig.params[opening.index].ty = Some (TypeExpr text: (format "{opening.prefix}{owner}") span: opening.span)
        copy.sig.generics.retain (g -> *g != opening.generic)
        copy.sig.bounds.retain (b -> b.0 != opening.generic)
        crate.visit.rewrite_fn (&mut copy) (Pass.Rename $ &Renames sites: Vec.new! named: (Some (opening.function.clone!, name)))
        made.push (Item.Fn copy)
      it = made.into_iter!.rev!
      loop
        Some item = it.next! else break
        program.items.insert at item
      ()
    | _                                           = ()
    ()
  | _                                                                          = ()

declare : &mut Program -> &[Opening] -> &str -> &[String] -> ()
declare program openings trait_name owners =
  users : Vec (&Opening) = (openings.iter!.filter (o -> o.trait_name == trait_name and not o.copies)).collect!
  | users.first! is Some first =
    | program.items.iter!.position (i -> names i $ &first.function) is Some at =
      shown =
        | users.iter!.any (o -> o.public) = "pub "
        | _                               = ""
      code = format "#[allow(non_camel_case_types)]\n{shown}trait {trait_name} {{\n"
      it = first.fields.iter!
      loop
        Some field = it.next! else break
        code.push_str (&format "    fn __vlt_{field.name}(&self) -> &{field.ty};\n")
      code.push_str "}\n"
      it = owners.iter!
      loop
        Some owner = it.next! else break
        code.push_str (&format "\nimpl {trait_name} for {owner} {{\n")
        each = first.fields.iter!.enumerate!
        loop
          Some pair = each.next! else break
          | pair.0 > 0 = code.push '\n'
          code.push_str (&format "    fn __vlt_{pair.1.name}(&self) -> &{pair.1.ty} {{\n        &self.{pair.1.name}\n    }}\n")
        code.push_str "}\n"
      program.items.insert (at + 1) (Item.InlineRust (InlineRust code: code span: first.span leading: Vec.new!))
      ()
    | _                                                                        = ()
    ()
  | _                          = ()

refusal : Span -> String -> String -> Unresolved
refusal span shown help = Unresolved name: help shown: shown span: span code: Code.RecordShape related: Vec.new!
```

## Across files

A public function over an open record is called from other files and crates, which
cannot see its opening. `opening_lines` publishes each one in the sidecar as
`|: opens greet 0 __vlt_record_name name: String`: the function, the parameter's
position, the trait and its fields, the fields separated by ` | `. A copied function is
refused when public, so only the trait's openings are published.

```voltaic
pub opening_lines : &Program -> String
opening_lines program =
  copy  = program.clone!
  found = (open $ &mut copy).0
  out   = String.new!
  it = found.iter!
  loop
    Some opening = it.next! else break
    | opening.public and not opening.copies =
      fields : Vec String = (opening.fields.iter!.map (x -> format "{x.name}: {x.ty}")).collect!
      out.push_str (&format "|: opens {opening.function} {opening.index} {opening.trait_name} {(fields.join " | ")}\n")
  out
```

`close_imported` is `close` for the openings a file imports: each call of an imported
function whose argument is a record this file declares gets the trait implemented for
that record, here, with the trait named through the import's module. The
implementation is written where the record is declared, never where only the call is,
so two files calling with one record cannot both write it, and a record of this crate
called through a function of another crate is an implementation of a foreign trait for
a local type, which Rust's orphan rule allows (#530). A record declared elsewhere is
implemented by its own file when that file calls the function; otherwise rustc reports
the missing bound.

```voltaic
pub(crate) close_imported : &mut Program -> &Path -> &Store -> &Outcome -> &Declarations -> Vec Unresolved
close_imported program from store outcome known =
  imported = imported_openings program from
  refused : Vec Unresolved = Vec.new!
  | imported.is_empty! = refused
  | _                  =
    local : Vec String = Vec.new!
    walk = program.items.iter!
    loop
      Some item = walk.next! else break
      | item is Item.Data d = local.push d.name.text.clone!
    calls = RefCell.new $ Vec.new!
    crate.visit.rewrite_program program (Pass.Calls $ &calls)
    wanted : Vec (String, Opening, String, Span) = Vec.new!
    it = calls.into_inner!.into_iter!
    loop
      Some call = it.next! else break
      | &call is Expr.Call { callee, args, span, .. } and &**callee is Expr.Ident id and imported.iter!.find (o -> o.1.function == id.text) is Some held and args.get held.1.index is Some arg and record_at store outcome known arg is Some owner and local.contains (&owner) =
        | lacking (&held.1) (&owner) known is Some shown                                                     = refused.push (Unresolved
          name: FIELD_HELP.to_string!
          shown: shown
          span: arg.span!
          code: Code.MissingField
          related: Vec.new!)
        | not wanted.iter!.any (w -> w.0 == held.0 and w.1.trait_name == held.1.trait_name and w.2 == owner) = wanted.push (held.0.clone!, held.1.clone!, owner, *span)
    | not refused.is_empty! = refused
    | _                     =
      each = wanted.into_iter!
      loop
        Some one = each.next! else break
        mut code = format "#[allow(non_camel_case_types)]\nimpl {one.0}::{one.1.trait_name} for {one.2} {{\n"
        fields = one.1.fields.iter!.enumerate!
        loop
          Some pair = fields.next! else break
          | pair.0 > 0 = code.push '\n'
          code.push_str (&format "    fn __vlt_{pair.1.name}(&self) -> &{pair.1.ty} {{\n        &self.{pair.1.name}\n    }}\n")
        code.push_str "}\n"
        program.items.push (Item.InlineRust (InlineRust code: code span: one.3 leading: Vec.new!))
      refused
```

`imported_openings` reads the opening of every imported name from the sidecar of the
module it is imported from, with that module's path, and `opening_in` reads one line.
`record_at` is the record an argument passes, looking through a borrow, whose own type
Lattice leaves open where the parameter it meets is an open record, and taking a local's
type from its binding when its mention was not typed.

```voltaic
imported_openings : &Program -> &Path -> Vec (String, Opening)
imported_openings program from =
  found : Vec (String, Opening) = Vec.new!
  it = (crate.dependency.imported_paths program).into_iter!
  loop
    Some pair = it.next! else break
    | pair.0.rsplit_once "::" is Some split and crate.resolve.home_sidecar from split.0 is Some home and (std.fs.read_to_string home).ok!.and_then (text -> opening_in (&text) split.1 $ &pair.1) is Some opening = found.push (split.0.to_string!, opening)
  found

opening_in : &str -> &str -> &str -> Option Opening
opening_in text named local = 'done
  lines = text.lines!
  loop
    Some line = lines.next! else break
    | line.strip_prefix "|: opens " is Some rest =
      words : Vec (&str) = (rest.splitn 4 ' ').collect!
      | words.len! == 4 and words[0] == named =
        parsed : Result usize std.num.ParseIntError = words[1].parse!
        Ok index = parsed else break 'done None
        mut fields : Vec Field = Vec.new!
        each = words[3].split " | "
        loop
          Some one = each.next! else break
          | one.split_once ": " is Some pair = fields.push (Field name: (pair.0.trim!.to_string!) ty: (pair.1.trim!.to_string!))
        break 'done Some (Opening
          function: local.to_string!
          index: index
          generic: String.new!
          prefix: String.new!
          fields: fields
          trait_name: words[2].to_string!
          span: (0, 0)
          copies: false
          public: true)
  None

record_at : &Store -> &Outcome -> &Declarations -> &Expr -> Option String
record_at store outcome known arg =
  | arg is Expr.Unary { op, operand, .. } and (*op == UnaryOp.Ref or *op == UnaryOp.RefMut) = ~record_at store outcome known operand
  | _                                                                                       =
    | arg is Expr.Paren { inner, .. } = ~record_at store outcome known inner
    | _                               =
      at = arg.span!
      typed =
        | store.expressions!.iter!.find (e -> e.0 == at) is Some held                                                                                               = Some held.1.clone!
        | arg is Expr.Ident id and store.locals!.iter!.find (l -> l.name == id.text and l.is_binder! and l.visible.0 <= at.0 and at.1 <= l.visible.1) is Some bound = Some bound.ty.clone!
        | _                                                                                                                                                         = None
      record_of (&outcome.resolved (&typed?)) known
```
