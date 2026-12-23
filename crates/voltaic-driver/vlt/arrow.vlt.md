# Arrow types Rust cannot spell

A parameter whose type is an arrow is emitted as `impl Fn(A) -> B`. Rust accepts that in
a parameter's outermost position and nowhere else, so an arrow in a return type, in a
field, nested in another type, or curried inside one parameter is refused here with a
message that says which case it is.

`arrows` collects the arrow types of every item's signatures and of every expression that
carries a type, and returns one refusal for each, in source order.

```voltaic
import voltaic_ast::Span
import voltaic_emit::{curried_arrow, voltaic_arrow}

pub(crate) arrows : &mut Program -> Vec Unresolved
arrows program =
  found = RefCell::new $ Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    item_arrows item $ &found
  crate::visit::rewrite_program program (Pass::Arrows $ &found)
  mut open : Vec Unresolved = (found.into_inner ().into_iter ().map (\w -> refusal w.0 w.1 w.2)).collect ()
  open.sort_by_key (\u -> u.span)
  open
```

`refusal` words the three cases: a curried arrow in one parameter, an arrow nested in
another type, and an arrow outside a parameter. `nested_arrow` tells the second from the
third by looking for an arrow inside brackets.

```voltaic
refusal : Span -> String -> bool -> Unresolved
refusal span text curried =
  shown =
    | curried              = format! \-> "`{text}` is a curried arrow in one parameter, and Rust has no spelling for it: `impl Fn(A) -> impl Fn(B) -> C` is not valid in that position"
    | nested_arrow $ &text = format! \-> "`{text}` has an arrow type nested inside it, and Rust has no spelling for that: only a parameter's own outermost arrow is lowered, to `impl Fn(A) -> B`"
    | _                    = format! \-> "`{text}` is an arrow type outside a parameter, and Rust has no spelling for it here: only a parameter's arrow is lowered, to `impl Fn(A) -> B`"
  Unresolved {
    name = text.clone (),
    shown,
    span,
    code = Code::ArrowPosition,
    related = Vec::new (),
  }

nested_arrow : &str -> bool
nested_arrow text =
  chars : Vec char = text.chars ().collect ()
  mut starts : Vec usize = Vec::new ()
  mut i = 0
  loop
    | !(i < chars.len ()) =
      break
    c      = chars[i]
    closes = c == ')' || c == ']' || c == '>' && !(i > 0 && chars[i - 1] == '-')
    | c == '(' || c == '<' || c == '['            = starts.push (i + 1)
    | (c == ',' || closes) && !starts.is_empty () =
      start            = starts[starts.len () - 1]
      element : String = chars[start..i].iter ().collect ()
      | voltaic_arrow $ &element =
        return true
      starts.truncate (starts.len () - 1)
      | c == ',' = starts.push (i + 1)
    | _                                           = ()
    i += 1
  false
```

`note` records a type when the emitter's `voltaic_arrow` or `curried_arrow` recognises
it. `fn_arrows` and `item_arrows` apply it to the positions of a declaration, and
`arrow_site` is the hook [`visit`](visit.vlt.md) calls for each expression.

```voltaic
note : &RefCell (Vec (Span, String, bool)) -> &TypeExpr -> ()
note found ty =
  | voltaic_arrow (&ty.text) || nested_arrow (&ty.text) = found.borrow_mut ().push (ty.span, ty.text.clone (), false)
  ()

fn_arrows : &FnDecl -> &RefCell (Vec (Span, String, bool)) -> ()
fn_arrows f found =
  mut it = f.sig.params.iter ()
  loop
    Some p = it.next () else break
    Some ty = &p.ty else continue
    | curried_arrow $ &ty.text = found.borrow_mut ().push (ty.span, ty.text.clone (), true)
    | nested_arrow $ &ty.text  = found.borrow_mut ().push (ty.span, ty.text.clone (), false)
  | &f.sig.ret is Some ret = note found ret
  ()

item_arrows : &Item -> &RefCell (Vec (Span, String, bool)) -> ()
item_arrows item found =
  | item is Item::Fn f           = fn_arrows f found
  | item is Item::Instance block =
    mut it = block.members.iter ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f = fn_arrows f found
      | _                               = ()
  | item is Item::Class c        =
    mut it = c.members.iter ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f              = fn_arrows f found
      | member is ClassMember::AssocConst { ty, .. } = note found ty
      | _                                            = ()
  | item is Item::Data d         =
    mut it = d.constructors.iter ()
    loop
      Some c = it.next () else break
      | &c.fields is ConstructorFields::Tuple types   =
        mut it1 = types.iter ()
        loop
          Some ty = it1.next () else break
          note found ty
      | &c.fields is ConstructorFields::Record fields =
        mut it1 = fields.iter ()
        loop
          Some field = it1.next () else break
          note found $ &field.ty
      | _                                             = ()
  | item is Item::Type a         = note found $ &a.ty
  | item is Item::Const c        = note found $ &c.ty
  | item is Item::Module m       =
    | &m.items is Some inner =
      mut it = inner.iter ()
      loop
        Some nested = it.next () else break
        item_arrows nested found
    ()
  | _                            = ()

pub(crate) arrow_site : &mut Expr -> &RefCell (Vec (Span, String, bool)) -> ()
arrow_site e found =
  | e is Expr::Binding b          =
    | &b.ty is Some ty = note found ty
    ()
  | e is Expr::Ascribe { ty, .. } = note found ty
  | _                             = ()
```
