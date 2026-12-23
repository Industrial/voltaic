# Broadcast operators

An operator such as `.+` applies element by element. What it lowers to depends on its
operands' types, which only Lattice knows, so this pass runs after solving: it looks up
the shape Lattice found at each broadcast and replaces the expression with ordinary
iterator or array code.

`Found` is Lattice's answer for one site, a shape or a refusal with its help. `Plan`
pairs each site's span with its answer and collects the refusals.

```voltaic
import std::cell::RefCell

import voltaic_ast::{BinaryOp, Binding, Block, CaseArm, Expr, Ident, Param, Pattern, Program, Span, Stmt, UnaryOp}
import voltaic_diag::Code
import voltaic_lattice::{BroadcastShape, Outcome, Store}

import crate::annotate::Unresolved
import crate::visit::Pass

pub(crate) type Found = Result BroadcastShape (String, String)

@derive Debug PartialEq Eq
pub data Plan
  pub shapes  (Vec (Span, Found))
  pub refused (RefCell (Vec Unresolved))
```

`lower` builds the plan from the store and runs the `Broadcast` pass of
[`visit`](visit.vlt.md) over the program.

```voltaic
pub(crate) lower : &mut Program -> &Store -> &Outcome -> Vec Unresolved
lower program store outcome =
  plan = Plan {
    shapes = (store.broadcasts ().iter ().map (\b -> (b.span, b.shape outcome))).collect (),
    refused = RefCell::new $ Vec::new (),
  }
  crate::visit::rewrite_program program (Pass::Broadcast $ &plan)
  mut open = plan.refused.into_inner ()
  open.sort_by_key (\u -> u.span)
  open
```

`lower_site` rewrites one binary expression. A site Lattice did not reach is refused.
Otherwise the shape picks the builder: `zipped` for two collections, `arrays` for two
arrays of a known length, `scaled` for a collection and a scalar.

```voltaic
pub(crate) lower_site : &mut Expr -> &Plan -> ()
lower_site e plan =
  Expr::Binary {
    op,
    lhs,
    rhs,
    span,
  } = e else return ()
  Some base = op.broadcast_of () else return ()
  at      = *span
  spelled = op.voltaic_text ()
  left    = (**lhs).clone ()
  right   = (**rhs).clone ()
  Some found = plan.shapes.iter ().find (\s -> s.0 == at) else
    plan.refused.borrow_mut ().push (refusal at (format! \-> "Lattice did not reach this `{spelled}`, so it cannot tell its operands' types") $ "bind the broadcast to a name first, as in `scaled = xs .* 2`, and use the name: a broadcast is lowered from its operands' types, and Voltaic never guesses them".to_string ())
    return ()
  replacement =
    | &found.1 is Ok (BroadcastShape::Zip)                            = zipped base left right at
    | &found.1 is Ok (BroadcastShape::Arrays length)                  = arrays base left right length at
    | &found.1 is Ok (BroadcastShape::Scaled { length, scalar_left }) = scaled base left right (length.as_deref ()) (*scalar_left) at
    | &found.1 is Err (shown, help)                                   =
      plan.refused.borrow_mut ().push (refusal at (shown.clone ()) $ help.clone ())
      return ()
  *e := replacement
  ()

refusal : Span -> String -> String -> Unresolved
refusal span shown help = Unresolved {
  name = help,
  shown,
  span,
  code = Code::BroadcastShape,
  related = Vec::new (),
}
```

The three builders. `zipped` zips the operands' iterators, maps the base operator over
the pairs and collects. `arrays` and `scaled` build an array with `from_fn` when the
length is known.

```voltaic
zipped : BinaryOp -> Expr -> Expr -> Span -> Expr
zipped base left right at =
  check = Expr::MacroCall {
    name = "assert_eq".to_string (),
    args = vec! \-> call (var "__vlt_l" at) "len" (Vec::new ()) at \-> call (var "__vlt_r" at) "len" (Vec::new ()) at,
    span = at,
  }
  each = binop base (field (var "__vlt_p" at) "0" at) (field (var "__vlt_p" at) "1" at) at
  pairs = Expr::Binding $ Box::new (Binding {
    pattern = binder "__vlt_z" at,
    ty = None,
    value = call (call (var "__vlt_l" at) "iter" (Vec::new ()) at) "zip" (vec! \-> call (var "__vlt_r" at) "iter" (Vec::new ()) at) at,
    is_mut = false,
    r#otherwise = None,
    span = at,
  })
  chain = call (var "__vlt_z" at) "map" (vec! \-> lambda "__vlt_p" each false at) at
  matched (Expr::Tuple {
    items = vec! \-> borrowed left at \-> borrowed right at,
    span = at,
  }) (Pattern::Tuple {
    items = vec! \-> binder "__vlt_l" at \-> binder "__vlt_r" at,
    span = at,
  }) (block (vec! \-> check \-> pairs \-> chain) at) at

arrays : BinaryOp -> Expr -> Expr -> &str -> Span -> Expr
arrays base left right length at =
  each = binop base (element "__vlt_l" at) (element "__vlt_r" at) at
  matched (Expr::List {
    items = vec! \-> borrowed left at \-> borrowed right at,
    span = at,
  }) (Pattern::Slice {
    items = vec! \-> binder "__vlt_l" at \-> binder "__vlt_r" at,
    span = at,
  }) (from_fn length each at) at

scaled : BinaryOp -> Expr -> Expr -> Option (&str) -> bool -> Span -> Expr
scaled base left right length scalar_left at =
  (collection, scalar) =
    | scalar_left = (right, left)
    | _           = (left, right)
  item =
    | length.is_some () = element "__vlt_l" at
    | _                 = var "__vlt_x" at
  each =
    | scalar_left = binop base (var "__vlt_s" at) item at
    | _           = binop base item (var "__vlt_s" at) at
  body =
    | length is Some n = from_fn n each at
    | _                = call (call (var "__vlt_l" at) "iter" (Vec::new ()) at) "map" (vec! \-> lambda "__vlt_x" each true at) at
  matched (Expr::Tuple {
    items = vec! \-> borrowed collection at \-> scalar,
    span = at,
  }) (Pattern::Tuple {
    items = vec! \-> binder "__vlt_l" at \-> binder "__vlt_s" at,
    span = at,
  }) body at
```

The rest of the file builds syntax: one small constructor per node the builders need,
each taking the span the generated node reports against.

```voltaic
from_fn : &str -> Expr -> Span -> Expr
from_fn length each at = Expr::Call {
  callee = Box::new $ Expr::Path {
    text = format! \-> "std::array::from_fn::<_, {length}, _>",
    span = at,
  },
  args = vec! \-> lambda "__vlt_i" each false at,
  is_dollar = false,
  span = at,
}

element : &str -> Span -> Expr
element array at = borrowed (Expr::Index {
  recv = Box::new $ var array at,
  index = Box::new $ var "__vlt_i" at,
  span = at,
}) at

matched : Expr -> Pattern -> Expr -> Span -> Expr
matched scrutinee pattern body at =
  arm = CaseArm {
    pattern,
    ty = None,
    r#guard = None,
    body,
    span = at,
    leading = Vec::new (),
    trailing = None,
  }
  Expr::Case {
    scrutinee = Box::new scrutinee,
    arms = vec! \-> arm,
    span = at,
  }

block : Vec Expr -> Span -> Expr
block exprs at =
  stmts : Vec Stmt = (exprs.into_iter ().map (\e -> Stmt {
    expr = e,
    span = at,
    leading = Vec::new (),
    trailing = None,
  })).collect ()
  Expr::Block {
    label = None,
    body = Block {
      stmts,
      span = at,
    },
    span = at,
  }

lambda : &str -> Expr -> bool -> Span -> Expr
lambda param body is_move at =
  bound = Param {
    name = name param at,
    ty = None,
    span = at,
  }
  Expr::Lambda {
    params = vec! \-> bound,
    body = Box::new body,
    is_move,
    span = at,
  }

call : Expr -> &str -> Vec Expr -> Span -> Expr
call recv method args at = Expr::Dot {
  recv = Box::new recv,
  name = name method at,
  args,
  span = at,
}

field : Expr -> &str -> Span -> Expr
field recv member at = Expr::Field {
  recv = Box::new recv,
  name = name member at,
  span = at,
}

binop : BinaryOp -> Expr -> Expr -> Span -> Expr
binop op lhs rhs at = Expr::Binary {
  op,
  lhs = Box::new lhs,
  rhs = Box::new rhs,
  span = at,
}

borrowed : Expr -> Span -> Expr
borrowed operand at = Expr::Unary {
  op = UnaryOp::Ref,
  operand = Box::new $ grouped operand at,
  span = at,
}

grouped : Expr -> Span -> Expr
grouped operand at =
  | atomic $ &operand = operand
  | _                 = Expr::Paren {
    inner = Box::new operand,
    span = at,
  }

atomic : &Expr -> bool
atomic (Expr::Ident _ or Expr::Path { .. } or Expr::Field { .. } or Expr::Dot { .. } or Expr::Call { .. } or Expr::Index { .. } or Expr::Paren { .. } or Expr::SelfField { .. } or Expr::List { .. } or Expr::Tuple { .. } or Expr::MacroCall { .. } or Expr::Num { .. }) = true
atomic _ = false

binder : &str -> Span -> Pattern
binder text at = Pattern::Binding $ name text at

var : &str -> Span -> Expr
var text at = Expr::Ident $ name text at

name : &str -> Span -> Ident
name text at = Ident {
  text = text.to_string (),
  span = at,
}
```
