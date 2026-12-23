# Specialisation: sites, copies and names

The parts of [`specialise`](specialise.vlt.md) that are not the plan or the loop: which
oracles a copy uses, where the calls are, how a copy is built and named, and where it
goes. [doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) is the design.

`oracles_for` picks, for a template and a list of constructors, the oracle of each
bound's class at its constructor. `instance_clash` reports the chosen instances that
cannot be used together in one copy, such as an instance argument with the same name
as one of the template's type variables.

```voltaic
@!voltaic::propagate

import voltaic_ast::{Span, TriviaKind}
import voltaic_lattice::{Outcome, Store, Ty}

import crate::specialise::{Argument, Pair, Rewrites, Template}

pub(crate) oracles_for : &Template -> &[String] -> &'a [Oracle] -> Option (Vec (&'a Oracle))
oracles_for template constructors oracles =
  mut found = Vec::new ()
  mut it = template.bounds.iter ().zip (constructors.iter ())
  loop
    Some pair = it.next () else break
    wanted = &pair.0.1
    one    = oracles.iter ().find (\o -> &o.r#class == wanted && &o.constructor == pair.1)
    found.push one
  Some found

pub(crate) instance_clash : &Template -> &[&Oracle] -> Option String
instance_clash template chosen =
  mut it = (0..chosen.len ()).into_iter ()
  loop
    Some at = it.next () else break
    oracle = chosen[at]
    | oracle.rest.iter ().find (\r -> template.decl.sig.generics.contains r) is Some shared =
      return Some $ format! \-> "the instance of `{oracle.r#class}` for `{oracle.constructor}` has an argument `{(.to_lowercase shared)}`, and `{template.name}` has a type variable of the same name"
    mut it1 = chosen.iter ().take at
    loop
      Some earlier = it1.next () else break
      | oracle.rest.iter ().find (\r -> earlier.rest.contains r) is Some shared =
        return Some $ format! \-> "`{template.name}` at `{earlier.constructor}` and `{oracle.constructor}` would make one copy whose two instances share the argument `{(.to_lowercase shared)}`, though each is free to differ"
  None
```

`collisions` reports a copy whose name is already a function of the program, or two
copies from different templates with one name.

```voltaic
pub(crate) collisions : &[(String, String, String, Span)] -> &Program -> Vec Unresolved
collisions spelled program =
  mut found = Vec::new ()
  mut at    = 0
  loop
    | !(at < spelled.len ()) =
      break
    one = &spelled[at]
    at += 1
    | (spelled.iter ().take (at - 1)).find (\other -> other.0 == one.0) is Some earlier = found.push (Unresolved {
      name = one.0.clone (),
      shown = format! \-> "`{earlier.1}` at `{earlier.2}` and `{one.1}` at `{one.2}` would both be copied to `{one.0}`, and Rust takes one function of a name",
      span = one.3,
      code = Code::KindShape,
      related = Vec::new (),
    })
    | names_a_function program $ &one.0                                                 = found.push (Unresolved {
      name = one.0.clone (),
      shown = format! \-> "`{one.1}` at `{one.2}` would be copied to `{one.0}`, which a function here is already named",
      span = one.3,
      code = Code::KindShape,
      related = Vec::new (),
    })
  found

names_a_function : &Program -> &str -> bool
names_a_function program name =
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && f.name.text == name =
      return true
  false
```

`placed_after` names the item a copy is inserted after, `rooted` tags a pair with the
call that started its chain, and `ordered` sorts refusals by position.

```voltaic
pub(crate) placed_after : &Template -> String
placed_after template =
  | &template.at is Some constructor && template.bounds.first () is Some bound =
    return crate::lowering::instance_key (&bound.1) constructor
  template.name.clone ()

pub(crate) sites_for : &Program -> &Template -> &FnDecl -> &Declarations -> &[(Span, Vec (Option String))] -> Vec (Span, Vec (Option String))
sites_for pristine template copy published everywhere =
  | template.at.is_some () =
    return (everywhere.iter ().filter (\s -> encloses template.decl.span s.0)).cloned ().collect ()
  copy_sites pristine template copy published

pub(crate) rooted : Pair -> usize -> Pair
rooted pair root = Pair {
  template = pair.template,
  constructors = pair.constructors,
  span = pair.span,
  root,
}

pub(crate) ordered : Vec Unresolved -> Vec Unresolved
ordered found =
  mut sorted = found
  sorted.sort_by_key (\u -> u.span)
  sorted.dedup ()
  sorted
```

`ordinary` runs the plan over every item that is not itself erased. `mark_tail`
prepares a function whose body ends in a `do` block, so the block is lowered as the
function's result.

```voltaic
pub(crate) ordinary : &mut Program -> &[String] -> &Rewrites -> ()
ordinary program kinded plan =
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    | !crate::lowering::erased item kinded = specialise_item item plan
  ()

specialise_item : &mut Item -> &Rewrites -> ()
specialise_item item plan =
  plan.shadow (crate::scope::bound_in item)
  plan.borrow_from (crate::capture::borrowed_in item)
  | item is Item::Fn f           = mark_tail f plan
  | item is Item::Instance block =
    mut it = block.members.iter_mut ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f = mark_tail f plan
    ()
  | item is Item::Class block    =
    mut it = block.members.iter_mut ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f = crate::visit::rewrite_fn f (Pass::Specialise plan)
    ()
  | item is Item::Module m       =
    | &mut m.items is Some inner =
      mut it = inner.iter_mut ()
      loop
        Some nested = it.next () else break
        specialise_item nested plan
    ()
  | _                            = ()
  crate::visit::rewrite_item item (Pass::Specialise plan)
  ()

pub(crate) mark_tail : &mut FnDecl -> &Rewrites -> ()
mark_tail f plan =
  | f.sig.returns_unit () =
    return ()
  head = f.sig.ret.as_ref ().and_then (\ret -> return_head $ &ret.text)
  mut it = f.clauses.iter_mut ()
  loop
    Some clause = it.next () else break
    mark_clause clause (head.as_deref ()) plan
  crate::awaited::await_tail f (head.as_deref ()) plan
  ()

mark_clause : &mut Clause -> Option (&str) -> &Rewrites -> ()
mark_clause clause head plan =
  ClauseBody::Plain block = &mut clause.body else return ()
  Some split = block.stmts.split_last_mut () else return ()
  drawn = split.1.iter ().any (\s ->
    | &s.expr is Expr::Draw { .. } = true
    | _                            = false)
  | !drawn && &split.0.expr is Expr::Call { callee, span, .. } && callee.as_ref () is Expr::Ident id && id.text == "bind" && head is Some written = plan.tails.borrow_mut ().push (*span, written.to_string ())
  Expr::Do {
    body,
    form,
    span,
  } = &mut split.0.expr else return ()
  | !drawn && plan.statement_at (*span) head =
    *form := DoForm::Statement
    plan.open.borrow_mut ().extend (crate::unit_row::unit_rows body)

  | !drawn && plan.parameter_at (*span) head is Some constructor = plan.tails.borrow_mut ().push (*span, constructor)
  ()

return_head : &str -> Option String
return_head text =
  | voltaic_lattice::from_text text is Ty::Con { name, .. } = Some $ crate::lowering::trait_constructor $ &name
  | _                                                       = None
```

What the program declares: its templates by name with their type parameters, the
templates themselves, and the members of its classes.

```voltaic
pub(crate) templates_named : &Program -> &[String] -> Vec (String, Vec String)
templates_named program kinded =
  mut found = Vec::new ()
  | kinded.is_empty () =
    return found
  mut it = (templates_of program kinded).into_iter ()
  loop
    Some template = it.next () else break
    | template.at.is_none () = found.push (template.name, (template.bounds.into_iter ().map (\b -> b.1)).collect ())
  found

pub(crate) templates_of : &Program -> &[String] -> Vec Template
templates_of program kinded =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f =
      mut bounds = Vec::new ()
      mut it1 = (voltaic_lattice::constructor_variables (&f.sig) kinded).into_iter ()
      loop
        Some variable = it1.next () else break
        | f.sig.bounds.iter ().find (\b -> b.0 == variable && kinded.contains (&b.1)) is Some bound = bounds.push (variable, bound.1.clone ())
      | !bounds.is_empty () = found.push (Template {
        name = f.name.text.clone (),
        bounds,
        decl = f.clone (),
        at = None,
      })
  mut it = (crate::lowering::copied_members program).into_iter ()
  loop
    Some m = it.next () else break
    found.push (Template {
      name = m.2.name.text.clone (),
      bounds = vec! \-> (String::new (), m.0),
      decl = m.2,
      at = Some m.1,
    })
  found

pub(crate) members_of : &Program -> &[String] -> Vec (String, String)
members_of program kinded =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Class declared && kinded.contains (&declared.name.text) =
      mut it1 = declared.members.iter ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f = found.push (f.name.text.clone (), declared.name.text.clone ())
  found
```

`sites_of` reads from the outcome the constructors at every instantiation, by span.
`copy_sites` and `sites_for` re-derive the sites inside a copy, where the template's
type parameter has become a known constructor.

```voltaic
pub(crate) sites_of : &Store -> &Outcome -> Vec (Span, Vec (Option String))
sites_of store outcome =
  mut found : Vec (Span, Vec (Option String)) = Vec::new ()
  mut it = store.sites ().into_iter ()
  loop
    Some site = it.next () else break
    resolved = Instantiation::at site.span (outcome.resolved (&site.constructor))
    | found.iter ().position (\s -> s.0 == site.span) is Some at = found[at].1.push (ground_name $ &resolved)
    | found.iter ().position (\s -> s.0 == site.span) is None    = found.push (site.span, vec! \-> ground_name $ &resolved)
  found

ground_name : &Instantiation -> Option String
ground_name site =
  | &site.constructor is Ty::Con { name, .. } && name != voltaic_lattice::ARROW =
    | voltaic_lattice::impl_bound name is Some bound && (bound.0.strip_prefix "impl ").is_some_and (\t -> crate::lowering::trait_bound (t.trim ()) == Some bound.1) =
      return Some $ bound.0[5..bound.0.len ()].trim ().to_string ()
    Some $ name.clone ()
  | _                                                                           = None

copy_sites : &Program -> &Template -> &FnDecl -> &Declarations -> Vec (Span, Vec (Option String))
copy_sites pristine template copy published =
  mut scratch = pristine.clone ()
  mut it = scratch.items.iter_mut ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && f.name.text == template.name =
      f.clauses := Vec::new ()
  scratch.items.push (Item::Fn $ copy.clone ())
  mut found = voltaic_lattice::walk $ &scratch
  mut it = published.members.iter ()
  loop
    Some m = it.next () else break
    found.known.members.push (m.clone ())
  mut it = published.types.iter ()
  loop
    Some t = it.next () else break
    found.known.types.push (t.clone ())
  outcome = voltaic_lattice::solve_with (&found.store) (&found.known)
  ((sites_of (&found.store) $ &outcome).into_iter ().filter (\s -> encloses template.decl.span s.0)).collect ()
```

`copied` builds a copy: the template's declaration under the copy's name, with the
class bounds removed and the applied type variable replaced in the signature through
[`applied`](applied.vlt.md).

```voltaic
pub(crate) encloses : Span -> Span -> bool
encloses outer inner = outer.0 <= inner.0 && inner.1 <= outer.1

pub(crate) copied : &Template -> &[&Oracle] -> FnDecl
copied template chosen =
  mut copy = template.decl.clone ()
  constructors : Vec String = (chosen.iter ().map (\o -> o.constructor.clone ())).collect ()
  copy.name := Ident {
    text = copy_name (&template.name) $ constructors.as_slice (),
    span = template.decl.name.span,
  }
  | template.at.is_some () =
    copy.member := false
    copy.class_block := None
    copy.owner := None
    copy.leading.retain (\t -> t.kind == TriviaKind::Attribute)
    return copy
  mut it = template.bounds.iter ().zip (chosen.iter ())
  loop
    Some pair = it.next () else break
    variable = &pair.0.0
    oracle   = *pair.1
    mut it1 = copy.sig.params.iter_mut ()
    loop
      Some p = it1.next () else break
      | &mut p.ty is Some written =
        written.text := spelled (&written.text) variable oracle
    | &mut copy.sig.ret is Some written =
      written.text := spelled (&written.text) variable oracle
    copy.sig.generics.retain (\g -> g != variable)
    mut it1 = oracle.rest.iter ()
    loop
      Some r = it1.next () else break
      | !copy.sig.generics.contains r = copy.sig.generics.push (r.clone ())
    copy.sig.bounds.retain (\b -> &b.0 != variable)
  copy.leading.retain (\t -> t.kind == TriviaKind::Attribute)
  copy
```

`spelled` and its variants write a type's text at an instance, and `at_instance`
rewrites a member's signature for the instance it is copied from.

```voltaic
pub(crate) spelled : &str -> &str -> &Oracle -> String
spelled text variable oracle = spelled_at text variable (&oracle.constructor) $ oracle.rest.as_slice ()

spelled_at : &str -> &str -> &str -> &[String] -> String
spelled_at text variable constructor rest =
  | crate::lowering::trait_bound constructor is Some bound = crate::applied::applied_trait text variable (&format! \-> "impl {constructor}<{bound} = ")
  | crate::lowering::trait_bound constructor is None       = crate::applied::applied text variable constructor rest

pub(crate) at_instance : &mut FnDecl -> &str -> &voltaic_ast::TypeApp -> Option (&Lowering) -> ()
at_instance f variable target lowering =
  mut constructor = target.head.text.clone ()
  mut rest : Vec String = (target.args.iter ().map (\a -> voltaic_ast::TypeApp::rust_name $ &a.text)).collect ()
  element = lowering.is_some_and (\l -> l.access ().is_some () && l.base ().is_none ())
  | lowering.and_then (\l -> l.base ()) is Some base =
    constructor := base.to_string ()
    rest := rest.split_off (rest.len ().min 1)
  | element                                          =
    rest := Vec::new ()
  mut it = f.sig.params.iter_mut ()
  loop
    Some p = it.next () else break
    | &mut p.ty is Some written =
      written.text := spelled_for (&written.text) variable (&constructor) (rest.as_slice ()) element
  | &mut f.sig.ret is Some written =
    written.text := spelled_for (&written.text) variable (&constructor) (rest.as_slice ()) element
  f.sig.generics.retain (\g -> g != variable)
  mut it = rest.iter ()
  loop
    Some r = it.next () else break
    | !f.sig.generics.contains r = f.sig.generics.push (r.clone ())
  f.sig.bounds.retain (\b -> b.0 != variable)
  ()

spelled_for : &str -> &str -> &str -> &[String] -> bool -> String
spelled_for text variable constructor rest element =
  | element =
    return crate::applied::unwrapped text variable
  spelled_at text variable constructor rest
```

`place` inserts the copies. `copy_name` names one from the template and its
constructors, in snake case.

```voltaic
pub(crate) place : &mut Program -> Vec (String, FnDecl) -> ()
place program copies =
  | copies.is_empty () =
    return ()
  items = std::mem::take $ &mut program.items
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    name =
      | &item is Item::Fn f       = Some $ f.name.text.clone ()
      | &item is Item::Instance i = i.r#class.as_ref ().map (\c -> crate::lowering::instance_key (&c.head.text) (&i.target.head.text))
      | _                         = None
    program.items.push item
    | name is Some held =
      mut first = true
      mut it1 = copies.iter ()
      loop
        Some pair = it1.next () else break
        | pair.0 == held =
          mut copy = pair.1.clone ()
          | !first && !held.starts_with "instance " =
            copy.trailing := None
          first := false
          program.items.push (Item::Fn copy)
  ()

pub(crate) copy_name : &str -> &[String] -> String
copy_name name constructors =
  mut out = format! \-> "__vlt_{name}"
  mut it = constructors.into_iter ()
  loop
    Some constructor = it.next () else break
    out.push '_'
    out.push_str (&snake constructor)
  out

snake : &str -> String
snake text =
  mut out = String::new ()
  mut it = text.chars ()
  loop
    Some ch = it.next () else break
    | ch == ':'          =
      | !out.is_empty () && !out.ends_with '_' = out.push '_'
    | ch.is_uppercase () =
      | !out.is_empty () && !out.ends_with '_' = out.push '_'
      out.extend (ch.to_lowercase ())
    | _                  = out.push ch
  out
```

`inlined` substitutes an argument into an oracle's `pure`. `rewrite_site` and
`substitute_site` are the hooks for [`visit`](visit.vlt.md).

```voltaic
pub(crate) inlined : &Pure -> &Expr -> Expr
inlined pure value =
  mut body = pure.body.clone ()
  argument = Argument {
    param = pure.param.clone (),
    value = value.clone (),
  }
  crate::visit::rewrite_expr (&mut body) (Pass::Substitute $ &argument)
  body

pub(crate) rewrite_site : &mut Expr -> &Rewrites -> ()
rewrite_site e plan =
  | plan.replacement e is Some next =
    *e := next
  ()

pub(crate) substitute_site : &mut Expr -> &Argument -> ()
substitute_site e argument =
  | e is Expr::Ident id && id.text == argument.param =
    *e := argument.value.clone ()
  | e is Expr::Record { fields, .. }                 =
    mut it = fields.iter_mut ()
    loop
      Some field = it.next () else break
      | field.value.is_none () && field.name.text == argument.param =
        field.value := Some $ argument.value.clone ()
  | _                                                = ()
  ()

test "a copy is named for its template and its constructor in snake case"
  assert_eq! \-> copy_name "both" $ &["Option".to_string ()] \-> "__vlt_both_option"
  assert_eq! \-> copy_name "both" $ &["ParseResult".to_string ()] \-> "__vlt_both_parse_result"
  assert_eq! \-> copy_name "both" $ &["std::io::Result".to_string ()] \-> "__vlt_both_std_io_result"

test "a copy of a template with two constructor variables is named for both, in order"
  assert_eq! \-> copy_name "paired" $ &["Option".to_string (), "Result".to_string ()] \-> "__vlt_paired_option_result"
  assert_eq! \-> copy_name "paired" $ &["Result".to_string (), "Option".to_string ()] \-> "__vlt_paired_result_option"
```
