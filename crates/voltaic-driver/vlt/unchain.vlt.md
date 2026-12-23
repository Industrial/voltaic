# Iterator chains as loops, for a verifier

Model checkers handle a loop far better than a chain of iterator adapters with
closures. For a verifier build, a `filter`/`map` chain that ends in `collect` is
rewritten as a `for` loop that pushes onto a vector. [`verifiable`](verifiable.vlt.md)
calls this for every function. [doc 123, Verifier Export](<../../../docs/123 - 125 - Verifier Export.md>) is the design.

A `Stage` is one adapter: `Keep` for a `filter` with its test, `Turn` for a `map` with
its value. A `Chain` is the source collection and its stages in order.

```voltaic
@!voltaic::propagate

import voltaic_ast::Span

const OUT : &str = "__vlt_out"
const ITEM : &str = "__vlt_item"

@derive Debug Clone
data Stage
  = Keep
    binder Ident
    check  Expr
  | Turn
    binder Ident
    value  Expr

@derive Debug Clone
data Chain
  source Expr
  stages (Vec Stage)
```

`unchain_fn` looks at each statement of a function's body. `replacement` rewrites a
binding typed `Vec<…>` whose value is a chain, and the tail expression of a function
that returns a `Vec`.

```voltaic
pub(crate) unchain_fn : &mut FnDecl -> ()
unchain_fn f =
  returns_vec = f.sig.ret.as_ref ().is_some_and (\ret -> ret.text.trim ().starts_with "Vec<")
  mut it = f.clauses.iter_mut ()
  loop
    Some clause = it.next () else break
    | &mut clause.body is ClauseBody::Plain block = unchain_block block returns_vec
  ()

unchain_block : &mut Block -> bool -> ()
unchain_block block returns_vec =
  old = std::mem::take $ &mut block.stmts
  count = old.len ()
  mut fresh : Vec Stmt = Vec::new ()
  mut it = old.into_iter ().enumerate ()
  loop
    Some pair = it.next () else break
    at_tail = returns_vec && pair.0 + 1 == count
    | replacement (&pair.1) at_tail is Some stmts = fresh.extend stmts
    | replacement (&pair.1) at_tail is None       = fresh.push pair.1
  block.stmts := fresh
  ()

replacement : &Stmt -> bool -> Option (Vec Stmt)
replacement stmt at_tail =
  | &stmt.expr is Expr::Binding binding =
    | !wants_vec binding =
      return None
    chain = chain_of $ &binding.value
    Some $ looped chain stmt.span $ Some binding
  | &stmt.expr is other                 =
    | !at_tail =
      return None
    chain = chain_of other
    Some $ looped chain stmt.span None

wants_vec : &Binding -> bool
wants_vec binding =
  typed = binding.ty.as_ref ().is_some_and (\ty -> ty.text.trim ().starts_with "Vec<")
  simple =
    | &binding.pattern is Pattern::Binding _ = true
    | _                                      = false
  typed && simple && binding.r#otherwise.is_none ()
```

`chain_of` recognises `source.filter(…).map(…).collect()`, working inwards from the
`collect`. Each adapter must take a lambda of one untyped parameter whose body does
not leave the function; anything else is not a chain and is left alone.

```voltaic
chain_of : &Expr -> Option Chain
chain_of expr =
  outer = method_call $ bare expr
  | outer.0 != "collect" || !(real outer.2).is_empty () =
    return None
  mut stages : Vec Stage = Vec::new ()
  mut current            = bare outer.1
  loop
    Some inner = method_call current else break
    | inner.0 != "filter" && inner.0 != "map" =
      break
    [function] = real inner.2 else return None
    Expr::Lambda {
      params,
      body,
      ..
    } = bare function else return None
    [param] = params.as_slice () else return None
    | param.ty.is_some () || leaves body =
      return None
    binder = param.name.clone ()
    | inner.0 == "filter" = stages.push (Stage::Keep {
      binder,
      check = body.as_ref ().clone (),
    })
    | _                   = stages.push (Stage::Turn {
      binder,
      value = body.as_ref ().clone (),
    })
    current := bare inner.1
  | stages.is_empty () =
    return None
  stages.reverse ()
  Some (Chain {
    source = current.clone (),
    stages,
  })

leaves : &Expr -> bool
leaves body =
  shown = format! \-> "{body | ?}"
  shown.contains "Try {{" || shown.contains "Return {{" || shown.contains "Await {{" || shown.contains "Break {{" || shown.contains "Continue {{"

bare : &Expr -> &Expr
bare expr =
  | expr is Expr::Paren { inner, .. } = bare inner
  | expr is other                     = other

real : &[Expr] -> &[Expr]
real args =
  | args is [Expr::Unit { .. }] = (args.split_at 0).0
  | args is other               = other

method_call : &Expr -> Option (&str, &Expr, &[Expr])
method_call expr =
  | expr is Expr::Dot { recv, name, args, .. } = Some (name.text.as_str (), recv.as_ref (), args.as_slice ())
  | expr is Expr::Call { callee, args, .. }    =
    Expr::MethodRef {
      name,
      ..
    } = bare callee else return None
    split = args.split_last ()?
    Some (name.text.as_str (), split.0, split.1)
  | _                                          = None
```

`looped` builds the three statements: an empty vector, the loop, and the binding or
tail that yields the vector. `stage_block` nests the stages, a `filter` as a guard
around what follows and a `map` as a binding, with the push innermost.

```voltaic
looped : Chain -> Span -> Option (&Binding) -> Vec Stmt
looped chain at binding =
  body = stage_block (&chain.stages) 0 (named ITEM at) at
  opening = stmt (Expr::Binding $ Box::new (Binding {
    pattern = Pattern::Binding $ ident OUT at,
    ty = None,
    value = call (path "Vec::new" at) (Expr::Unit {
      span = at,
    }) at,
    is_mut = true,
    r#otherwise = None,
    span = at,
  })) at
  walk = stmt (Expr::For {
    binder = ident ITEM at,
    source = Box::new chain.source,
    body,
    label = None,
    cursor = None,
    into_iter = false,
    span = at,
  }) at
  closing =
    | binding is Some held = stmt (Expr::Binding $ Box::new (Binding {
      pattern = held.pattern.clone (),
      ty = held.ty.clone (),
      value = named OUT at,
      is_mut = held.is_mut,
      r#otherwise = None,
      span = at,
    })) at
    | binding is None      = stmt (named OUT at) at
  vec! \-> opening \-> walk \-> closing

stage_block : &[Stage] -> usize -> Expr -> Span -> Block
stage_block stages index current at =
  | stages.get index is None                                 =
    pushed = Expr::Dot {
      recv = Box::new $ named OUT at,
      name = ident "push" at,
      args = vec! \-> current,
      span = at,
    }
    block (vec! \-> stmt pushed at) at
  | stages.get index is Some (Stage::Keep { binder, check }) =
    borrowed = Expr::Unary {
      op = UnaryOp::Ref,
      operand = Box::new $ current.clone (),
      span = at,
    }
    inner = stage_block stages (index + 1) current at
    guarded = Expr::If {
      condition = Condition::plain $ check.clone (),
      then_block = inner,
      r#otherwise = None,
      span = at,
    }
    block (vec! \-> stmt (bound binder borrowed at) at \-> stmt guarded at) at
  | stages.get index is Some (Stage::Turn { binder, value }) =
    step = format! \-> "__vlt_step_{index}"
    inner = stage_block stages (index + 1) (named (&step) at) at
    mut stmts : Vec Stmt = vec! \-> stmt (bound binder current at) at \-> stmt (bound (&ident (&step) at) (value.clone ()) at) at
    stmts.extend inner.stmts
    block stmts at
```

Syntax builders.

```voltaic
bound : &Ident -> Expr -> Span -> Expr
bound binder value at = Expr::Binding $ Box::new (Binding {
  pattern = Pattern::Binding $ binder.clone (),
  ty = None,
  value,
  is_mut = false,
  r#otherwise = None,
  span = at,
})

block : Vec Stmt -> Span -> Block
block stmts at = Block {
  stmts,
  span = at,
}

stmt : Expr -> Span -> Stmt
stmt expr at = Stmt {
  expr,
  span = at,
  leading = Vec::new (),
  trailing = None,
}

ident : &str -> Span -> Ident
ident text at = Ident {
  text = text.to_string (),
  span = at,
}

named : &str -> Span -> Expr
named text at = Expr::Ident $ ident text at

path : &str -> Span -> Expr
path text at = Expr::Path {
  text = text.to_string (),
  span = at,
}

call : Expr -> Expr -> Span -> Expr
call callee argument at = Expr::Call {
  callee = Box::new callee,
  args = vec! \-> argument,
  is_dollar = false,
  span = at,
}
```
