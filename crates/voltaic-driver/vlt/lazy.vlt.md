# `@lazy` bindings

A binding marked `@lazy` is computed on first use. At module scope the emitter prints a
`static` in a `LazyLock`, and inside a function a `LazyCell`. This module checks where
the mark is placed and tells the emitter and the sidecar which bindings carry it.
[doc 116, Opt-in Laziness](<../../../docs/116 - 118 - Opt-in Laziness.md>) is the design.

`Laziness` is the result: the refusals, the names of the lazy statics and the spans of
the lazy locals.

```voltaic
import std::path::{Path, PathBuf}

import voltaic_ast::{Block, ClassMember, ClauseBody, Expr, FnDecl, Item, Pattern, Program, Span, Stmt}
import voltaic_diag::Code
import voltaic_lexer::{Trivia, TriviaKind}

import crate::annotate::Unresolved

const PLACEMENT_HELP : &str = "`@lazy` marks a binding whose value is computed once, on its first use: a parameterless module-scope binding, which becomes a `static` holding a `std::sync::LazyLock`, or a local `name = e`, which becomes a `std::cell::LazyCell` (#137, doc 116)."
const MODULE_HELP : &str = "a module-scope `@lazy` binding becomes `static name: LazyLock<T> = LazyLock::new(|| e)`, so it takes no parameters, has one equation and a signature naming `T`, and is not generic, `const`, `async`, `unsafe` or `extern` (#137, doc 116)."
const LOCAL_HELP : &str = "a local `@lazy` binding becomes `let x = LazyCell::new(move || e)`, so it binds one name, is not `mut` and has no `else` fallback (#137, doc 116)."

@derive Debug Clone Default
pub data Laziness
  pub refused (Vec Unresolved)
  pub statics (Vec String)
  pub locals  (Vec Span)
```

`laziness` walks the whole program; `check` is its refusals alone.

```voltaic
pub(crate) check : &Program -> Vec Unresolved
check program = (laziness program).refused

pub laziness : &Program -> Laziness
laziness program =
  mut found = Laziness::default ()
  items (&mut found) $ program.items.as_slice ()
  found
```

`marked` finds the mark among an item's leading trivia.

```voltaic
marked : &[Trivia] -> Option Span
marked leading = (leading.iter ().find (\t -> t.is_lazy ())).map (\t -> t.span)

refusal : Code -> Span -> &str -> &str -> Unresolved
refusal code span shown help = Unresolved {
  name = help.to_string (),
  shown = shown.to_string (),
  span,
  code,
  related = Vec::new (),
}
```

`items` visits each item. `module_binding` accepts a marked binding at module scope
when it has no parameters and a written type, and refuses the mark anywhere else it
cannot be honoured. `fn_body`, `block`, `stmt` and `expr` look for marked locals, and
`local` checks one: it binds a single name, is not `mut` and has no fallback.

```voltaic
items : &mut Laziness -> &[Item] -> ()
items found list =
  mut it = list.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Module m       = items found $ m.items.as_deref ().unwrap_or_default ()
    | item is Item::Fn f           =
      | marked (&f.leading) is Some at = module_binding found f at
      fn_body found f
    | item is Item::Instance block =
      mut each = block.members.iter ()
      loop
        Some member = each.next () else break
        | member is ClassMember::Method f =
          | marked (&f.leading) is Some at = found.refused.push (refusal Code::LazyPlacement at "`@lazy` is on an instance member, which is not a binding" PLACEMENT_HELP)
          fn_body found f
    | item is Item::Test t         = block found $ &t.body
    | _                            =
      | marked (voltaic_ast::leading item) is Some at = found.refused.push (refusal Code::LazyPlacement at "`@lazy` is on a declaration that is not a binding" PLACEMENT_HELP)
  ()

module_binding : &mut Laziness -> &FnDecl -> Span -> ()
module_binding found f at =
  sig = &f.sig
  why =
    | !sig.params.is_empty ()                                             = Some "a `@lazy` binding takes no parameters"
    | f.clauses.len () != 1                                               = Some "a `@lazy` binding has exactly one equation"
    | sig.ret.is_none ()                                                  = Some "a module-scope `@lazy` binding needs a signature naming its type"
    | !sig.generics.is_empty () || sig.r#given.is_some ()                 = Some "a `@lazy` binding is a single value, so it cannot be generic"
    | sig.is_const || sig.is_async || sig.is_unsafe || sig.abi.is_some () = Some "a `@lazy` binding is not `const`, `async`, `unsafe` or `extern`"
    | _                                                                   = None
  | why is Some shown = found.refused.push (refusal Code::LazyShape at shown MODULE_HELP)
  | why is None       = found.statics.push (f.name.text.clone ())
  ()

fn_body : &mut Laziness -> &FnDecl -> ()
fn_body found f =
  mut it = f.clauses.iter ()
  loop
    Some clause = it.next () else break
    mut wheres = clause.wheres.iter ()
    loop
      Some s = wheres.next () else break
      stmt found s
    | &clause.body is ClauseBody::Plain b      = block found b
    | &clause.body is ClauseBody::Guarded rows =
      mut each = rows.iter ()
      loop
        Some row = each.next () else break
        block found $ &row.body
  ()

block : &mut Laziness -> &Block -> ()
block found b =
  mut it = b.stmts.iter ()
  loop
    Some s = it.next () else break
    stmt found s
  ()

stmt : &mut Laziness -> &Stmt -> ()
stmt found s =
  | marked (&s.leading) is Some at = local found s at
  expr found $ &s.expr
  ()

local : &mut Laziness -> &Stmt -> Span -> ()
local found s at =
  Expr::Binding b = &s.expr else
    found.refused.push (refusal Code::LazyPlacement at "`@lazy` is on a statement that is not a binding" PLACEMENT_HELP)
    return ()
  named =
    | &b.pattern is Pattern::Binding _ = true
    | _                                = false
  why =
    | !named                   = Some "a `@lazy` binding binds one name, not a pattern"
    | b.is_mut                 = Some "a `@lazy` binding is not `mut`: its value is computed once and then read"
    | b.r#otherwise.is_some () = Some "a `@lazy` binding has no `else` fallback, because nothing is matched until its first use"
    | _                        = None
  | why is Some shown                                   = found.refused.push (refusal Code::LazyShape at shown LOCAL_HELP)
  | (why, &b.pattern) is (None, Pattern::Binding named) = found.locals.push named.span
  ()

expr : &mut Laziness -> &Expr -> ()
expr found e =
  | e is Expr::Item { item, .. }   = items found $ std::slice::from_ref $ item.as_ref ()
  | e is Expr::Block { body, .. }  = block found body
  | e is Expr::Ladder { rows, .. } =
    mut each = rows.iter ()
    loop
      Some row = each.next () else break
      block found $ &row.body
  | e is Expr::Case { arms, .. }   =
    mut each = arms.iter ()
    loop
      Some arm = each.next () else break
      expr found $ &arm.body
  | e is Expr::Lambda { body, .. } = expr found body
  | _                              =
    mut each = e.statement_blocks ().into_iter ()
    loop
      Some inner = each.next () else break
      block found inner
  ()
```

A lazy static is read through a dereference, so a file that imports one has to know.
`mark_imports` reads the sidecars of the files a program imports from and marks each
imported name that a sidecar lists as lazy.

```voltaic
pub(crate) mark_imports : &mut Program -> &Path -> ()
mark_imports program from =
  imports = crate::dependency::imported_paths program
  | imports.is_empty () =
    return ()
  root = crate::resolve::workspace_above from
  mut marks : Vec String = Vec::new ()
  mut it = imports.iter ()
  loop
    Some pair = it.next () else break
    head = (pair.0.split "::").next ().unwrap_or ""
    last = (pair.0.rsplit "::").next ().unwrap_or ""
    mut paths : Vec PathBuf = Vec::new ()
    | head == "crate"                                                                =
      | crate::resolve::vlt_above from is Some dir = crate::resolve::gather (&dir) $ &mut paths
    | root.as_ref () is Some top && crate::resolve::crate_of (&pair.0) is Some named = paths := crate::resolve::sidecars_of top $ named.as_str ()
    mut lazy  = false
    mut plain = false
    mut each = paths.iter ()
    loop
      Some path = each.next () else break
      Ok text = std::fs::read_to_string path else continue
      published = voltaic_lattice::read_sidecar $ &text
      | published.lazies.iter ().any (\n -> n == last) = lazy := true
      | (published.find last).is_some ()               = plain := true
    | lazy && !plain = marks.push $ pair.1.clone ()
  | marks.is_empty () =
    return ()
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    | item is Item::Import _ =
      leading = crate::lowering::leading_mut item
      mut each = marks.iter ()
      loop
        Some local = each.next () else break
        leading.push (Trivia {
          kind = TriviaKind::Attribute,
          text = format! \-> "lazy {local}",
          span = (0, 0),
        })
      break
  ()
```
