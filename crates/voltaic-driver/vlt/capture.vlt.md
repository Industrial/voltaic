# What an asynchronous block captures

A `do` block lowered to an `async move` block takes ownership of every name it mentions.
[`specialise`](specialise.vlt.md) uses the three questions answered here to find the
captures that will not compile; [doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) has the lowering.

`captured_sources` lists the rows after the first whose source is a bare name that the
row before it did not bind.

```voltaic
import voltaic_ast::Span

pub(crate) captured_sources : &Block -> Vec (String, Span)
captured_sources body =
  mut found = Vec::new ()
  mut previous : Vec String = Vec::new ()
  mut at = 0
  mut it = body.stmts.iter ()
  loop
    Some stmt = it.next () else break
    at += 1
    source =
      | &stmt.expr is Expr::Await { value, .. } = value.as_ref ()
      | &stmt.expr is other                     = other
    | at > 1 && bare source is Expr::Ident id && !previous.contains (&id.text) = found.push (id.text.clone (), id.span)
    previous :=
      | &stmt.expr is Expr::Await { pattern = Some p, .. } = p.binders ()
      | _                                                  = Vec::new ()
  found

bare : &Expr -> &Expr
bare e =
  | e is Expr::Paren { inner, .. } = bare inner
  | _                              = e
```

`borrowed_in` lists the parameters of a single-clause function that are bound by name
and typed as a borrow shorter than `'static`, each with its type.

```voltaic
pub(crate) borrowed_in : &Item -> Vec (String, String)
borrowed_in item =
  mut found = Vec::new ()
  Item::Fn f = item else return found
  [clause] = f.clauses.as_slice () else return found
  mut it = f.sig.params.iter ().zip (clause.patterns.iter ())
  loop
    Some pair = it.next () else break
    | &pair.0.ty is Some written && is_short_borrow (&written.text) && pair.1 is Pattern::Binding name = found.push (name.text.clone (), written.text.clone ())
  found

is_short_borrow : &str -> bool
is_short_borrow text =
  trimmed = text.trim ()
  trimmed.starts_with '&' && !trimmed.starts_with "&'static"
```

`borrowed_captures` walks a block's rows and reports each mention of such a parameter,
with the parameter's type. A row that rebinds the name ends its tracking.
`mention_site` is the hook that records the names an expression mentions.

```voltaic
pub(crate) borrowed_captures : &Block -> &[(String, String)] -> Vec (String, Span, String)
borrowed_captures body borrowed =
  mut live : Vec (String, String) = borrowed.to_vec ()
  mut found = Vec::new ()
  mut at = 0
  mut it = body.stmts.iter ()
  loop
    Some stmt = it.next () else break
    at += 1
    | at > 1 =
      mentions = RefCell::new $ Vec::new ()
      mut row  = stmt.expr.clone ()
      crate::visit::rewrite_expr (&mut row) (Pass::Binders $ &mentions)
      named = RefCell::new $ Vec::new ()
      crate::visit::rewrite_expr (&mut row) (Pass::Mentions $ &named)
      mut it1 = named.into_inner ().into_iter ()
      loop
        Some use_of = it1.next () else break
        | live.iter ().find (\b -> b.0 == use_of.0) is Some held && !mentions.borrow ().iter ().any (\m -> m.0 == use_of.0 && m.1.0 <= use_of.1.0 && use_of.1.1 <= m.1.1) = found.push (use_of.0.clone (), use_of.1, held.1.clone ())

    | &stmt.expr is Expr::Await { pattern = Some p, .. } =
      rebound = p.binders ()
      live.retain (\b -> !rebound.contains (&b.0))
  found

pub(crate) mention_site : &mut Expr -> &RefCell (Vec (String, Span)) -> ()
mention_site e names =
  | e is Expr::Ident id = names.borrow_mut ().push (id.text.clone (), id.span)
  ()
```
