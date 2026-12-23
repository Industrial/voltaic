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
import std::cell::RefCell

import voltaic_ast::{BinaryOp, Expr, FnDecl, Ident, InlineRust, Item, Pattern, Program, Span, StrInterpPart, TypeExpr, UnaryOp, Visibility, primitive_type}
import voltaic_diag::Code
import voltaic_lattice::{Declarations, Outcome, Store, Ty}

import crate::annotate::Unresolved
import crate::visit::Pass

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
    spelled : Vec String = (fields.iter ().map (\x -> format! \-> "{x.name} {x.ty}")).collect ()
    format! \-> "{{ {(spelled.join " ")} .. }}"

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
  mut openings : Vec Opening        = Vec::new ()
  mut refused : Vec Unresolved      = Vec::new ()
  mut traits : Vec (String, String) = Vec::new ()
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    Item::Fn f = item else continue
    | f.sig.ret.as_ref ().is_some_and (\r -> r.text.contains '{') =
      refused.push (refusal f.sig.span (format! \-> "`{f.name.text}` returns an open record, and an open record is a parameter's type") $ SHAPE_HELP.to_string ())
      continue
    mut index = 0
    loop
      | !(index < f.sig.params.len ()) =
        break
      at = index
      index += 1
      Some written = f.sig.params[at].ty.clone () else continue
      | !written.text.contains '{' =
        continue
      parsed = parse_record $ &written.text
      | &parsed is Err shown =
        refused.push (refusal written.span (shown.clone ()) $ SHAPE_HELP.to_string ())
        continue
      Ok (prefix, fields) = parsed else continue
      generic = fresh_generic $ &f.sig.generics
      keyed : Vec String = (fields.iter ().map (\x -> format! \-> "{x.name}: {x.ty}")).collect ()
      key = keyed.join ", "
      trait_name =
        | traits.iter ().find (\t -> t.0 == key) is Some held = held.1.clone ()
        | _                                                   =
          made = trait_for (fields.as_slice ()) $ traits.as_slice ()
          traits.push (key.clone (), made.clone ())
          made
      copies = prefix.is_empty () && moves f at (fields.as_slice ())
      f.sig.params[at].ty := Some (TypeExpr {
        text = format! \-> "{prefix}{generic}",
        span = written.span,
      })
      f.sig.generics.push (generic.clone ())
      f.sig.bounds.push (generic.clone (), trait_name.clone ())
      openings.push (Opening {
        function = f.name.text.clone (),
        index = at,
        generic,
        prefix,
        fields,
        trait_name,
        span = written.span,
        copies,
        public = f.visibility != Visibility::Private,
      })
  (openings, refused)
```

`close` asks the outcome which record type reaches each opening at each call. A record
lacking a named field is refused with the field. Otherwise it declares the trait and
an implementation per record, or makes a copy of the function per record and renames
the calls.

```voltaic
pub(crate) close : &mut Program -> &[Opening] -> &Store -> &Outcome -> &Declarations -> Vec Unresolved
close program openings store outcome known =
  | openings.is_empty () =
    return Vec::new ()
  mut refused : Vec Unresolved          = Vec::new ()
  mut owners : Vec (String, Vec String) = Vec::new ()
  mut fallback : Vec String             = Vec::new ()
  mut copied : Vec (usize, Vec String)  = Vec::new ()
  mut sites : Vec (Span, String)        = Vec::new ()
  named : RefCell (Vec (String, Span))  = RefCell::new $ Vec::new ()
  crate::visit::rewrite_program program (Pass::Mentions $ &named)
  mentions : Vec (String, Span) = named.into_inner ()
  mut at = 0
  loop
    | !(at < openings.len ()) =
      break
    opening = &openings[at]
    at += 1
    Some home = span_of program $ &opening.function else continue
    | opening.copies && (opening.public || (openings.iter ().filter (\o -> o.function == opening.function)).count () > 1) =
      shown =
        | opening.public = format! \-> "`{opening.function}` moves a field out of its record, so it is copied once per record, and a copy cannot be published"
        | _              = format! \-> "`{opening.function}` moves fields out of two records, and a copy is made for one record at a time"
      help =
        | opening.public = PUBLISH_HELP.to_string ()
        | _              = COPY_HELP.to_string ()
      refused.push (refusal opening.span shown help)
      continue
    mut found : Vec String = Vec::new ()
    mut each = mentions.iter ()
    loop
      Some one = each.next () else break
      place = one.1
      | one.0 != opening.function || home.0 <= place.0 && place.1 <= home.1 =
        continue
      Some owner = owner_at store outcome known opening one.1 else
        | opening.copies = refused.push (refusal one.1 (format! \-> "Lattice cannot tell which record reaches `{opening.function}` here, and `{opening.function}` is copied once per record") $ COPY_HELP.to_string ())

        | !fallback.contains (&opening.trait_name) = fallback.push (opening.trait_name.clone ())
        continue
      | lacking opening (&owner) known is Some shown =
        refused.push (Unresolved {
          name = FIELD_HELP.to_string (),
          shown,
          span = one.1,
          code = Code::MissingField,
          related = vec! \-> (opening.span, format! \-> "`{opening.function}`'s record type"),
        })
        continue
      | opening.copies                               = sites.push (one.1, copy_name (&opening.function) $ &owner)

      | !found.contains (&owner) = found.push owner
    | opening.copies                                                         =
      copied.push (at - 1, found)
      continue
    | owners.iter_mut ().find (\o -> o.0 == opening.trait_name) is Some held =
      mut each = found.into_iter ()
      loop
        Some owner = each.next () else break
        | !held.1.contains (&owner) = held.1.push owner
      continue
    owners.push (opening.trait_name.clone (), found)
  | !refused.is_empty () =
    return refused
  mut it = openings.iter ()
  loop
    Some opening = it.next () else break
    | opening.copies =
      continue
    mut each = program.items.iter_mut ()
    loop
      Some item = each.next () else break
      | item is Item::Fn f && f.name.text == opening.function = rewrite_with f opening.index $ opening.fields.clone ()
  mut it = copied.into_iter ()
  loop
    Some pair = it.next () else break
    copy_out program (&openings[pair.0]) $ pair.1.as_slice ()
  | !sites.is_empty () = crate::visit::rewrite_program program (Pass::Rename $ &Renames {
    sites,
    named = None,
  })
  mut it = owners.into_iter ()
  loop
    Some pair = it.next () else break
    mut every = pair.1
    | fallback.contains (&pair.0) = every.extend (candidates openings (&pair.0) known $ every.as_slice ())
    declare program openings (&pair.0) $ every.as_slice ()
  refused
```

The hooks. `record_site` rewrites a field read on an open parameter into a getter
call, and `rename_site` points a call at its copy.

```voltaic
pub(crate) record_site : &mut Expr -> &Plan -> ()
record_site e plan =
  | !plan.rewrite =
    note e plan
    return ()
  Some found = field_of e plan else return ()
  Expr::Field {
    recv,
    name,
    ..
  } = e else return ()
  receiver = (**recv).clone ()
  accessor = Ident {
    text = format! \-> "__vlt_{name.text}",
    span = name.span,
  }
  at = found.0
  *e := Expr::Paren {
    inner = Box::new (Expr::Unary {
      op = UnaryOp::Deref,
      operand = Box::new (Expr::Dot {
        recv = Box::new receiver,
        name = accessor,
        args = Vec::new (),
        span = at,
      }),
      span = at,
    }),
    span = at,
  }
  ()

pub(crate) rename_site : &mut Expr -> &Renames -> ()
rename_site e renames =
  Expr::Ident id = e else return ()
  | &renames.named is Some (from, to) && id.text == *from          =
    id.text := to.clone ()
  | renames.sites.iter ().find (\s -> s.0 == id.span) is Some site = id.text := site.1.clone ()
  ()
```

What the body walk records: which fields are read, and which reads are safe to turn
into getters.

```voltaic
note : &Expr -> &Plan -> ()
note e plan =
  | field_of e plan is Some found                                                           = plan.seen.borrow_mut ().push found
  | e is Expr::Dot { recv, .. }                                                             = mark recv plan
  | e is Expr::Index { recv, .. }                                                           = mark recv plan
  | e is Expr::Unary { op, operand, .. } && (*op == UnaryOp::Ref || *op == UnaryOp::RefMut) = mark operand plan
  | e is Expr::Binary { op, lhs, rhs, .. } && compares (*op)                                =
    mark lhs plan
    mark rhs plan
  | e is Expr::StrInterp { parts, .. }                                                      =
    mut it = parts.iter ()
    loop
      Some part = it.next () else break
      | part is StrInterpPart::Interp { expr, .. } = mark expr plan
    ()
  | _                                                                                       = ()
  ()

mark : &Expr -> &Plan -> ()
mark e plan =
  | e is Expr::Paren { inner, .. } = mark inner plan
  | field_of e plan is Some found  = plan.safe.borrow_mut ().push found.0
  | _                              = ()
  ()

compares : BinaryOp -> bool
compares (BinaryOp::Eq or BinaryOp::Ne or BinaryOp::Lt or BinaryOp::Gt or BinaryOp::Le or BinaryOp::Ge) = true
compares _ = false

field_of : &Expr -> &Plan -> Option (Span, String)
field_of e plan =
  Expr::Field {
    recv,
    name,
    span,
  } = e else return None
  Expr::Ident id = &**recv else return None
  | plan.binders.contains (&id.text) && plan.fields.iter ().any (\x -> x.name == name.text) = Some (*span, name.text.clone ())
  | _                                                                                       = None

binders_of : &FnDecl -> usize -> Vec String
binders_of f index =
  mut found : Vec String = Vec::new ()
  mut it = f.clauses.iter ()
  loop
    Some clause = it.next () else break
    | clause.patterns.get index is Some (Pattern::Binding id) && !found.contains (&id.text) = found.push (id.text.clone ())
  | found.is_empty () && f.sig.params.get index is Some param = found.push (param.name.text.clone ())
  found

moves : &FnDecl -> usize -> &[Field] -> bool
moves f index fields =
  plan = Plan {
    binders = binders_of f index,
    fields = fields.to_vec (),
    rewrite = false,
    seen = RefCell::new $ Vec::new (),
    safe = RefCell::new $ Vec::new (),
  }
  mut scratch = f.clone ()
  crate::visit::rewrite_fn (&mut scratch) (Pass::Record $ &plan)
  safe = plan.safe.into_inner ()
  seen = plan.seen.into_inner ()
  seen.iter ().any (\s -> !safe.contains (&s.0) && !fields.iter ().any (\x -> x.name == s.1 && copyable (&x.ty)))

rewrite_with : &mut FnDecl -> usize -> Vec Field -> ()
rewrite_with f index fields =
  plan = Plan {
    binders = binders_of f index,
    fields,
    rewrite = true,
    seen = RefCell::new $ Vec::new (),
    safe = RefCell::new $ Vec::new (),
  }
  crate::visit::rewrite_fn f (Pass::Record $ &plan)
  ()

copyable : &str -> bool
copyable ty = primitive_type ty || ty == "()" || ty.starts_with '&' && !ty.starts_with "&mut"
```

`parse_record` reads the fields out of an open record's text.

```voltaic
parse_record : &str -> Result (String, Vec Field) String
parse_record text =
  Some open = text.find '{' else return Err $ "this type is not an open record".to_string ()
  Some close = text.rfind '}' else return Err $ "this open record is not closed".to_string ()
  prefix = text[0..open].to_string ()
  after  = text[close + 1..text.len ()].trim ()
  | !after.is_empty () || !reference_prefix (&prefix) =
    return Err $ "an open record is a parameter's whole type, or a reference to one".to_string ()
  inner = text[open + 1..close].trim ()
  Some listed = inner.strip_suffix ".." else return Err $ "an open record ends in `..`".to_string ()
  mut fields : Vec Field = Vec::new ()
  mut it = (split_top listed).into_iter ()
  loop
    Some one = it.next () else break
    Some (name, ty) = one.split_once ": " else continue
    | ty.contains '{' =
      return Err $ format! \-> "the field `{name.trim ()}` is itself an open record, and a field's type is written out"
    fields.push (Field {
      name = name.trim ().to_string (),
      ty = ty.trim ().to_string (),
    })
  | fields.is_empty () =
    return Err $ "this open record names no field".to_string ()
  Ok (prefix, fields)

split_top : &str -> Vec String
split_top text =
  mut found : Vec String = Vec::new ()
  mut current            = String::new ()
  mut depth : i32        = 0
  mut it = text.chars ()
  loop
    Some c = it.next () else break
    | c == '<' || c == '(' || c == '[' || c == '{' =
      depth += 1

    | c == '>' || c == ')' || c == ']' || c == '}' =
      depth -= 1
    | c == ',' && depth == 0                       =
      | !current.trim ().is_empty () = found.push (current.trim ().to_string ())
      current.clear ()
      continue
    current.push c
  | !current.trim ().is_empty () = found.push (current.trim ().to_string ())
  found

reference_prefix : &str -> bool
reference_prefix prefix =
  | prefix.is_empty () =
    return true
  Some rest = prefix.strip_prefix '&' else return false
  words : Vec (&str) = rest.split_whitespace ().collect ()
  | words.as_slice () is [] or ["mut"]     = true
  | words.as_slice () is [lifetime]        = lifetime.starts_with '\''
  | words.as_slice () is [lifetime, "mut"] = lifetime.starts_with '\''
  | _                                      = false
```

The generated names, and the lookups over the outcome: the record type at a span, the
field a record lacks, and the records that reach an opening.

```voltaic
fresh_generic : &[String] -> String
fresh_generic taken =
  | !taken.iter ().any (\t -> t == "R") =
    return "R".to_string ()
  mut n = 1
  loop
    made = format! \-> "R{n}"
    | !taken.contains (&made) =
      return made
    n += 1

trait_for : &[Field] -> &[(String, String)] -> String
trait_for fields taken =
  names : Vec String = (fields.iter ().map (\x -> x.name.clone ())).collect ()
  base = format! \-> "__vlt_record_{(names.join "_")}"
  | !taken.iter ().any (\t -> t.1 == base) =
    return base
  mut n = 2
  loop
    made = format! \-> "{base}_{n}"
    | !taken.iter ().any (\t -> t.1 == made) =
      return made
    n += 1

span_of : &Program -> &str -> Option Span
span_of program name =
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && f.name.text == name =
      return Some f.span
  None

owner_at : &Store -> &Outcome -> &Declarations -> &Opening -> Span -> Option String
owner_at store outcome known opening at =
  one  = (store.uses ().iter ().find (\u -> u.function == opening.function && u.span == at))?
  held = (one.variables.iter ().find (\v -> v.0 == opening.generic))?
  record_of (&outcome.resolved (&held.1)) known

names : &Item -> &str -> bool
names (Item::Fn f) function = f.name.text == function
names _ _ = false

record_of : &Ty -> &Declarations -> Option String
record_of resolved known =
  | !resolved.is_resolved () =
    return None
  owner = (voltaic_lattice::owner_of resolved)?
  | known.knows (&owner) && (known.members_of (&owner)).iter ().any (\m -> m.kind == voltaic_lattice::MemberKind::Field) = Some owner
  | _                                                                                                                    = None

lacking : &Opening -> &str -> &Declarations -> Option String
lacking opening owner known =
  mut it = opening.fields.iter ()
  loop
    Some field = it.next () else break
    | !known.is_field owner (&field.name) =
      return Some $ format! \-> "`{owner}` has no field `{field.name}`, and `{opening.function}` reads it: its parameter is `{(opening.shown ())}`"
    Some held = known.member owner (&field.name) else continue
    has  = (known.expand held).to_string ()
    want = (known.expand (&voltaic_lattice::from_text (&field.ty))).to_string ()
    | has != want =
      return Some $ format! \-> "`{owner}`'s field `{field.name}` is `{has}`, and `{opening.function}` reads it as `{want}`: its parameter is `{(opening.shown ())}`"
  None

candidates : &[Opening] -> &str -> &Declarations -> &[String] -> Vec String
candidates openings trait_name known taken =
  Some opening = openings.iter ().find (\o -> o.trait_name == trait_name) else return Vec::new ()
  mut found : Vec String = Vec::new ()
  mut it = known.types.iter ()
  loop
    Some owner = it.next () else break
    | !taken.contains owner && !found.contains owner && !(known.members_of owner).is_empty () && (lacking opening owner known).is_none () = found.push (owner.clone ())
  found
```

`copy_out` clones a function for one record type, and `declare` appends the generated
trait and its implementations to the program as Rust.

```voltaic
copy_name : &str -> &str -> String
copy_name function owner =
  mut snake = String::new ()
  mut it = owner.chars ().enumerate ()
  loop
    Some pair = it.next () else break
    | pair.1.is_uppercase () && pair.0 > 0 = snake.push '_'
    snake.push_str (&pair.1.to_lowercase ().to_string ())
  format! \-> "__vlt_{function}_{snake}"

copy_out : &mut Program -> &Opening -> &[String] -> ()
copy_out program opening owners =
  Some at = program.items.iter ().position (\i -> names i $ &opening.function) else return ()
  Item::Fn template = program.items.remove at else return ()
  mut made : Vec Item = Vec::new ()
  mut it = owners.iter ()
  loop
    Some owner = it.next () else break
    mut copy = template.clone ()
    | !made.is_empty () = copy.leading.clear ()
    name = copy_name (&opening.function) owner
    copy.name.text := name.clone ()
    copy.sig.params[opening.index].ty := Some (TypeExpr {
      text = format! \-> "{opening.prefix}{owner}",
      span = opening.span,
    })
    copy.sig.generics.retain (\g -> *g != opening.generic)
    copy.sig.bounds.retain (\b -> b.0 != opening.generic)
    crate::visit::rewrite_fn (&mut copy) (Pass::Rename $ &Renames {
      sites = Vec::new (),
      named = Some (opening.function.clone (), name),
    })
    made.push (Item::Fn copy)
  mut it = made.into_iter ().rev ()
  loop
    Some item = it.next () else break
    program.items.insert at item
  ()

declare : &mut Program -> &[Opening] -> &str -> &[String] -> ()
declare program openings trait_name owners =
  users : Vec (&Opening) = (openings.iter ().filter (\o -> o.trait_name == trait_name && !o.copies)).collect ()
  Some first = users.first () else return ()
  Some at = program.items.iter ().position (\i -> names i $ &first.function) else return ()
  shown =
    | users.iter ().any (\o -> o.public) = "pub "
    | _                                  = ""
  mut code = format! \-> "#[allow(non_camel_case_types)]\n{shown}trait {trait_name} {{\n"
  mut it = first.fields.iter ()
  loop
    Some field = it.next () else break
    code.push_str (&format! \-> "    fn __vlt_{field.name}(&self) -> &{field.ty};\n")
  code.push_str "}\n"
  mut it = owners.iter ()
  loop
    Some owner = it.next () else break
    code.push_str (&format! \-> "\nimpl {trait_name} for {owner} {{\n")
    mut each = first.fields.iter ().enumerate ()
    loop
      Some pair = each.next () else break
      | pair.0 > 0 = code.push '\n'
      code.push_str (&format! \-> "    fn __vlt_{pair.1.name}(&self) -> &{pair.1.ty} {{\n        &self.{pair.1.name}\n    }}\n")
    code.push_str "}\n"
  program.items.insert (at + 1) (Item::InlineRust (InlineRust {
    code,
    span = first.span,
    leading = Vec::new (),
  }))
  ()

refusal : Span -> String -> String -> Unresolved
refusal span shown help = Unresolved {
  name = help,
  shown,
  span,
  code = Code::RecordShape,
  related = Vec::new (),
}
```
