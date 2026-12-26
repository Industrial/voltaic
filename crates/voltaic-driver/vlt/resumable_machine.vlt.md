# Building a resumable function's state machine

This is the driver for the `resumable` lowering: it finds the functions whose `do`
block is resumable, marks their stopping points before inference, and after inference
replaces each with an enum of states and its `step` function. The state model is in
[`resumable`](resumable.vlt.md) and [doc 125, Resumable Do](<../../../docs/125 - 127 - Resumable Do.md>) is the design.

`row`, `unpure` and `unpure_expr` rebuild statements, the last two stripping a `pure`
from a block's final value. `mentioned` lists the names a run of statements uses.

```voltaic
@!voltaic::propagate

import voltaic_ast::{Span, Trivia, TriviaKind}
import voltaic_lattice::{Outcome, Store, Ty}

import crate::nested::{Nested, nested_row, resumables}
import crate::resumable::{DONE, Field, Machine, Next, SHAPE, State, name_at, variant}
import crate::stepping::step_of
import crate::suspend::Prepared

pub(crate) row : Expr -> &Stmt -> Stmt
row expr was = Stmt {
  expr,
  span = was.span,
  leading = Vec::new (),
  trailing = None,
}

pub(crate) unpure : &Stmt -> Stmt
unpure stmt =
  mut out = stmt.clone ()
  | &mut out.expr is Expr::Binding b =
    b.value := unpure_expr $ &b.value
  out

pub(crate) unpure_expr : &Expr -> Expr
unpure_expr e =
  | e is Expr::Call { callee, args, .. } && args.len () == 1 && callee.as_ref () is Expr::Ident id && id.text == "pure" = args[0].clone ()
  | _                                                                                                                   = e.clone ()

pub(crate) mentioned : &[Stmt] -> Vec String
mentioned stmts =
  named = RefCell::new $ Vec::new ()
  mut it = stmts.iter ()
  loop
    Some stmt = it.next () else break
    mut copy = stmt.expr.clone ()
    crate::visit::rewrite_expr (&mut copy) (Pass::Mentions $ &named)
  (named.into_inner ().into_iter ().map (\n -> n.0)).collect ()
```

Reading a written type: its Rust spelling, the element of a collection, and its head
and arguments.

```voltaic
pub(crate) rust_type : &str -> String
rust_type text = (voltaic_lattice::from_text text).to_string ()

pub(crate) element_of : &str -> Option String
element_of text =
  trimmed = text.trim ()
  | (trimmed.strip_prefix '[').and_then (\t -> t.strip_suffix ']') is Some inner =
    return (inner.rsplit_once ';').map (\p -> p.0.trim ().to_string ())
  inner = ((text.trim ().strip_prefix "Vec<").and_then (\t -> t.strip_suffix '>'))?
  Some $ inner.trim ().to_string ()

pub(crate) head_of : &str -> Option (String, Vec String)
head_of text =
  | voltaic_lattice::from_text text is Ty::Con { name, args, .. } = Some (name, (args.iter ().map (\a -> a.to_string ())).collect ())
  | _                                                             = None
```

`carriers` picks the resumable oracles, and `resumable_fn` finds the one for a
function by its written return type.

```voltaic
carriers : &[Oracle] -> Vec (&Oracle)
carriers oracles = (oracles.iter ().filter (\o -> o.lowering.derives ().is_some ())).collect ()

pub(crate) resumable_fn : &FnDecl -> &[&'a Oracle] -> Option (&'a Oracle)
resumable_fn f found =
  written = f.sig.ret.as_ref ()?
  head    = (head_of $ &written.text)?
  | f.clauses.len () != 1 =
    return None
  block = f.clauses[0].body.plain ()?
  | !block.stmts.last ().is_some_and is_do =
    return None
  (found.iter ().find (\o -> o.constructor == head.0)).copied ()
```

`prepare` runs before Lattice. For every resumable function it visits the rows of the
`do` block with `drawn`, which records each bind as a checkpoint, marks draws from
other resumable functions ([`nested`](nested.vlt.md)) and rewrites calls of suspending
operations ([`suspend`](suspend.vlt.md)). The spans it returns are what `lower` cuts
at.

```voltaic
pub prepare : &mut Program -> Prepared
prepare program =
  read      = crate::lowering::oracles program
  found     = carriers $ read.0.as_slice ()
  mut spans = Prepared::default ()
  | found.is_empty () =
    return spans
  operations = crate::suspend::operations program
  known      = resumables program (found.as_slice ())
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    Item::Fn f = item else continue
    | (resumable_fn f $ found.as_slice ()).is_none () =
      continue
    ClauseBody::Plain block = &mut f.clauses[0].body else continue
    Some last = block.stmts.last_mut () else continue
    Expr::Do {
      body,
      ..
    } = &mut last.expr else continue
    drawn (&mut body.stmts) (&mut spans) (known.as_slice ()) $ operations.as_slice ()
  spans.resumes := crate::suspend::keyword program
  spans

checkpoint_of : &Expr -> Option (Expr, Span)
checkpoint_of e =
  pair =
    | e is Expr::Draw { name, value, span }                  = (Pattern::Binding $ name.clone (), value, *span)
    | e is Expr::Await { pattern = Some bound, value, span } = (bound.clone (), value, *span)
    | _                                                      =
      return None
  Some (Expr::Binding $ Box::new (Binding {
    pattern = pair.0,
    ty = None,
    value = pair.1.as_ref ().clone (),
    is_mut = false,
    r#otherwise = None,
    span = pair.2,
  }), pair.2)

drawn : &mut [Stmt] -> &mut Prepared -> &[Nested] -> &[crate::suspend::Operation] -> ()
drawn stmts spans known operations =
  mut it = stmts.iter_mut ()
  loop
    Some stmt = it.next () else break
    | checkpoint_of (&stmt.expr) is Some found                   =
      spans.checkpoints.push found.1
      stmt.expr := crate::suspend::suspended (nested_row found.0 known) found.1 operations spans
    | &mut stmt.expr is Expr::Ladder { rows, .. }                =
      mut each = rows.iter_mut ()
      loop
        Some r = each.next () else break
        drawn (&mut r.body.stmts) spans known operations
    | &mut stmt.expr is Expr::If { then_block, r#otherwise, .. } =
      drawn (&mut then_block.stmts) spans known operations
      | r#otherwise is Some other = drawn (&mut other.stmts) spans known operations
    | &mut stmt.expr is Expr::For { body, .. }                   = drawn (&mut body.stmts) spans known operations
    | &mut stmt.expr is Expr::Loop { body, .. }                  = drawn (&mut body.stmts) spans known operations
    | _                                                          = ()
  ()
```

`lower` runs after Lattice, when the types of the locals are known. One function
defines the state enum of a constructor, and a second function over the same
constructor is refused. For each function it builds a `Machine`, calls `machine_of`,
and inserts the generated items after the function.

```voltaic
pub lower : &mut Program -> &Store -> &Outcome -> &[Oracle] -> &Prepared -> Vec Unresolved
lower program store outcome oracles prepared =
  found    = carriers oracles
  mut open = Vec::new ()
  | found.is_empty () =
    return open
  known = resumables program (found.as_slice ())
  hashes = crate::hash::hash_program program
  mut claimed : Vec (String, Span, String) = Vec::new ()
  mut added : Vec (usize, Vec Item) = Vec::new ()
  mut at = 0
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    at += 1
    Item::Fn f = item else continue
    Some oracle = resumable_fn f $ found.as_slice () else continue
    | claimed.iter ().find (\c -> c.0 == oracle.constructor) is Some first =
      open.push (Unresolved {
        name = f.name.text.clone (),
        shown = format! \-> "`{oracle.constructor}` is a resumable instance's type, and its state enum is already the one `{first.2}`'s `do` defines: one function's `do` is one enum, so give this one its own constructor",
        span = f.name.span,
        code = Code::ResumableShape,
        related = vec! \-> (first.1, "the function that defines the enum".to_string ()),
      })
      silenced f
      continue
    claimed.push (oracle.constructor.clone (), f.name.span, f.name.text.clone ())
    machine = Machine {
      owner = oracle.constructor.clone (),
      shape = shape_of (hashes.as_slice ()) f,
      nested = known.clone (),
      checkpoints = prepared.checkpoints.clone (),
      suspensions = prepared.suspensions.clone (),
      locals = store.locals ().to_vec (),
      outcome = outcome.clone (),
      states = RefCell::new $ Vec::new (),
      open = RefCell::new $ Vec::new (),
    }
    built = machine_of f oracle $ &machine
    open.extend (machine.open.into_inner ())
    | built is Some items = added.push (at, items)
    | built is None       = silenced f
  mut offset = 0
  mut each = added.into_iter ()
  loop
    Some pair = each.next () else break
    mut it1 = pair.1.into_iter ()
    loop
      Some item = it1.next () else break
      program.items.insert (pair.0 + offset) item
      offset += 1
  mut each = program.items.iter_mut ()
  loop
    Some item = each.next () else break
    Item::Class c = item else continue
    | c.members.iter ().any (\m -> crate::suspend::suspends m (prepared.suspensions.as_slice ())) = c.leading.push (Trivia {
      kind = TriviaKind::Attribute,
      text = "allow(dead_code)".to_string (),
      span = c.span,
    })
  open
```

`machine_of` produces the items for one function: the enum, from `data_of`, and the
instance holding `step`, from [`stepping`](stepping.vlt.md). It refuses a state that
would store a borrow or a local whose type Lattice did not solve, since a stored state
has to be a plain value. The function's own body becomes the construction of the first
state.

```voltaic
machine_of : &mut FnDecl -> &Oracle -> &Machine -> Option (Vec Item)
machine_of f oracle machine =
  written = f.sig.ret.clone ()?
  head    = (head_of $ &written.text)?
  [element] = head.1.as_slice () else
    machine.refuse Code::ResumableShape (format! \-> "`{f.name.text}` returns `{written.text}`, and a resumable instance's type takes one argument, the value its `do` finishes with") written.span (&f.name.text)
    return None
  element = element.clone ()
  shape = machine.shape
  mut env : Vec Field = Vec::new ()
  mut it = f.sig.params.iter ().zip (f.clauses[0].patterns.iter ())
  loop
    Some pair = it.next () else break
    Pattern::Binding name = pair.1 else
      machine.refuse Code::ResumableShape (format! \-> "`{f.name.text}` is resumable, so its parameters are the first state's fields, and a parameter written as a pattern has no one name to hold") pair.0.span (&f.name.text)
      return None
    env.push (Field {
      is_mut = false,
      name = name.text.clone (),
      ty = pair.0.ty.as_ref ().map (\t -> rust_type $ &t.text),
      span = pair.0.span,
    })
  ClauseBody::Plain block = &f.clauses[0].body else return None
  last = block.stmts.last ()?
  Expr::Do {
    body,
    span,
    ..
  } = &last.expr else return None
  span  = *span
  first = machine.open_state (env.clone ()) span (Vec::new ())
  rows  = machine.segment (body.stmts.as_slice ()) env (&Next::Finish)
  machine.fill first rows
  states = machine.states.borrow ().clone ()
  mut reported : Vec String = Vec::new ()
  mut each = states.iter ()
  loop
    Some state = each.next () else break
    mut it1 = state.fields.iter ()
    loop
      Some field = it1.next () else break
      | reported.contains (&field.name) =
        continue
      reported.push (field.name.clone ())
      | field.name == crate::suspend::REQUEST && field.ty.is_none ()                        =
        machine.refuse Code::ResumableShape ("an operation that suspends a resumable `do` takes one argument, its request, and returns the answer `resume` passes back: this one is not that shape".to_string ()) field.span ""
        continue
      | field.name == crate::suspend::REQUEST && field.ty.as_deref ().is_some_and is_borrow =
        machine.refuse Code::ContinuationCapture (format! \-> "the request of this suspension is a borrow, `{(field.ty.clone ().unwrap_or_default ())}`, and the suspended frame of a resumable `do` stores it until `resume`: a stored state cannot hold a borrow, and Voltaic never clones one, so pass an owned request") field.span "resumable"
        continue
      Some ty = &field.ty else
        machine.refuse Code::ResumableUnsolved (format! \-> "`{field.name}` is live across a bind of this resumable `do`, so the state stores it, and Lattice did not solve its type: write it, `{field.name} : T = …`") field.span (&field.name)
        continue
      | is_borrow ty = machine.refuse Code::ContinuationCapture (format! \-> "`{field.name}` is a borrow, `{ty}`, live across a bind of this resumable `do`, and a stored state cannot hold a borrow: Voltaic never clones one, so own the value, or finish with it before the bind") field.span (&field.name)
  kinds = crate::suspend::kinds (machine.suspensions.as_slice ()) span
  | kinds.len () > 1                    = machine.refuse Code::ResumableShape (format! \-> "`{f.name.text}` suspends on `{kinds[0].operation}` and on `{kinds[1].operation}`, whose requests or answers differ in type: a suspended frame has one request type and one answer type, so one resumable `do` suspends on operations of one shape") kinds[1].span (&f.name.text)
  | !machine.open.borrow ().is_empty () =
    return None
  derives  = oracle.lowering.derives ().unwrap_or_default ()
  at       = f.span
  declared = data_of (&machine.owner) (states.as_slice ()) (&element) (derives.as_slice ()) at
  step     = step_of machine (states.as_slice ()) at
  f.sig.ret := Some (TypeExpr {
    text = machine.owner.clone (),
    span = written.span,
  })
  entry = machine.transition (&machine.goto first None) span
  f.clauses[0].body := ClauseBody::Plain (Block {
    stmts = vec! \-> Stmt {
      expr = entry,
      span,
      leading = Vec::new (),
      trailing = None,
    },
    span,
  })
  waiting : Vec (String, Vec String, Block) = ((states.iter ().enumerate ().filter (\p -> p.1.awaits)).map (\p -> (format! \-> "{machine.owner}::{(variant p.0)}", (p.1.fields.iter ().map (\f -> f.name.clone ())).collect (), rebound p.1))).collect ()
  mut methods = vec! \-> Item::Fn $ step.clone ()
  | kinds.first () is Some kind = methods.push (Item::Fn $ crate::suspend::resumption (&step) (waiting.as_slice ()) (&kind.answer))
  mut mini = Program {
    items = methods,
    span = at,
    trailing = Vec::new (),
    labels = Vec::new (),
    units = Vec::new (),
  }
  _ = crate::attach::attach (&mut mini) (&[])
  mut items = vec! \-> Item::Data declared \-> Item::InlineRust (InlineRust {
    code = format! \-> "impl {machine.owner} {{\n    pub const {SHAPE}: u64 = {shape};\n}}",
    span = at,
    leading = Vec::new (),
  })
  items.append (&mut mini.items)
  | kinds.first () is Some kind = items.push (crate::suspend::pending (&machine.owner) (waiting.as_slice ()) (&rust_type (&kind.request.clone ().unwrap_or_default ())) at)
  Some items
```

`shape_of` derives a number from the function's content hash. It is stored in the
enum as a constant, so a state saved by one version of the function is not resumed by
another.

```voltaic
is_borrow : &str -> bool
is_borrow text = text.trim ().starts_with '&'

shape_of : &[DefinitionHash] -> &FnDecl -> u64
shape_of hashes f =
  | hashes.iter ().find (\h -> h.name == f.name.text) is Some own && own.hash.rsplit_once ':' is Some pair && pair.1.len () >= 16 =
    return (u64::from_str_radix (&pair.1[0..16]) 16).unwrap_or 0
  text = crate::hash::item_text $ &Item::Fn (f.clone ())
  hex  = (blake3::hash $ text.as_bytes ()).to_hex ().to_string ()
  (u64::from_str_radix (&hex[0..16]) 16).unwrap_or 0

data_of : &str -> &[State] -> &str -> &[String] -> Span -> DataDecl
data_of owner states element derives at =
  mut constructors = Vec::new ()
  mut it = states.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    fields = (pair.1.fields.iter ().map (\f -> FieldDecl {
      name = Ident {
        text = f.name.clone (),
        span = at,
      },
      ty = TypeExpr {
        text = f.ty.clone ().unwrap_or_default (),
        span = at,
      },
      visibility = Visibility::Private,
      leading = Vec::new (),
      span = at,
    })).collect ()
    constructors.push (Constructor {
      name = Ident {
        text = variant pair.0,
        span = at,
      },
      fields = ConstructorFields::Record fields,
      field_visibility = Vec::new (),
      message = None,
      from = false,
      leading = Vec::new (),
      span = at,
    })
  constructors.push (Constructor {
    name = Ident {
      text = DONE.to_string (),
      span = at,
    },
    fields = ConstructorFields::Tuple $ vec! \-> TypeExpr {
      text = element.to_string (),
      span = at,
    },
    field_visibility = vec! \-> Visibility::Private,
    message = None,
    from = false,
    leading = Vec::new (),
    span = at,
  })
  DataDecl {
    name = Ident {
      text = owner.to_string (),
      span = at,
    },
    generics = Vec::new (),
    constructors,
    derives = (derives.iter ().map (\d -> Ident {
      text = d.clone (),
      span = at,
    })).collect (),
    no_copy = false,
    is_newtype = false,
    is_union = false,
    visibility = Visibility::Public,
    span = at,
    leading = vec! \-> Trivia {
      kind = TriviaKind::Attribute,
      text = "allow(non_camel_case_types)".to_string (),
      span = at,
    },
    refinement = None,
    params = Vec::new (),
    bounds = Vec::new (),
    range = None,
  }
```

`rebound` is the body `step` runs for a state, and `silenced` blanks a function that
could not be lowered so it produces no second error.

```voltaic
pub(crate) rebound : &State -> Block
rebound state =
  mut stmts = Vec::new ()
  mut it = state.fields.iter ()
  loop
    Some field = it.next () else break
    | field.is_mut = stmts.push (Stmt {
      expr = Expr::Binding $ Box::new (Binding {
        pattern = Pattern::Binding (Ident {
          text = field.name.clone (),
          span = state.span,
        }),
        ty = None,
        value = name_at (&field.name) state.span,
        is_mut = true,
        r#otherwise = None,
        span = state.span,
      }),
      span = state.span,
      leading = Vec::new (),
      trailing = None,
    })
  stmts.extend (state.body.stmts.iter ().cloned ())
  Block {
    stmts,
    span = state.body.span,
  }

is_do : &Stmt -> bool
is_do stmt =
  | &stmt.expr is Expr::Do { .. } = true
  | _                             = false

silenced : &mut FnDecl -> ()
silenced f =
  ClauseBody::Plain block = &mut f.clauses[0].body else return ()
  Some last = block.stmts.last_mut () else return ()
  span = last.span
  last.expr := Expr::Unit {
    span,
  }
  ()

pub(crate) held_in : &[Span] -> &Expr -> bool
held_in marks (Expr::Binding b) = marks.contains (&b.span)
held_in marks (Expr::Ladder { rows, .. }) = rows.iter ().any (\r -> r.body.stmts.iter ().any (\s -> held_in marks $ &s.expr))
held_in marks (Expr::For { body, .. } or Expr::Loop { body, .. }) = body.stmts.iter ().any (\s -> held_in marks $ &s.expr)
held_in marks (Expr::If { then_block, r#otherwise, .. }) = then_block.stmts.iter ().any (\s -> held_in marks $ &s.expr) || r#otherwise.as_ref ().is_some_and (\b -> b.stmts.iter ().any (\s -> held_in marks $ &s.expr))
held_in _ _ = false

pub(crate) unsolved_collection : &str -> String
unsolved_collection name = format! \-> "`{name}` is looped over by a `for` whose body binds, so the state holds it and an index into it, and its type is not a `Vec` or an array Lattice solved: write it, `{name} : Vec T`"
```
