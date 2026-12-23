# A resumable called from a resumable

A resumable function may draw from another resumable function, and then the outer
state machine has to hold the inner one while it runs. This module marks those rows
for [`resumable_machine`](resumable_machine.vlt.md). [doc 125, Resumable Do](<../../../docs/125 - 127 - Resumable Do.md>) is the design.

A `Nested` is a resumable function that can be called this way: its name, its
constructor and the type of the value it finishes with.

```voltaic
import crate::resumable::name_at
import crate::resumable_machine::{head_of, resumable_fn}

pub(crate) const WRAP : &str = "__vlt_nested"
pub(crate) const RUNNING : &str = "__vlt_running"

@derive Debug Clone PartialEq Eq
pub(crate) data Nested
  pub(crate) name    String
  pub(crate) owner   String
  pub(crate) element String
```

`callee_of` gives the name an expression calls. `inner_of` recognises a row that was
marked, and returns the wrapped call.

```voltaic
pub(crate) slotted : &str -> &str -> &Expr -> Option Expr
slotted slot name value =
  | slot == name = Some $ value.clone ()
  | _            = None

pub(crate) callee_of : &Expr -> Option String
callee_of (Expr::Call { callee, .. }) = callee_of callee
callee_of (Expr::Ident id) = Some $ id.text.clone ()
callee_of _ = None

pub(crate) inner_of : &Stmt -> Option Expr
inner_of stmt =
  Expr::Binding b = &stmt.expr else return None
  Expr::Call {
    callee,
    args,
    ..
  } = &b.value else return None
  | callee.as_ref () is Expr::Ident id && id.text == WRAP && args.len () == 1 = Some $ args[0].clone ()
  | _                                                                         = None
```

`nested_row` marks a binding whose value calls a known resumable: the call is wrapped
in `__vlt_nested` and the binding is given the element type.

```voltaic
pub(crate) nested_row : Expr -> &[Nested] -> Expr
nested_row e known =
  mut out = e
  | &mut out is Expr::Binding b && callee_of (&b.value) is Some called && known.iter ().find (\k -> k.name == called) is Some inner =
    span = b.span
    b.ty := Some (TypeExpr {
      text = inner.element.clone (),
      span,
    })
    b.value := Expr::Call {
      callee = Box::new $ name_at WRAP span,
      args = vec! \-> b.value.clone (),
      is_dollar = false,
      span,
    }
  out
```

`resumables` lists the program's resumable functions whose written return type has one
argument.

```voltaic
pub(crate) resumables : &Program -> &[&Oracle] -> Vec Nested
resumables program found =
  mut out = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Fn f = item else continue
    Some oracle = resumable_fn f found else continue
    Some written = f.sig.ret.as_ref () else continue
    Some head = head_of $ &written.text else continue
    [element] = head.1.as_slice () else continue
    out.push (Nested {
      name = f.name.text.clone (),
      owner = oracle.constructor.clone (),
      element = element.clone (),
    })
  out
```
