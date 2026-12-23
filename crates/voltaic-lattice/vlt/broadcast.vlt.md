# Broadcast operators

A broadcast operator applies an arithmetic operator element by element across slices,
`Vec`s, arrays and numbers. Which Rust it lowers to depends on the operands' types, so this
page records each broadcast while constraints are generated, and after the solve chooses its
shape from the resolved types or explains why it cannot
([doc 108 §2](<../../../docs/108 - 110 - Safe Data Parallelism.md#2-the-lowering>),
[§3](<../../../docs/108 - 110 - Safe Data Parallelism.md#3-admission>)).

```voltaic
import voltaic_ast::{BinaryOp, Block, Expr, Span, UnaryOp}

import crate::driver::Outcome
import crate::effect::Effect
import crate::generate::Inferred
import crate::row::Row
import crate::store::Store
import crate::ty::Ty
```

`STREAMS` names the std iterator adapters, which a broadcast refuses because their length
cannot be checked.

```voltaic
const STREAMS : &[&str] = &["Range", "RangeInclusive", "Chars", "Bytes", "Lines", "Map", "Filter", "Zip", "Chain", "Rev", "Take", "Skip", "Enumerate", "Peekable", "Cloned", "Copied"]
```

`Form` is what an operand is syntactically: a numeric literal, another broadcast, or anything
else. `of` reads it through parentheses and negation.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Form
  = Plain
  | Literal
  | Nested

pub Form::of : &Expr -> Self
Form::of e =
  | e is Expr::Paren { inner, .. }                      = Form::of inner
  | e is Expr::Unary { op = UnaryOp::Neg, operand, .. } = Form::of operand
  | e is Expr::Num { .. }                               = Form::Literal
  | e is Expr::Binary { op, .. } && op.is_broadcast ()  = Form::Nested
  | _                                                   = Form::Plain
```

A `Broadcast` is one use: its span, its operator, and each operand's type and form. `shape`
refuses a nested broadcast on either side and otherwise passes the resolved operands to
`shape_of`.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Broadcast
  pub span       Span
  pub op         BinaryOp
  pub left       Ty
  pub left_form  Form
  pub right      Ty
  pub right_form Form

  pub shape : &Self -> &Outcome -> Result BroadcastShape (String, String)
  shape outcome =
    spelled = op.voltaic_text ()
    | left_form == Form::Nested  =
      return Err $ nested spelled "left"
    | right_form == Form::Nested =
      return Err $ nested spelled "right"
    shape_of op (operand_of (&outcome.resolved (&left)) left_form) $ operand_of (&outcome.resolved (&right)) right_form
```

`Operand` classifies a resolved operand type, and `BroadcastShape` is the lowering chosen:
a zip over two sequences, which can panic on a length mismatch, an operation on two arrays
of one length, or a scalar scaled across a sequence or an array.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Operand
  = Scalar
  | Sequence
  | Array String
  | Stream String
  | Foreign String
  | Unknown

@derive Debug Clone PartialEq Eq
pub data BroadcastShape
  = Zip
  | Arrays String
  | Scaled
    length      (Option String)
    scalar_left bool

  pub panics : bool
  panics =
    | it is BroadcastShape::Zip = true
    | _                           = false
```

`operand_of` classifies a type: a literal is a scalar, and otherwise `classify` looks
through references at the type. A numeric type is a scalar, a `Vec` or slice a sequence, an
array its length, an iterator a stream, and any other settled type foreign.

```voltaic
pub operand_of : &Ty -> Form -> Operand
operand_of t form =
  | form == Form::Literal = Operand::Scalar
  | _                     = classify $ peeled t

peeled : &Ty -> &Ty
peeled t =
  | t is Ty::Con { name, args, .. } && args.len () == 1 && (name == "&" || name == "&mut") = peeled $ &args[0]
  | _                                                                                      = t

classify : &Ty -> Operand
classify t =
  | t is Ty::Con { name, args, .. } && args.is_empty () && crate::driver::NUMERIC.contains (&name.as_str ()) = Operand::Scalar
  | t is Ty::Con { name, args, .. } && args.len () == 1 && name == "Vec"                                     = Operand::Sequence
  | t is Ty::Con { name, args, .. } && args.is_empty () && name.starts_with '[' && name.ends_with ']'        = bracketed $ &name[1..name.len () - 1]
  | t is Ty::Con { name, .. } && streams name                                                                = Operand::Stream $ t.to_string ()
  | t is Ty::Con { .. } or Ty::Nil                                                                           = Operand::Foreign $ t.to_string ()
  | _                                                                                                        = Operand::Unknown

bracketed : &str -> Operand
bracketed inner =
  | inner.rfind ';' is Some at && !inner[at + 1..inner.len ()].contains ']' = Operand::Array $ inner[at + 1..inner.len ()].trim ().to_string ()
  | _                                                                       = Operand::Sequence

streams : &str -> bool
streams name =
  last = (name.rsplit "::").next ().unwrap_or name
  last.contains "Iter" || name.starts_with "impl " || STREAMS.contains (&last)
```

`shape_of` maps a pair of operands to a shape, or to a message and a hint for an unknown
type, a stream, a foreign type or two scalars, which `unknown`, `nested`, `stream`,
`foreign` and `scalars` write.

```voltaic
pub shape_of : BinaryOp -> Operand -> Operand -> Result BroadcastShape (String, String)
shape_of op left right =
  spelled = op.voltaic_text ()
  | (&left, &right) is (Operand::Unknown, _)                                      = Err $ unknown spelled "left"
  | (&left, &right) is (_, Operand::Unknown)                                      = Err $ unknown spelled "right"
  | (&left, &right) is (Operand::Stream shown, _) or (_, Operand::Stream shown)   = Err $ stream spelled shown
  | (&left, &right) is (Operand::Foreign shown, _) or (_, Operand::Foreign shown) = Err $ foreign spelled shown
  | (&left, &right) is (Operand::Scalar, Operand::Scalar)                         = Err $ scalars op
  | (&left, &right) is (Operand::Array n, Operand::Array _)                       = Ok $ BroadcastShape::Arrays $ n.clone ()
  | (&left, &right) is (Operand::Scalar, Operand::Array n)                        = Ok $ scaled (Some $ n.clone ()) true
  | (&left, &right) is (Operand::Array n, Operand::Scalar)                        = Ok $ scaled (Some $ n.clone ()) false
  | (&left, &right) is (Operand::Scalar, _)                                       = Ok $ scaled None true
  | (&left, &right) is (_, Operand::Scalar)                                       = Ok $ scaled None false
  | _                                                                             = Ok BroadcastShape::Zip

scaled : Option String -> bool -> BroadcastShape
scaled length scalar_left = BroadcastShape::Scaled {
  length,
  scalar_left,
}

unknown : &str -> &str -> (String, String)
unknown spelled side = (format! \-> "Lattice cannot tell the type of the {side} operand of `{spelled}`, and a broadcast is lowered from its operands' types", "write the type down: give the function a signature, or bind the operand with an ascription, as in `xs : &[f64]`. Voltaic never guesses a broadcast's lowering".to_string ())

nested : &str -> &str -> (String, String)
nested spelled side = (format! \-> "the {side} operand of `{spelled}` is itself a broadcast, which is an iterator whose length cannot be checked", "collect the inner broadcast into a named `Vec` first and broadcast over that, or write the whole chain with `zip` and `map`".to_string ())

stream : &str -> &str -> (String, String)
stream spelled shown = (format! \-> "`{shown}` is an iterator, whose length `{spelled}` cannot check, and a `zip` would silently drop the longer side's tail", "collect it first, or write the `zip` yourself, as in `(a.zip b).map (\\p -> p.0 * p.1)`".to_string ())

foreign : &str -> &str -> (String, String)
foreign spelled shown = (format! \-> "`{spelled}` broadcasts over slices, `Vec`s, arrays and numbers, and `{shown}` is none of them", "write the element-wise operation with `map`, or broadcast over a slice of the values".to_string ())

scalars : BinaryOp -> (String, String)
scalars op =
  spelled = op.voltaic_text ()
  base    = op.broadcast_of ().map_or "" (\b -> b.voltaic_text ())
  (format! \-> "both operands of `{spelled}` are numbers, so there is nothing to broadcast over", format! \-> "write `{base}`, as in `a {base} b`")
```

`record` stores a `Broadcast` for a binary expression and gives its result a fresh hole.
`raise_panics` adds `panic` to the row of every definition that holds a broadcast whose
shape can panic or could not be chosen.

```voltaic
pub(crate) record : &Expr -> Ty -> Ty -> &mut Store -> Ty
record e left right store =
  | e is Expr::Binary { op, lhs, rhs, span } = store.broadcast (Broadcast {
    span = *span,
    op = *op,
    left,
    left_form = Form::of lhs,
    right,
    right_form = Form::of rhs,
  })
  store.fresh_hole ()

pub(crate) raise_panics : &mut [Inferred] -> &Store -> &Outcome -> ()
raise_panics definitions store outcome =
  mut it = store.broadcasts ().iter ()
  loop
    Some b = it.next () else break
    | (b.shape outcome).is_ok_and (\s -> !s.panics ()) =
      continue
    mut each = definitions.iter_mut ()
    loop
      Some d = each.next () else break
      | d.span.0 <= b.span.0 && b.span.1 <= d.span.1 =
        d.row := d.row.join (&Row::single Effect::Panics)
  ()
```

`holds` says whether an expression contains a broadcast anywhere, and `within` does the
same for a block.

```voltaic
pub holds : &Expr -> bool
holds (Expr::Binary { op, lhs, rhs, .. }) = op.is_broadcast () || holds lhs || holds rhs
holds (Expr::Paren { inner, .. } or Expr::Is { inner, .. } or Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. } or Expr::ModeAscribe { inner, .. } or Expr::Try { inner, .. }) = holds inner
holds (Expr::Field { recv, .. }) = holds recv
holds (Expr::Unary { operand, .. }) = holds operand
holds (Expr::Lambda { body, .. }) = holds body
holds (Expr::Index { recv, index, .. }) = holds recv || holds index
holds (Expr::UserBinary { lhs, rhs, .. }) = holds lhs || holds rhs
holds (Expr::Dot { recv, args, .. }) = holds recv || args.iter ().any holds
holds (Expr::Call { callee, args, .. }) = holds callee || args.iter ().any holds
holds (Expr::Tuple { items, .. } or Expr::List { items, .. }) = items.iter ().any holds
holds (Expr::MacroCall { args, .. }) = args.iter ().any holds
holds (Expr::Return { value, .. } or Expr::Break { value, .. }) = value.as_deref ().is_some_and holds
holds (Expr::For { source, body, .. }) = holds source || within body
holds (Expr::Loop { body, .. } or Expr::UnsafeBlock { body, .. } or Expr::TryBlock { body, .. }) = within body
holds _ = false

within : &Block -> bool
within block = block.stmts.iter ().any (\s -> holds $ &s.expr)
```
