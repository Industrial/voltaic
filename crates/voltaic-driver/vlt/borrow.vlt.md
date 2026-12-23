# Parameters that become borrows

A private function with no written signature may take a parameter by reference when
every use of the function is a full call. The signature is filled with `&T`, and each
call site then has to pass `&x`. This module decides which functions are eligible and
rewrites the sites; [doc 94, Mode Inference](<../../../docs/94 - 96 - Mode Inference.md>) describes the modes it reads.

`Counts` tallies, per candidate, how many times its name is mentioned and how many of
those are saturated calls. `Sites` holds, per function, which parameters became borrows.

```voltaic
import voltaic_ast::Span

@derive Debug PartialEq Eq
pub data Counts
  names   (Vec String)
  arities (Vec usize)
  found   (RefCell (Vec (usize, usize)))

@derive Debug PartialEq Eq
pub data Sites
  rows (Vec (String, Vec bool))
  held (RefCell (Vec String))
```

A candidate is a private top-level function with parameters and no written return type.
`eligible` returns the spans of the candidates whose mentions are all saturated calls.

```voltaic
candidates : &Program -> Vec (String, usize, Span)
candidates program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && f.owner.is_none () && f.sig.ret.is_none () && f.visibility == Visibility::Private && !f.sig.params.is_empty () && f.sig.params.iter ().all (\p -> p.ty.is_none () && (Mode::of_receiver $ &p.name.text).is_none ()) = found.push (f.name.text.clone (), f.sig.params.len (), f.span)
  found

pub(crate) eligible : &mut Program -> Vec Span
eligible program =
  named = candidates program
  zeros : Vec (usize, usize) = (named.iter ().map (\_ -> (0, 0))).collect ()
  counts = Counts {
    names = (named.iter ().map (\c -> c.0.clone ())).collect (),
    arities = (named.iter ().map (\c -> c.1)).collect (),
    found = RefCell::new zeros,
  }
  crate::visit::rewrite_program program (Pass::Tally $ &counts)
  tallies   = counts.found.into_inner ()
  mut spans = Vec::new ()
  mut it = named.iter ().zip (tallies.iter ())
  loop
    Some pair = it.next () else break
    | pair.1.0 == pair.1.1 = spans.push pair.0.2
  spans
```

The tallying hooks for [`visit`](visit.vlt.md).

```voltaic
pub(crate) tally_site : &mut Expr -> &Counts -> ()
tally_site e counts =
  tally_mention e counts
  tally_call e counts
  ()

tally_mention : &mut Expr -> &Counts -> ()
tally_mention e counts =
  | e is Expr::Ident id && counts.names.iter ().position (\n -> n == &id.text) is Some at =
    counts.found.borrow_mut ()[at].0 += 1
  ()

tally_call : &mut Expr -> &Counts -> ()
tally_call e counts =
  | e is Expr::Call { callee, args, .. } && callee.as_ref () is Expr::Ident id && counts.names.iter ().position (\n -> n == &id.text) is Some at && counts.arities[at] == args.len () =
    counts.found.borrow_mut ()[at].1 += 1
  ()
```

`owned_types` lists the program's data types that are not `Copy`, and `borrowable` says
whether a type's text is one of those or a standard owned collection. `mode_of` looks up
a binder's inferred mode.

```voltaic
pub(crate) owned_types : &Program -> Vec String
owned_types program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Data d && !d.is_union && !voltaic_emit::is_copy d = found.push (d.name.text.clone ())
  found

pub(crate) borrowable : &str -> &[String] -> bool
borrowable text owned =
  shown = text.trim ()
  | shown.contains '&' || shown.contains '(' || shown.contains "->" || shown.contains "impl" || shown.contains "dyn" || shown.contains '\'' =
    return false
  head = (shown.split '<').next ().unwrap_or ""
  head == "String" || head == "Vec" || head == "HashMap" || head == "HashSet" || head == "BTreeMap" || head == "BTreeSet" || head == "VecDeque" || head == "PathBuf" || owned.iter ().any (\n -> n == head)

pub(crate) mode_of : &[(String, Mode)] -> &str -> Mode
mode_of modes binder =
  mut it = modes.iter ()
  loop
    Some row = it.next () else break
    | row.0 == binder =
      return row.1
  Mode::Owned
```

`apply` rewrites the call sites. An argument that is already a borrow, or a name the
enclosing function itself holds by reference, is passed as it is.

```voltaic
pub(crate) apply : &mut Program -> Vec (String, Vec bool) -> ()
apply program rows =
  | rows.is_empty () =
    return ()
  sites = Sites {
    rows,
    held = RefCell::new $ Vec::new (),
  }
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    *sites.held.borrow_mut () := held_of item $ &sites.rows
    crate::visit::rewrite_item item (Pass::Borrow $ &sites)
  ()

held_of : &Item -> &[(String, Vec bool)] -> Vec String
held_of item rows =
  mut held = Vec::new ()
  | item is Item::Fn f && rows.iter ().find (\row -> row.0 == f.name.text) is Some row =
    mut it = f.sig.params.iter ().zip (row.1.iter ())
    loop
      Some pair = it.next () else break
      | *pair.1 = held.push (pair.0.name.text.clone ())
  held

is_held : &Expr -> &Sites -> bool
is_held e sites =
  | e is Expr::Ident id =
    return sites.held.borrow ().contains (&id.text)
  false

is_borrow : &Expr -> bool
is_borrow e =
  | e is Expr::Unary { op, .. } =
    return *op == UnaryOp::Ref
  false
```

Inside a function whose parameter became a borrow, a comparison against that parameter
needs a dereference. `deref_in` adds it.

```voltaic
pub(crate) deref_in : &mut FnDecl -> &[String] -> ()
deref_in f names =
  | names.is_empty () =
    return ()
  crate::visit::rewrite_fn f (Pass::Derefs names)
  ()

is_comparison : &BinaryOp -> bool
is_comparison op = *op == BinaryOp::Eq || *op == BinaryOp::Ne || *op == BinaryOp::Lt || *op == BinaryOp::Gt || *op == BinaryOp::Le || *op == BinaryOp::Ge

pub(crate) deref_site : &mut Expr -> &[String] -> ()
deref_site e names =
  | e is Expr::Binary { op, lhs, rhs, .. } && is_comparison op =
    deref_operand (lhs.as_mut ()) names
    deref_operand (rhs.as_mut ()) names
  ()

deref_operand : &mut Expr -> &[String] -> ()
deref_operand operand names =
  | operand is Expr::Ident id && names.contains (&id.text) =
    at = operand.span ()
    held = std::mem::replace operand (Expr::Unit {
      span = at,
    })
    *operand := Expr::Unary {
      op = UnaryOp::Deref,
      operand = Box::new held,
      span = at,
    }
  ()
```

`borrow_site` is the hook that adds `&` to an argument.

```voltaic
pub(crate) borrow_site : &mut Expr -> &Sites -> ()
borrow_site e sites =
  | e is Expr::Call { callee, args, .. } && callee.as_ref () is Expr::Ident id && sites.rows.iter ().find (\row -> row.0 == id.text) is Some row && row.1.len () == args.len () =
    mut it = args.iter_mut ().enumerate ()
    loop
      Some pair = it.next () else break
      | row.1[pair.0] && !is_borrow pair.1 && !is_held pair.1 sites =
        at = pair.1.span ()
        held = std::mem::replace pair.1 (Expr::Unit {
          span = at,
        })
        *pair.1 := Expr::Unary {
          op = UnaryOp::Ref,
          operand = Box::new held,
          span = at,
        }
  ()
```
