# Data types over a type constructor

A `data` declaration may take a type constructor as a parameter and apply it to its
fields, so that one declaration describes `User Option` and `User Vec`. Rust has no
such parameter. The declaration is copied once per wrapper it is used at, the copy is
named by joining the two names, and every mention of the applied type is respelled to
the copy.

`Wrapped` is one such declaration with its ordinary generics and its constructor
parameters. An `Instance` is one use: the wrappers it is at, and the name of the copy.
`Plan` holds both, the type synonyms that expand to such a type, and the record
expressions whose copy Lattice determined. Its members respell a type's text.

```voltaic
@!voltaic::propagate

import voltaic_ast::{ConstructorFields, DataDecl, Ident, Span, TriviaKind, TypeExpr}
import voltaic_lattice::{Outcome, Store, Ty}

import crate::applied::{applied, closing, names_at}

CLASH_HELP : &str
CLASH_HELP = "a data type over a type constructor is copied once per wrapper it is used at, and each copy is named by joining the two names, as `User Option` is `UserOption`, so that name must be free. Rename the type that holds it, or the data type (doc 115 §5.2)."

UNRESOLVED_HELP : &str
UNRESOLVED_HELP = "a record of a data type over a type constructor is built as one of its copies, `UserOption` or `UserVec`, so the wrapper must be fixed where it is built: write the type, as in `draft : User Option = User {{ .. }}`, or build it where the expected type says (doc 115 §5.2)."

@derive Debug Clone PartialEq Eq
pub data Wrapped
  name     String
  generics (Vec String)
  params   (Vec String)
  decl     DataDecl

@derive Debug Clone PartialEq Eq
pub data Instance
  owner    String
  wrappers (Vec String)
  spelled  String
  span     Span

@derive Debug PartialEq Eq
pub data Plan
  wrapped   (Vec Wrapped)
  synonyms  (Vec (String, Vec String, String))
  records   (Vec (Span, String))
  found     (RefCell (Vec Instance))
  open      (RefCell (Vec Unresolved))
  mentioned (RefCell (Vec String))

  respelled : &Self -> &str -> Span -> String
  respelled text span =
    chars : Vec char = text.chars ().collect ()
    n = chars.len ()
    mut out = String::new ()
    mut i = 0
    loop
      | !(i < n) =
        break
      Some held = it.wrapped_at (chars.as_slice ()) i else
        out.push chars[i]
        i += 1
        continue
      width = held.name.chars ().count ()
      Some end = closing (chars.as_slice ()) (i + width) else
        out.push chars[i]
        i += 1
        continue
      inner : String    = chars[i + width + 1..end].iter ().collect ()
      args : Vec String = ((split_top $ &inner).iter ().map (\a -> it.respelled a span)).collect ()
      out.push_str (&it.instantiated held (args.as_slice ()) span)
      i := end + 1
    out

  wrapped_at : &Self -> &[char] -> usize -> Option (&Wrapped)
  wrapped_at chars at =
    mut each = wrapped.iter ()
    loop
      Some held = each.next () else break
      wanted : Vec char = held.name.chars ().collect ()
      width             = wanted.len ()
      | names_at chars at (wanted.as_slice ()) && at + width < chars.len () && chars[at + width] == '<' =
        return Some held
    None

  instantiated : &Self -> &Wrapped -> &[String] -> Span -> String
  instantiated held args span =
    | args.len () != held.generics.len () =
      return format! \-> "{held.name}<{(.join ", " args)}>"
    mut wrappers = Vec::new ()
    mut rest     = Vec::new ()
    mut each = held.generics.iter ().zip (args.iter ())
    loop
      Some pair = each.next () else break
      | !held.params.contains pair.0 =
        rest.push (pair.1.clone ())
        continue
      | !is_path pair.1              =
        open.borrow_mut ().push (Unresolved {
          name = held.name.clone (),
          shown = format! \-> "`{held.name}`'s parameter `{(.to_lowercase pair.0)}` is a type constructor, applied in its fields, and is given `{pair.1}` here, which is a type",
          span,
          code = Code::KindShape,
          related = Vec::new (),
        })
        return format! \-> "{held.name}<{(.join ", " args)}>"
      wrappers.push (pair.1.clone ())
    spelled = spelled_name (&held.name) $ wrappers.as_slice ()
    found.borrow_mut ().push (Instance {
      owner = held.name.clone (),
      wrappers,
      spelled = spelled.clone (),
      span,
    })
    | rest.is_empty () =
      return spelled
    format! \-> "{spelled}<{(.join ", " rest)}>"

  retype : &Self -> &mut TypeExpr -> ()
  retype ty =
    ty.text := it.respelled (&ty.text) ty.span
    mut each = synonyms.iter ()
    loop
      Some synonym = each.next () else break
      | mentions (&ty.text) (&synonym.0) && !mentioned.borrow ().contains (&synonym.0) = mentioned.borrow_mut ().push (synonym.0.clone ())
    ()
```

`specialise_data` finds, for each record built in the program, the wrappers Lattice
resolved its type at, and refuses a record whose wrapper is not determined. It then
respells every signature and declaration with `retype_item`, rewrites expressions
through the `Wrapped` pass, reports two uses whose copies would share a name, and
`place`s the copies.

```voltaic
pub(crate) specialise_data : &mut Program -> &Store -> &Outcome -> Vec Unresolved
specialise_data program store outcome =
  wrapped = wrapped_of program
  | wrapped.is_empty () =
    return Vec::new ()
  synonyms = synonyms_of program
  mut open = Vec::new ()
  mut records : Vec (Span, String) = Vec::new ()
  mut built : Vec Instance = Vec::new ()
  mut it = store.records ().iter ()
  loop
    Some site = it.next () else break
    Ty::Con {
      name,
      args,
    } = outcome.resolved (&site.1) else continue
    Some held = wrapped.iter ().find (\w -> w.name == name) else continue
    | records.iter ().any (\r -> r.0 == site.0) =
      continue
    Some wrappers = wrappers_at held $ args.as_slice () else
      open.push (Unresolved {
        name = UNRESOLVED_HELP.to_string (),
        shown = format! \-> "cannot resolve which wrapper this `{held.name}` is built at, so which of its copies it is",
        span = site.0,
        code = Code::WrapperUnresolved,
        related = Vec::new (),
      })
      continue
    spelled = spelled_name (&held.name) $ wrappers.as_slice ()
    records.push (site.0, spelled.clone ())
    built.push (Instance {
      owner = held.name.clone (),
      wrappers,
      spelled,
      span = site.0,
    })
  plan = Plan {
    wrapped = wrapped.clone (),
    synonyms,
    records,
    found = RefCell::new built,
    open = RefCell::new $ Vec::new (),
    mentioned = RefCell::new $ Vec::new (),
  }
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    retype_item item $ &plan
  crate::visit::rewrite_program program (Pass::Wrapped $ &plan)
  open.extend (plan.open.borrow ().iter ().cloned ())
  mut found = plan.found.borrow ().clone ()
  found.sort_by_key (\f -> f.span)
  open.extend (clashes (found.as_slice ()) (wrapped.as_slice ()) program)
  place program (wrapped.as_slice ()) (found.as_slice ()) $ &plan
  open
```

`wrapped_site` is the hook: it respells a record expression's constructor and the
types written inside expressions, conditions and patterns.

```voltaic
pub(crate) wrapped_site : &mut Expr -> &Plan -> ()
wrapped_site e plan =
  | e is Expr::Record { head, span, .. }                   =
    Some site = plan.records.iter ().find (\r -> r.0 == *span) else return ()
    | &mut **head is Expr::Ident id = id.text := site.1.clone ()
    ()
  | e is Expr::Binding b                                   =
    | &mut b.ty is Some ty = plan.retype ty
    respell_pattern (&mut b.pattern) plan
    ()
  | e is Expr::Case { arms, .. }                           =
    mut it = arms.iter_mut ()
    loop
      Some arm = it.next () else break
      respell_pattern (&mut arm.pattern) plan
      | &mut arm.r#guard is Some cond = respell_condition cond plan
    ()
  | e is Expr::If { condition, .. }                        = respell_condition condition plan
  | e is Expr::Ladder { rows, .. }                         =
    mut it = rows.iter_mut ()
    loop
      Some row = it.next () else break
      | &mut row.condition is Some cond = respell_condition cond plan
    ()
  | e is Expr::Ascribe { ty, .. } or Expr::Cast { ty, .. } = plan.retype ty
  | e is Expr::Lambda { params, .. }                       =
    mut it = params.iter_mut ()
    loop
      Some p = it.next () else break
      | &mut p.ty is Some ty = plan.retype ty
  | _                                                      = ()
  ()

respell_condition : &mut Condition -> &Plan -> ()
respell_condition cond plan =
  mut it = cond.operands.iter_mut ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Pattern { pattern, .. } = respell_pattern pattern plan
  ()

respell_pattern : &mut Pattern -> &Plan -> ()
respell_pattern pattern plan =
  | pattern is Pattern::Record { path, fields, span, .. }                                                                               =
    | plan.records.iter ().find (\r -> r.0 == *span) is Some site = *path := site.1.clone ()
    mut it = fields.iter_mut ()
    loop
      Some field = it.next () else break
      | &mut field.pattern is Some inner = respell_pattern inner plan
  | pattern is Pattern::Apply { args = items, .. } or Pattern::Tuple { items, .. } or Pattern::Slice { items, .. } or Pattern::Or items =
    mut it = items.iter_mut ()
    loop
      Some inner = it.next () else break
      respell_pattern inner plan
  | pattern is Pattern::As { inner, .. }                                                                                                = respell_pattern inner plan
  | _                                                                                                                                   = ()
  ()
```

`wrapped_of` lists the declarations, `synonyms_of` the type synonyms, and
`wrappers_at` reads the wrappers out of a resolved type's arguments.

```voltaic
wrapped_of : &Program -> Vec Wrapped
wrapped_of program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Data d = item else continue
    params = voltaic_lattice::wrapped_parameters d
    | params.is_empty () =
      continue
    found.push (Wrapped {
      name = d.name.text.clone (),
      generics = d.generics.clone (),
      params,
      decl = d.clone (),
    })
  found

synonyms_of : &Program -> Vec (String, Vec String, String)
synonyms_of program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Type a = item else continue
    | a.owner.is_some () =
      continue
    Some written = &a.generics else continue
    | written.starts_with '<' =
      continue
    params : Vec String = (written.split_whitespace ().map str::to_string).collect ()
    found.push (a.name.text.clone (), params, a.ty.text.clone ())
  found

wrappers_at : &Wrapped -> &[Ty] -> Option (Vec String)
wrappers_at held args =
  mut found = Vec::new ()
  mut it = held.generics.iter ().zip (args.iter ())
  loop
    Some pair = it.next () else break
    | !held.params.contains pair.0 =
      continue
    Ty::Con {
      name,
      args,
    } = pair.1 else return None
    | !args.is_empty () || name == voltaic_lattice::ARROW =
      return None
    found.push (name.clone ())
  | found.len () != held.params.len () =
    return None
  Some found
```

`retype_item` and `retype_fn` respell the types written in declarations.

```voltaic
retype_item : &mut Item -> &Plan -> ()
retype_item item plan =
  | item is Item::Fn f           = retype_fn f plan
  | item is Item::Instance block =
    mut it = block.members.iter_mut ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f = retype_fn f plan
    ()
  | item is Item::Class block    =
    mut it = block.members.iter_mut ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f = retype_fn f plan
    ()
  | item is Item::Data d         =
    mut it = d.constructors.iter_mut ()
    loop
      Some c = it.next () else break
      | &mut c.fields is ConstructorFields::Tuple types   =
        mut it1 = types.iter_mut ()
        loop
          Some ty = it1.next () else break
          plan.retype ty
      | &mut c.fields is ConstructorFields::Record fields =
        mut it1 = fields.iter_mut ()
        loop
          Some field = it1.next () else break
          plan.retype (&mut field.ty)
      | _                                                 = ()
  | item is Item::Type a         = plan.retype (&mut a.ty)
  | item is Item::Const c        = plan.retype (&mut c.ty)
  | item is Item::Module m       =
    | &mut m.items is Some inner =
      mut it = inner.iter_mut ()
      loop
        Some nested = it.next () else break
        retype_item nested plan
    ()
  | _                            = ()
  ()

retype_fn : &mut FnDecl -> &Plan -> ()
retype_fn f plan =
  mut it = f.sig.params.iter_mut ()
  loop
    Some p = it.next () else break
    | &mut p.ty is Some ty = plan.retype ty
  | &mut f.sig.ret is Some ty = plan.retype ty
  ()
```

`clashes` reports a copy whose joined name is already a type of the program.

```voltaic
clashes : &[Instance] -> &[Wrapped] -> &Program -> Vec Unresolved
clashes found wrapped program =
  taken = type_names program wrapped
  mut open = Vec::new ()
  mut seen : Vec (&Instance) = Vec::new ()
  mut it = found.iter ()
  loop
    Some one = it.next () else break
    | seen.iter ().find (\s -> s.spelled == one.spelled) is Some earlier =
      | earlier.owner != one.owner || earlier.wrappers != one.wrappers = open.push (Unresolved {
        name = CLASH_HELP.to_string (),
        shown = format! \-> "`{earlier.owner} {(.join " " earlier.wrappers)}` and `{one.owner} {(.join " " one.wrappers)}` would both be the struct `{one.spelled}`, and Rust takes one type of a name",
        span = one.span,
        code = Code::DataNameClash,
        related = vec! \-> (earlier.span, format! \-> "`{earlier.spelled}` is first made here"),
      })
      continue
    | taken.contains (&one.spelled)                                      = open.push (Unresolved {
      name = CLASH_HELP.to_string (),
      shown = format! \-> "`{one.owner} {(.join " " one.wrappers)}` would be the struct `{one.spelled}`, which a type here is already named",
      span = one.span,
      code = Code::DataNameClash,
      related = Vec::new (),
    })
    seen.push one
  open

type_names : &Program -> &[Wrapped] -> Vec String
type_names program wrapped =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Data d && !wrapped.iter ().any (\w -> w.name == d.name.text) = found.push (d.name.text.clone ())
    | item is Item::Type a && a.owner.is_none ()                                 = found.push (a.name.text.clone ())
    | item is Item::Class c                                                      = found.push (c.name.text.clone ())
    | item is Item::Errors e                                                     = found.push (e.name.text.clone ())
    | _                                                                          = ()
  found
```

`place` replaces each declaration by its copies. `copied` builds one: the fields'
types with the constructor parameter applied through `wrapped_by`, which uses
[`applied`](applied.vlt.md).

```voltaic
place : &mut Program -> &[Wrapped] -> &[Instance] -> &Plan -> ()
place program wrapped found plan =
  used : Vec String = (found.iter ().flat_map (\f -> f.wrappers.iter ().cloned ())).collect ()
  mentioned         = plan.mentioned.borrow ()
  items             = std::mem::take $ &mut program.items
  mut carried       = Vec::new ()
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    | &item is Item::Type a && plan.synonyms.iter ().any (\s -> s.0 == a.name.text) && used.contains (&a.name.text) && !mentioned.contains (&a.name.text) =
      carried.extend (crate::lowering::relocated $ voltaic_ast::leading $ &item)
      continue
    mut made : Vec Item = Vec::new ()
    | &item is Item::Data d && wrapped.iter ().find (\w -> w.name == d.name.text) is Some held =
      mut spelled : Vec String = Vec::new ()
      mut each = found.iter ()
      loop
        Some one = each.next () else break
        | one.owner != held.name || spelled.contains (&one.spelled) =
          continue
        spelled.push (one.spelled.clone ())
        made.push (Item::Data $ copied held one (spelled.len () == 1) $ plan.synonyms.as_slice ())
      | made.is_empty () =
        carried.extend (crate::lowering::relocated $ voltaic_ast::leading $ &item)
        continue
    | made.is_empty ()                                                                         = made.push item

    | !carried.is_empty () = crate::lowering::prepend (&mut made[0]) (std::mem::take $ &mut carried)
    program.items.extend made
  | !carried.is_empty () =
    carried.append (&mut program.trailing)
    program.trailing := carried
  ()

copied : &Wrapped -> &Instance -> bool -> &[(String, Vec String, String)] -> DataDecl
copied held one first synonyms =
  mut copy = held.decl.clone ()
  copy.name := Ident {
    text = one.spelled.clone (),
    span = held.decl.name.span,
  }
  copy.generics.retain (\g -> !held.params.contains g)
  | !first = copy.leading.retain (\t -> t.kind == TriviaKind::Attribute)
  mut it = copy.constructors.iter_mut ()
  loop
    Some c = it.next () else break
    | c.name.text == held.name =
      c.name.text := one.spelled.clone ()
    ConstructorFields::Record fields = &mut c.fields else continue
    mut it1 = fields.iter_mut ()
    loop
      Some field = it1.next () else break
      mut text = field.ty.text.clone ()
      mut it2 = held.params.iter ().zip (one.wrappers.iter ())
      loop
        Some pair = it2.next () else break
        text := wrapped_by (&text) pair.0 pair.1 synonyms
      field.ty.text := text
  copy

wrapped_by : &str -> &str -> &str -> &[(String, Vec String, String)] -> String
wrapped_by text variable wrapper synonyms =
  Some synonym = synonyms.iter ().find (\s -> s.0 == wrapper && s.1.len () == 1) else return applied text variable wrapper (&[])
  chars : Vec char = text.chars ().collect ()
  wanted : Vec char = variable.chars ().collect ()
  width = wanted.len ()
  n = chars.len ()
  mut out = String::new ()
  mut i = 0
  loop
    | !(i < n) =
      break

    | names_at (chars.as_slice ()) i (wanted.as_slice ()) && i + width < n && chars[i + width] == '<' && closing (chars.as_slice ()) (i + width) is Some end =
      inner : String = chars[i + width + 1..end].iter ().collect ()
      argument       = wrapped_by (&inner) variable wrapper synonyms
      out.push_str (&replaced_word (&synonym.2) (&synonym.1[0]) (&argument))
      i := end + 1
    | _                                                                                                                                                      =
      out.push chars[i]
      i += 1
  out
```

Text helpers: replace a whole word, join a copy's name, split at top-level commas.

```voltaic
replaced_word : &str -> &str -> &str -> String
replaced_word text word by =
  mut out  = String::new ()
  mut held = String::new ()
  mut it = text.chars ().chain (std::iter::once ' ')
  loop
    Some c = it.next () else break
    | c.is_alphanumeric () || c == '_' =
      held.push c
      continue
    | held == word                     = out.push_str by
    | _                                = out.push_str (&held)
    held.clear ()
    out.push c
  out.pop ()
  out

spelled_name : &str -> &[String] -> String
spelled_name owner wrappers =
  mut out = owner.to_string ()
  mut it = wrappers.iter ()
  loop
    Some w = it.next () else break
    out.push_str ((w.rsplit "::").next ().unwrap_or (w.as_str ()))
  out

is_path : &str -> bool
is_path text = !text.is_empty () && text.chars ().all (\c -> c.is_alphanumeric () || c == '_' || c == ':') && (text.rsplit "::").next ().is_some_and (\last -> last.starts_with char::is_uppercase)

mentions : &str -> &str -> bool
mentions text word = (text.split (\c : char -> !(c.is_alphanumeric () || c == '_'))).any (\piece -> piece == word)

split_top : &str -> Vec String
split_top text =
  chars : Vec char = text.chars ().collect ()
  mut found : Vec String = Vec::new ()
  mut current = String::new ()
  mut depth : i32 = 0
  mut i = 0
  loop
    | !(i < chars.len ()) =
      break
    c = chars[i]
    i += 1
    | c == '-' && i < chars.len () && chars[i] == '>' =
      current.push c
      current.push '>'
      i += 1
      continue

    | c == '<' || c == '(' || c == '[' =
      depth += 1
    | c == '>' || c == ')' || c == ']' =
      depth -= 1
    | c == ',' && depth == 0           =
      found.push (current.trim ().to_string ())
      current.clear ()
      continue
    current.push c
  | !current.trim ().is_empty () = found.push (current.trim ().to_string ())
  found

test "a copy is named by joining the type and its wrapper"
  assert_eq! \-> spelled_name "User" $ &["Option".to_string ()] \-> "UserOption"
  assert_eq! \-> spelled_name "User" $ &["std::vec::Vec".to_string ()] \-> "UserVec"

test "an identity synonym unwraps the field"
  synonyms = vec! \-> ("Id".to_string (), vec! \-> "a".to_string (), "a".to_string ())
  assert_eq! \-> wrapped_by "F<String>" "F" "Id" $ synonyms.as_slice () \-> "String"
  assert_eq! \-> wrapped_by "F<String>" "F" "Option" $ synonyms.as_slice () \-> "Option<String>"
  assert_eq! \-> wrapped_by "Vec<F<u8>>" "F" "Id" $ synonyms.as_slice () \-> "Vec<u8>"

test "a synonym with a body around its parameter wraps the field in it"
  synonyms = vec! \-> ("Pair".to_string (), vec! \-> "a".to_string (), "(a, a)".to_string ())
  assert_eq! \-> wrapped_by "F<u8>" "F" "Pair" $ synonyms.as_slice () \-> "(u8, u8)"

test "arguments are split at the top level only"
  assert_eq! \-> split_top "Option, Result<u8, E>" \-> vec! \-> "Option".to_string () \-> "Result<u8, E>".to_string ()
  assert_eq! \-> split_top "impl Fn(A) -> B, C" \-> vec! \-> "impl Fn(A) -> B".to_string () \-> "C".to_string ()
```
