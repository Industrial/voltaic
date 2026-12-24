# Specialising functions over a class

A function constrained by a class over a type constructor is a template. Rust cannot
express it, so each call is pointed at a copy of the template made for the constructor
Lattice found at that call, with the class's operations replaced by what the
instance's oracle says they lower to. This module holds the rewriting plan and the
loop that makes the copies; the helpers are in
[`specialise_sites`](specialise_sites.vlt.md). [doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) is the design.

An `Argument` substitutes an expression for a parameter. A `Pair` is a copy still to
be made: a template and the constructors to make it at, with the call that asked.

```voltaic
@!voltaic::propagate

import voltaic_ast::Span
import voltaic_lattice::{Outcome, Store}

import crate::specialise_sites::{collisions, copied, copy_name, encloses, inlined, instance_clash, mark_tail, members_of, oracles_for, ordered, ordinary, place, placed_after, rooted, sites_for, sites_of, templates_named, templates_of}

pub const MAX_PAIRS : usize = 64
```

A name inside a body plays one of two roles: it is a template, or a member of a class.

A `Template` is a function to copy, the class bound on each of its type parameters,
and the constructor it is pinned to when it is an instance's own member.

`Rewrites` is the plan for one body. It knows the templates, the class members, the
oracles, the declared instances and the constructors Lattice found at each call, and
it collects refusals and the pairs the body asks for. Its members do the rewriting:

- `called` rewrites a call. A call of a template becomes a call of the copy named for
  its constructors, through `copy_called`, and asks for that copy. A call of a class
  member goes to `pure_call` or `bind_call`.
- `site`, `oracle` and `candidates` look up what is known at a span, and a call whose
  instance cannot be determined is refused.
- `lowered` rewrites a whole `do` block according to its oracle: into statements, into
  nested closures, into an `async` block, or into threaded calls.
- `awaited_at`, `statement_at` and `parameter_at` answer which lowering applies at a
  span, for the passes that finish the job.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Argument
  pub(crate) param String
  pub(crate) value Expr

@derive Debug Clone PartialEq Eq
pub data Pair
  pub(crate) template     String
  pub(crate) constructors (Vec String)
  pub(crate) span         Span
  pub(crate) root         usize

@derive Debug Clone PartialEq Eq
data Role
  = Template (Vec<String>)
  | Member String

@derive Debug Clone
pub(crate) data Template
  pub(crate) name   String
  pub(crate) bounds (Vec (String, String))
  pub(crate) decl   FnDecl
  pub(crate) at     (Option String)

@derive Debug Clone PartialEq Eq
pub data Rewrites
  pub(crate) templates (Vec (String, Vec String))
  pub(crate) members   (Vec (String, String))
  pub(crate) oracles   (Vec Oracle)
  pub(crate) declared  (Vec (String, String))
  pub(crate) sites     (Vec (Span, Vec (Option String)))
  pub(crate) inside    (Option (String, Vec (String, String)))
  pub(crate) shadowed  (RefCell (Vec (String, Span)))
  pub(crate) borrowed  (RefCell (Vec (String, String)))
  pub(crate) pairs     (RefCell (Vec Pair))
  pub(crate) open      (RefCell (Vec Unresolved))
  pub(crate) named     (RefCell (Vec (Span, String)))
  pub(crate) called    (RefCell (Vec Span))
  pub(crate) tails     (RefCell (Vec (Span, String)))
  pub(crate) lifted    (RefCell (Vec (Span, Expr)))

  pub(crate) finish : Self -> (Vec Unresolved, Vec Pair)
  finish =
    called_local   = called.into_inner ()
    mut open_local = open.into_inner ()
    mut each = named.into_inner ().into_iter ()
    loop
      Some named_local = each.next () else break
      | !called_local.contains (&named_local.0) = open_local.push (Unresolved {
        name = named_local.1.clone (),
        shown = format! \-> "`{named_local.1}` is a template, and is named here outside a call, where no constructor is fixed for it",
        span = named_local.0,
        code = Code::InstanceUnresolved,
        related = Vec::new (),
      })
    | open_local.iter ().any (\u -> u.code == Code::SpecialisationDiverges) = open_local.retain (\u -> u.code == Code::SpecialisationDiverges)
    (open_local, pairs.into_inner ())

  classes_inside =
    mut found : Vec (&str) = Vec::new ()
    | &inside is Some inside_local =
      mut each = inside_local.1.iter ()
      loop
        Some bound = each.next () else break
        | !found.iter ().any (\c -> *c == bound.0) = found.push (bound.0.as_str ())
    found

  pub(crate) context_at : &Self -> &str -> Option (&str)
  context_at constructor =
    Some inside_local = &inside else return None
    | inside_local.1.len () == 1 =
      return Some $ inside_local.1[0].0.as_str ()
    mut found : Vec (&str) = Vec::new ()
    mut each = inside_local.1.iter ()
    loop
      Some bound = each.next () else break
      | bound.1 == constructor && !found.iter ().any (\c -> *c == bound.0) = found.push (bound.0.as_str ())
    | found.len () == 1 =
      return ~found.pop ()
    None

  pub(crate) shown_inside : String
  shown_inside =
    Some inside_local = &inside else return String::new ()
    shown : Vec (&str) = (inside_local.1.iter ().map (\b -> b.1.as_str ())).collect ()
    shown.join ", "

  pub(crate) called : &Self -> &Expr -> &[Expr] -> bool -> Span -> Option Expr
  called callee args is_dollar span =
    Expr::Ident id = callee else return None
    role = it.role (&id.text) id.span
    it.called.borrow_mut ().push id.span
    wanted =
      | &role is Role::Template classes = classes.len ()
      | &role is Role::Member _         = 1
    Some found = (it.site_all id.span).filter (\f -> f.len () >= wanted) else
      it.refuse Code::InstanceUnresolved (format! \-> "cannot resolve which constructor this use of `{id.text}` is at") id.span (&id.text)
      return None
    mut constructors = Vec::new ()
    mut each = found.iter ().take wanted
    loop
      Some slot = each.next () else break
      Some constructor = slot else
        | role is Role::Template _ && &inside is Some inside_local = it.refuse Code::SpecialisationDiverges (format! \-> "`{id.text}` is called inside `{inside_local.0}`'s copy at `{(.shown_inside it)}` at a constructor nothing fixes, so polymorphic recursion over the class parameter has no finite set of copies") id.span (&id.text)
        | _                                                             = it.refuse Code::InstanceUnresolved (format! \-> "cannot resolve which constructor this use of `{id.text}` is at") id.span (&id.text)
        return None
      constructors.push (constructor.clone ())
    | role is Role::Template classes =
      mut each = (0..wanted).into_iter ()
      loop
        Some at = each.next () else break
        owner       = &classes[at]
        constructor = &constructors[at]
        | (it.oracle (Some $ owner.as_str ()) constructor).is_none () =
          | !it.declares (Some $ owner.as_str ()) constructor = it.refuse Code::InstanceUnresolved (format! \-> "`{constructor}` has no instance of `{owner}`, so `{id.text}` has no copy to call") id.span (&id.text)
          return None

        | (it.oracle (Some $ owner.as_str ()) constructor).is_some_and (\o -> o.has "static") =
          it.refuse Code::LoweringShape (format! \-> "`{id.text}` is a template, and a template is not copied at `{constructor}`: its `static` instance needs `Send + 'static` bounds on the copy's generics that nothing writes. Call it with a concrete `{constructor}` written out, or write the `do` here") id.span (&id.text)
          return None

        | (it.oracle (Some $ owner.as_str ()) constructor).is_some_and (\o -> o.lift.is_some ()) =
          it.refuse Code::LoweringShape (format! \-> "`{id.text}` is a template, and a template is not copied at `{constructor}`: its `lift` instance passes an `async` block to a function whose bounds on the copy's generics nothing writes. Call it with a concrete `{constructor}` written out, or write the `do` here") id.span (&id.text)
          return None
      it.copy_called id constructors args is_dollar span
    | role is Role::Member first     =
      constructor = constructors[0].clone ()
      owners =
        | it.context_at (&constructor) is Some own && members.iter ().any (\m -> m.0 == id.text && m.1 == own) = vec! \-> own.to_string ()
        | it.context_at (&constructor) is Some _                                                                    = vec! \-> first.clone ()
        | it.context_at (&constructor) is None                                                                      = it.owners (&id.text) (&constructor)
      | owners.len () > 1 =
        it.refuse Code::InstanceUnresolved (format! \-> "more than one instance of `{constructor}` could answer this `{id.text}`: {(.join ", " owners)}") id.span (&id.text)
        return None
      owner = (owners.first ().unwrap_or (&first)).clone ()
      Some oracle = it.oracle (Some $ &owner) (&constructor) else
        | !it.declares (Some $ &owner) (&constructor) = it.refuse Code::InstanceUnresolved (format! \-> "`{constructor}` has no instance of `{owner}`, so `{id.text}` has nothing to lower to") id.span (&id.text)
        return None

      | oracle.lowering == Lowering::Copied = it.copy_called id (vec! \-> constructor) args is_dollar span
      | id.text.as_str () is "pure"         = ~it.pure_call oracle id args span
      | id.text.as_str () is "bind"         = ~it.bind_call oracle id args span
      | _                                   =
        it.refuse Code::LoweringShape (format! \-> "`{id.text}` is a member of `{owner}`, and milestone 1 lowers only `bind` and `pure`") id.span (&id.text)
        None

  pub(crate) copy_called : &Self -> &Ident -> Vec String -> &[Expr] -> bool -> Span -> Option Expr
  copy_called id constructors args is_dollar span =
    text = copy_name (&id.text) $ constructors.as_slice ()
    pairs.borrow_mut ().push (Pair {
      template = id.text.clone (),
      constructors,
      span = id.span,
      root = 0,
    })
    Some (Expr::Call {
      callee = Box::new $ Expr::Ident (Ident {
        text,
        span = id.span,
      }),
      args = args.to_vec (),
      is_dollar,
      span,
    })

  pub(crate) shadow : Vec (String, Span) -> ()
  shadow names =
    _previous = shadowed.replace names
    ()

  pub(crate) borrow_from : Vec (String, String) -> ()
  borrow_from names =
    _previous = borrowed.replace names
    ()

  role : &Self -> &str -> Span -> Option Role
  role name at =
    | shadowed.borrow ().iter ().any (\s -> s.0 == name && encloses s.1 at) =
      return None
    mut each = templates.iter ()
    loop
      Some t = each.next () else break
      | t.0 == name =
        return Some $ Role::Template $ t.1.clone ()
    mut each = it.classes_inside ().into_iter ()
    loop
      Some own = each.next () else break
      | members.iter ().any (\m -> m.0 == name && m.1 == own) =
        return Some $ Role::Member $ own.to_string ()
    mut each = members.iter ()
    loop
      Some m = each.next () else break
      | m.0 == name =
        return Some $ Role::Member $ m.1.clone ()
    None

  pub(crate) site : Span -> Option (Option String)
  site span = (it.site_all span).map (\found -> found.first ().cloned ().flatten ())

  pub(crate) site_all : Span -> Option (Vec (Option String))
  site_all span =
    mut each = sites.iter ()
    loop
      Some s = each.next () else break
      | s.0 == span =
        return Some $ s.1.clone ()
    None

  pub(crate) oracle : Option (&str) -> &str -> Option (&Oracle)
  oracle wanted constructor =
    mut found = it.candidates wanted constructor
    | found.len () == 1 =
      return ~found.pop ()
    None

  pub(crate) candidates : Option (&str) -> &str -> Vec (&Oracle)
  candidates wanted constructor = (oracles.iter ().filter (\o -> o.constructor == constructor && wanted.is_none_or (\c -> c == o.r#class) && (wanted.is_some () || o.lowering != Lowering::Copied))).collect ()

  pub(crate) declares : Option (&str) -> &str -> bool
  declares wanted constructor = declared.iter ().any (\d -> d.1 == constructor && wanted.is_none_or (\c -> c == d.0))

  pub(crate) declares_bind : Option (&str) -> &str -> bool
  declares_bind wanted constructor = declared.iter ().any (\d -> d.1 == constructor && wanted.is_none_or (\c -> c == d.0) && !oracles.iter ().any (\o -> o.r#class == d.0 && o.constructor == constructor && o.lowering == Lowering::Copied))

  pub(crate) owners : &str -> &str -> Vec String
  owners name constructor = ((members.iter ().filter (\m -> m.0 == name && (it.oracle (Some $ &m.1) constructor).is_some ())).map (\m -> m.1.clone ())).collect ()

  pub(crate) refuse : Code -> String -> Span -> &str -> ()
  refuse code shown span name =
    open.borrow_mut ().push (Unresolved {
      name = name.to_string (),
      shown,
      span,
      code,
      related = Vec::new (),
    })
    ()

  pub(crate) replacement : &Expr -> Option Expr
  replacement e =
    | e is Expr::Ident id                               =
      | (it.role (&id.text) id.span).is_some () = named.borrow_mut ().push (id.span, id.text.clone ())
      None
    | e is Expr::Call { callee, args, is_dollar, span } = ~called callee (args.as_slice ()) (*is_dollar) (*span)
    | e is Expr::Do { body, form, span }                =
      | *form == DoForm::Statement =
        return None
      ~it.lowered body (*span)
    | _                                                 = None

  pub(crate) pure_call : &Oracle -> &Ident -> &[Expr] -> Span -> Option Expr
  pure_call oracle id args span =
    Some pure = &oracle.pure else
      user = (inside.as_ref ().map (\i -> i.0.as_str ())).unwrap_or "this call"
      it.refuse Code::LoweringShape (format! \-> "`{oracle.constructor}`'s instance of `{oracle.r#class}` writes no `pure`, and `{user}` needs one here") id.span (&id.text)
      return None
    [value] = args else
      it.refuse Code::LoweringShape ("`pure` is inlined by substitution, so it is called with exactly one argument".to_string ()) id.span (&id.text)
      return None
    | oracle.lift.is_some () = lifted.borrow_mut ().push (span, value.clone ())
    Some $ inlined pure value

  pub(crate) bind_call : &Oracle -> &Ident -> &[Expr] -> Span -> Option Expr
  bind_call oracle id args span =
    | &oracle.lowering is Lowering::Closure method && args.len () == 2      = Some (Expr::Dot {
      recv = Box::new $ args[0].clone (),
      name = Ident {
        text = method.text.clone (),
        span = id.span,
      },
      args = vec! \-> args[1].clone (),
      span,
    })
    | &oracle.lowering is Lowering::Statement && args.len () == 2           =
      mut rows = bind_rows (&args[0]) (&args[1]) span
      | tails.borrow ().iter ().any (\t -> t.0 == span && t.1 == oracle.constructor) =
        | rows.len () == 1 =
          return rows.pop ().map (\s -> s.expr)
        return Some (Expr::Block {
          label = None,
          body = Block {
            stmts = rows,
            span,
          },
          span,
        })
      Some (Expr::TryBlock {
        body = Block {
          stmts = rows,
          span,
        },
        span,
      })
    | &oracle.lowering is Lowering::Awaited                                 =
      it.refuse Code::LoweringShape (format! \-> "an explicit `bind` at `{oracle.constructor}`'s instance is not lowered: write a `do`, which becomes an `async` function or block") id.span (&id.text)
      None
    | &oracle.lowering is Lowering::Parameter _ or Lowering::Stacked { .. } =
      it.refuse Code::LoweringShape ("an explicit `bind` at a `parameter` instance is not lowered, because its rows need the state: write a `do` instead".to_string ()) id.span (&id.text)
      None
    | &oracle.lowering is Lowering::Resumable _                             =
      it.refuse Code::ResumableShape (format! \-> "an explicit `bind` at `{oracle.constructor}`'s resumable instance is not lowered, because each row is a state of an enum: write a `do` as a function's whole body instead") id.span (&id.text)
      None
    | _                                                                     =
      it.refuse Code::LoweringShape ("an explicit `bind` is lowered only when it is given both its arguments, `bind m f`: apply it to both, or write a `do` instead".to_string ()) id.span (&id.text)
      None

  pub(crate) lowered : &Self -> &Block -> Span -> Option Expr
  lowered body span =
    keyword = (span.0, span.0 + 2)
    Some (Some constructor) = it.site span else
      it.refuse Code::InstanceUnresolved (String::new ()) keyword "do"
      return None
    found = it.candidates (~it.context_at (&constructor)) (&constructor)
    | found.len () > 1 =
      classes : Vec (&str) = (found.iter ().map (\o -> o.r#class.as_str ())).collect ()
      it.refuse Code::InstanceUnresolved (format! \-> "more than one instance of `{constructor}` could bind this `do`: {(.join ", " classes)}") keyword "do"
      return None
    Some oracle = found.first () else
      | !it.declares_bind (~it.context_at (&constructor)) (&constructor) = it.refuse Code::InstanceUnresolved (String::new ()) keyword "do"
      return None

    | oracle.lowering == Lowering::Copied =
      it.refuse Code::InstanceUnresolved (format! \-> "`{oracle.r#class}` is a class of two-argument constructors, and has no bind to write this `do` at `{constructor}` with") keyword "do"
      return None
    open.borrow_mut ().extend (crate::unit_row::unit_rows body)
    | &oracle.lift is Some path =
      return Some $ crate::awaited::lifted path body (it.lifted.borrow ().as_slice ()) span

    | &oracle.lowering is Lowering::Statement                               = Some (Expr::TryBlock {
      body = voltaic_emit::sequenced body,
      span,
    })
    | &oracle.lowering is Lowering::Awaited                                 = Some (Expr::AsyncBlock {
      body = crate::awaited::awaited_rows body,
      is_move = true,
      span,
    })
    | &oracle.lowering is Lowering::Closure method                          =
      | oracle.has "repeated" =
        mut each = (crate::capture::captured_sources body).into_iter ()
        loop
          Some capture = each.next () else break
          it.refuse Code::ContinuationCapture (format! \-> "`{capture.0}` is bound outside the continuation that runs this row, and `{method.text}`'s continuation runs once per element, so `{capture.0}` would be moved out of it more than once") capture.1 (&capture.0)

      | oracle.has "static" =
        mut each = (crate::capture::borrowed_captures body (borrowed.borrow ().as_slice ())).into_iter ()
        loop
          Some capture = each.next () else break
          it.refuse Code::ContinuationCapture (format! \-> "`{capture.0}` is a borrow, `{capture.2}`, used inside the continuation of this `do`'s first row, and `{method.text}`'s continuation must be `'static`, which a borrow of a shorter life is not") capture.1 (&capture.0)
      Some (Expr::BindBlock {
        method = Ident {
          text = method.text.clone (),
          span = keyword,
        },
        body = body.clone (),
        span,
      })
    | &oracle.lowering is Lowering::Parameter _ or Lowering::Stacked { .. } =
      | !tails.borrow ().iter ().any (\t -> t.0 == span && t.1 == constructor) = it.refuse Code::ParameterPosition (format! \-> "this `do` is at `{constructor}`, a `parameter` instance, so its rows need the state, and only the whole body of a function whose declared return type is `{constructor}<…>` has it") keyword "do"
      None
    | &oracle.lowering is Lowering::Copied                                  = None
    | &oracle.lowering is Lowering::Resumable _                             =
      it.refuse Code::ResumableShape (format! \-> "this `do` is at `{constructor}`, a resumable instance, and only the whole body of a function whose declared return type is `{constructor}<…>` becomes its state enum") keyword "do"
      None

  pub(crate) awaited_at : Span -> Option (&str) -> bool
  awaited_at span head =
    Some (Some constructor) = it.site span else return false
    | head != Some (constructor.as_str ()) =
      return false
    (it.oracle (it.context_at (&constructor)) (&constructor)).is_some_and (\o -> o.lowering == Lowering::Awaited && o.lift.is_none ())

  pub(crate) statement_at : Span -> Option (&str) -> bool
  statement_at span head =
    Some (Some constructor) = it.site span else return false
    | head != Some (constructor.as_str ()) =
      return false
    (it.oracle (it.context_at (&constructor)) (&constructor)).is_some_and (\o -> o.lowering == Lowering::Statement)

  pub(crate) parameter_at : Span -> Option (&str) -> Option String
  parameter_at span head =
    Some (Some constructor) = it.site span else return None
    | head != Some (constructor.as_str ()) =
      return None

    | (it.oracle (~it.context_at (&constructor)) (&constructor)).is_some_and (\o -> o.lowering.access ().is_some ()) =
      return Some constructor
    None

Rewrites::new : Vec (String, Vec String) -> Vec (String, String) -> &[Oracle] -> Vec (String, String) -> Vec (Span, Vec (Option String)) -> Option (String, Vec (String, String)) -> Self
Rewrites::new templates members oracles declared sites inside = Rewrites {
  templates,
  members,
  oracles = oracles.to_vec (),
  declared,
  sites,
  inside,
  shadowed = RefCell::new $ Vec::new (),
  borrowed = RefCell::new $ Vec::new (),
  pairs = RefCell::new $ Vec::new (),
  open = RefCell::new $ Vec::new (),
  named = RefCell::new $ Vec::new (),
  called = RefCell::new $ Vec::new (),
  tails = RefCell::new $ Vec::new (),
  lifted = RefCell::new $ Vec::new (),
}
```

`specialise` first rewrites the ordinary functions, which yields the first pairs. It
then works a queue: for each pair not yet made, find the template and the oracles,
copy the template, rewrite the copy with a plan of its own, and queue the pairs the
copy asks for in turn. A call that needs more than `MAX_PAIRS` copies is polymorphic
recursion and is refused. Finally the copies are placed after their templates, and two
copies that would get the same name are reported.

```voltaic
pub specialise : &mut Program -> &Store -> &Outcome -> &Declarations -> &[Oracle] -> Vec Unresolved
specialise program store outcome published oracles =
  kinded     = crate::lowering::kinded_classes program
  named      = templates_named program $ kinded.as_slice ()
  members    = members_of program $ kinded.as_slice ()
  declared   = crate::lowering::declared_instances program
  everywhere = crate::implemented::through (sites_of store outcome) program (published.implements.as_slice ()) $ declared.as_slice ()
  plan       = Rewrites::new (named.clone ()) (members.clone ()) oracles (declared.clone ()) (everywhere.clone ()) None
  templates  = templates_of program $ kinded.as_slice ()
  | templates.is_empty () =
    ordinary program (kinded.as_slice ()) $ &plan
    return ordered (plan.finish ().0)
  pristine = program.clone ()
  ordinary program (kinded.as_slice ()) $ &plan
  finished  = plan.finish ()
  mut open  = finished.0
  mut queue = Vec::new ()
  mut it = finished.1.into_iter ()
  loop
    Some pair = it.next () else break
    queue.push (rooted pair $ queue.len ())
  mut grown : Vec usize = (std::iter::repeat_n 0 (queue.len ())).collect ()
  mut made : Vec (String, Vec String) = Vec::new ()
  mut copies : Vec (String, FnDecl) = Vec::new ()
  mut spelled : Vec (String, String, String, Span) = Vec::new ()
  mut at = 0
  loop
    | !(at < queue.len ()) =
      break
    pair = queue[at].clone ()
    at += 1
    key = (pair.template.clone (), pair.constructors.clone ())
    | made.contains (&key) =
      continue
    made.push key
    grown[pair.root] += 1
    | grown[pair.root] > MAX_PAIRS =
      open.push (Unresolved {
        name = pair.template.clone (),
        shown = format! \-> "specialising this call needs more than {MAX_PAIRS} copies, which is polymorphic recursion over the class parameter",
        span = queue[pair.root].span,
        code = Code::SpecialisationDiverges,
        related = Vec::new (),
      })
      break
    Some template = templates.iter ().find (\t -> t.name == pair.template && t.bounds.len () == pair.constructors.len () && t.at.as_ref ().is_none_or (\c -> pair.constructors.first () == Some c)) else continue
    Some chosen = oracles_for template (pair.constructors.as_slice ()) oracles else continue
    | template.at.is_none () && instance_clash template (chosen.as_slice ()) is Some shown =
      open.push (Unresolved {
        name = String::new (),
        shown,
        span = pair.span,
        code = Code::KindShape,
        related = Vec::new (),
      })
      continue
    mut copy = copied template $ chosen.as_slice ()
    fixed : Vec (String, String) = (chosen.iter ().map (\o -> (o.r#class.clone (), o.constructor.clone ()))).collect ()
    inner = Rewrites::new (named.clone ()) (members.clone ()) oracles (declared.clone ()) (sites_for (&pristine) template (&copy) published $ everywhere.as_slice ()) (Some (template.name.clone (), fixed))
    inner.shadow (crate::scope::bound_in_fn $ &mut copy)
    mark_tail (&mut copy) $ &inner
    crate::visit::rewrite_fn (&mut copy) (Pass::Specialise $ &inner)
    done = inner.finish ()
    open.extend done.0
    mut it = done.1.into_iter ()
    loop
      Some next = it.next () else break
      queue.push (rooted next pair.root)
    spelled.push (copy.name.text.clone (), template.name.clone (), pair.constructors.join ", ", pair.span)
    copies.push (placed_after template, copy)
  open.extend (collisions (spelled.as_slice ()) program)
  place program copies
  ordered open
```

`bind_rows` builds the statements a statement-form bind lowers to.

```voltaic
bind_rows : &Expr -> &Expr -> Span -> Vec Stmt
bind_rows m f at =
  taken = Expr::Try {
    inner = Box::new $ m.clone (),
    span = m.span (),
  }
  bare =
    | f is Expr::Paren { inner, .. } = inner.as_ref ()
    | _                              = f
  | bare is Expr::Lambda { params, body, .. } && params.len () == 1 =
    param = &params[0]
    bound = Expr::Binding $ Box::new (Binding {
      pattern = Pattern::Binding $ param.name.clone (),
      ty = param.ty.clone (),
      value = taken,
      is_mut = false,
      r#otherwise = None,
      span = param.span,
    })
    return [row bound at, row (body.as_ref ().clone ()) at] : Vec Stmt
  applied = Expr::Call {
    callee = Box::new $ f.clone (),
    args = vec! \-> taken,
    is_dollar = false,
    span = at,
  }
  vec! \-> row applied at

row : Expr -> Span -> Stmt
row expr at = Stmt {
  expr,
  span = at,
  leading = Vec::new (),
  trailing = None,
}
```
