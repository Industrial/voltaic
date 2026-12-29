# Inferring a row

This module computes the effect row of a body by walking its syntax: each form contributes
the effects it performs and joins those of its parts, and a handler discharges what it
covers. A callee's row comes from a table of rows already known, so the driver can iterate
the walk over the call graph to a fixed point
([doc 93 §1.3](<../../../docs/93 - 95 - Effect Rows.md#13-propagation-up-discharge-down>),
[Leaf 2](<../../../docs/93 - 95 - Effect Rows.md#leaf-2--propagation>)).

```voltaic
import crate.ty.Ty
```

The tables the walk reads. `performs_io` asks the parser's
[standard macro table](../../voltaic-ast/vlt/std_macro.vlt.md) whether a macro prints,
which is the one list of them the compiler keeps, and `IO_PATHS` lists the paths of
`std` and `tokio` whose use performs `io`; `PANICKING` are the methods that panic.
`TRIED` and `ESCAPES` are marker entries a caller pushes into the known table to change
what the walk counts, and `NO_CALLEES` is the empty table. `MEMBERS` marks a table whose
members are keyed by `member_key`, so a method call reads only a member's row and never a
free function's of the same name
([#737](https://github.com/Industrial/voltaic/issues/737)).

```voltaic
pub performs_io : &str -> bool
performs_io name = (voltaic_ast.std_macro name).is_some_and (row -> row.io)

pub IO_PATHS : &[&str] = &["std::fs", "std::net", "std::process::Command", "std::process::Child", "std::env::args", "std::env::args_os", "std::env::current_dir", "std::env::current_exe", "std::env::home_dir", "std::env::remove_var", "std::env::set_current_dir", "std::env::set_var", "std::env::temp_dir", "std::env::var", "std::env::var_os", "std::env::vars", "std::env::vars_os", "std::io::stdin", "std::io::stdout", "std::io::stderr", "std::thread::sleep", "std::time::Instant::now", "std::time::SystemTime::now", "tokio::fs", "tokio::net", "tokio::process", "tokio::io::stdin", "tokio::io::stdout", "tokio::io::stderr", "tokio::time::sleep", "tokio::time::Instant::now"]
pub PANICKING : &[&str] = &["unwrap", "expect", "unwrap_err", "must"]
pub TRIED : &str = "?"
pub ESCAPES : &str = "!"
pub MEMBERS : &str = "."
pub NO_CALLEES : &[(String, Row)] = &[]
```

`clause_row` and `clause_row_with` join the rows of a definition's clauses, guards
included; `block_row` and `block_row_with` join a block's statements. The forms without
`_with` use the empty table.

```voltaic
pub clause_row : &[voltaic_ast.Clause] -> Row
clause_row clauses = clause_row_with clauses NO_CALLEES

pub clause_row_with : &[voltaic_ast.Clause] -> &[(String, Row)] -> Row
clause_row_with clauses known =
  found = Row.empty!
  it = clauses.iter!
  loop
    Some clause = it.next! else break
    | &clause.body is ClauseBody.Plain block  =
      found = found.join (&block_row_with block known)
      ()
    | &clause.body is ClauseBody.Guarded arms =
      it1 = arms.iter!
      loop
        Some arm = it1.next! else break
        | arm.condition.as_ref! is Some condition =
          it2 = condition.sources!.into_iter!
          loop
            Some held = it2.next! else break
            found = found.join (&expr_row_with held known)
        found = found.join (&block_row_with (&arm.body) known)
  found

pub block_row : &Block -> Row
block_row block = block_row_with block NO_CALLEES

pub block_row_with : &Block -> &[(String, Row)] -> Row
block_row_with block known =
  found = Row.empty!
  it = block.stmts.iter!
  loop
    Some stmt = it.next! else break
    found = found.join (&expr_row_with (&stmt.expr) known)
  found
```

`expr_row_with` is the walk. `?`, a `try` block, a `bind` block and `do` discharge the
fallible effects of what they cover; `await` and `async` add `async`; the printing macros
and the `io` paths add `io`; assignment adds `mut` of the root of the place assigned;
`else` applies the discharge its right side's form names, and `catch` and `??` discharge
the fallible effects. A call or method call joins the arguments' rows, whose fallible
effects are discharged where they are consumed, with the callee's row from the table, its
effect variables instantiated with the rows of the arguments passed; a panicking method
adds `panic`. A parallel comprehension adds `panic`. A `loop`, and a `for` over a source
that may not end, add `diverge`, unless the walk is asking about escapes. Every other form
joins its parts' rows.

```voltaic
pub expr_row : &Expr -> Row
expr_row e = expr_row_with e NO_CALLEES

pub expr_row_with : &Expr -> &[(String, Row)] -> Row
expr_row_with e known =
  | e is Expr.Try { inner, .. } and tried known                                                  = (tried_inner inner known).join (&expr_row_with inner known)
  | e is Expr.Try { inner, .. }                                                                  = (expr_row_with inner known).discharge_fallible!
  | e is Expr.TryBlock { body, .. }                                                              = (block_row_with body known).discharge_fallible!
  | e is Expr.Await { value, .. }                                                                = awaited $ expr_row_with value known
  | e is Expr.AsyncBlock { body, .. }                                                            = (block_row_with body known).join (&Row.single Effect.Suspends)
  | e is Expr.MacroCall { name, args, .. }                                                       =
    found = Row.empty!
    it = args.iter!
    loop
      Some a = it.next! else break
      found = found.join (&consumed (expr_row_with a known) known)
    | performs_io $ name.as_str! =
      found = found.join (&Row.single Effect.Performs)
    found
  | e is Expr.MacroVerbatim { name, .. } and performs_io name.as_str!                            = Row.single Effect.Performs
  | e is Expr.Assign { target, value, .. } and discards target                                   = expr_row_with value known
  | e is Expr.Assign { target, value, .. }                                                       =
    region = root_of target
    ((expr_row_with target known).join (&expr_row_with value known)).join (&Row.single (Effect.Mutates region))
  | e is Expr.Binary { op, lhs, rhs, .. }                                                        =
    both = (expr_row_with lhs known).join (&expr_row_with rhs known)
    | *op == BinaryOp.Else                              =
      form =
        | rhs.as_ref! is Expr.Lambda { .. } = crate.discharge.Discharge.Handler
        | _                                 = crate.discharge.Discharge.Fallback
      (form.applied (&expr_row_with lhs known)).join (&expr_row_with rhs known)
    | *op == BinaryOp.Catch or *op == BinaryOp.Coalesce = both.discharge_fallible!
    | _                                                 = both
  | e is Expr.Call { callee, args, .. }                                                          =
    found      = Row.empty!
    mut passed = Vec.new!
    it = args.iter!
    loop
      Some a = it.next! else break
      found = found.join (&consumed (expr_row_with a known) known)
      passed.push (argument_row a known)
    | callee.as_ref! is Expr.Ident name =
      found = found.join (&(called_name (&name.text) known).instantiated (&name.text) passed.as_slice!)
      | imported_io (&name.text) known or name.text == "print" =
        found = found.join (&Row.single Effect.Performs)
    | callee.as_ref! is other           =
      found = found.join (&expr_row_with other known)
    found
  | e is Expr.Dot { recv, name, args, .. }                                                       =
    found  = consumed (expr_row_with recv known) known
    passed = vec $ found.clone!
    it = args.iter!
    loop
      Some a = it.next! else break
      found = found.join (&consumed (expr_row_with a known) known)
      passed.push (argument_row a known)
    | PANICKING.contains (&name.text.as_str!) = found.join (&Row.single Effect.Panics)
    | _                                       = found.join (&(called_member (&name.text) known).instantiated (&name.text) passed.as_slice!)
  | e is Expr.Ident name                                                                         =
    mentioned = (called_name (&name.text) known).instantiated (&name.text) (&[])
    | imported_io (&name.text) known = mentioned.join (&Row.single Effect.Performs)
    | _                              = mentioned
  | e is Expr.Path { text, .. }                                                                  =
    | io_path text or imported_io text known = Row.single Effect.Performs
    | _                                      = Row.empty!
  | e is Expr.MethodRef { name, .. }                                                             =
    | PANICKING.contains (&name.text.as_str!) = Row.single Effect.Panics
    | _                                       = called_member (&name.text) known
  | e is Expr.Field { recv, .. }                                                                 = expr_row_with recv known
  | e is Expr.Index { recv, index, .. }                                                          = (expr_row_with recv known).join (&expr_row_with index known)
  | e is Expr.Paren { inner, .. } or Expr.Is { inner, .. }                                       = expr_row_with inner known
  | e is Expr.Ascribe { inner, .. } or Expr.Cast { inner, .. } or Expr.ModeAscribe { inner, .. } = expr_row_with inner known
  | e is Expr.Block { body, .. }                                                                 = block_row_with body known
  | e is Expr.UnsafeBlock { body, .. }                                                           = block_row_with body known
  | e is Expr.BindBlock { body, .. }                                                             = (block_row_with body known).discharge_fallible!
  | e is Expr.Do { body, .. }                                                                    = (do_row_with body known).discharge_fallible!
  | e is Expr.Draw { value, .. }                                                                 = expr_row_with value known
  | e is Expr.Return { value, .. }                                                               =
    | (*value).as_ref! is Some held = expr_row_with held known
    | _                             = Row.empty!
  | e is Expr.If { condition, then_block, r#otherwise, .. }                                      =
    found = (condition_row_with condition known).join (&block_row_with then_block known)
    | (*r#otherwise).as_ref! is Some other =
      found = found.join (&block_row_with other known)
    found
  | e is Expr.Break { value, .. }                                                                =
    found = escape known
    | (*value).as_ref! is Some held =
      found = found.join (&expr_row_with held known)
    found
  | e is Expr.Unary { operand, .. }                                                              = expr_row_with operand known
  | e is Expr.UserBinary { target, lhs, rhs, .. }                                                = ((expr_row_with lhs known).join (&expr_row_with rhs known)).join (&called target.as_str! known)
  | e is Expr.Over { function, place, .. }                                                       = (expr_row_with function known).join (&expr_row_with place known)
  | e is Expr.StrInterp { parts, .. }                                                            =
    found = Row.empty!
    it = parts.iter!
    loop
      Some part = it.next! else break
      reached =
        | part is StrInterpPart.Interp { expr, .. } = expr_row_with expr known
        | part is StrInterpPart.Text _              = Row.empty!
      found = found.join (&reached)
    found
  | e is Expr.Tuple { items, .. }                                                                = all_rows_with items.as_slice! known
  | e is Expr.List { items, .. }                                                                 = all_rows_with items.as_slice! known
  | e is Expr.ArrayRepeat { value, count, .. }                                                   = (expr_row_with value known).join (&expr_row_with count known)
  | e is Expr.BinaryBuild { fields, tail, .. }                                                   =
    found = Row.empty!
    it = fields.iter!
    loop
      Some field = it.next! else break
      found = found.join (&expr_row_with (&field.value) known)
    | tail is Some rest =
      found = found.join (&expr_row_with rest known)
    found
  | e is Expr.Record { fields, base, .. }                                                        =
    found = Row.empty!
    it = fields.iter!
    loop
      Some field = it.next! else break
      | field.value.as_ref! is Some held =
        found = found.join (&expr_row_with held known)
    | (*base).as_ref! is Some held =
      found = found.join (&expr_row_with held known)
    found
  | e is Expr.Comprehension { element, qualifiers, parallel, .. }                                =
    found = expr_row_with element known
    it = qualifiers.iter!
    loop
      Some qualifier = it.next! else break
      reached =
        | qualifier is Qualifier.Draw { source, .. } = expr_row_with source known
        | qualifier is Qualifier.Guard held          = expr_row_with held known
      found = found.join (&reached)
    | *parallel = found.join (&Row.single Effect.Panics)
    | _         = found
  | e is Expr.Case { scrutinee, arms, .. }                                                       =
    found = consumed (expr_row_with scrutinee known) known
    it = arms.iter!
    loop
      Some arm = it.next! else break
      | arm.r#guard.as_ref! is Some held =
        found = found.join (&condition_row_with held known)
      found = found.join (&expr_row_with (&arm.body) known)
    found
  | e is Expr.Ladder { rows, .. }                                                                =
    found = Row.empty!
    it = rows.iter!
    loop
      Some row = it.next! else break
      | row.condition.as_ref! is Some held =
        found = found.join (&condition_row_with held known)
      found = found.join (&block_row_with (&row.body) known)
    found
  | e is Expr.Binding held                                                                       =
    found = consumed (expr_row_with (&held.value) known) known
    | held.r#otherwise.as_ref! is Some other =
      found = found.join (&block_row_with other known)
    found
  | e is Expr.For { source, body, .. } and escaping known                                        = ((expr_row_with source known).join (&block_row_with body known)).without (&Effect.Diverges)
  | e is Expr.For { source, body, .. } and crate.termination.unbounded source                    = ((expr_row_with source known).join (&block_row_with body known)).join (&Row.single Effect.Diverges)
  | e is Expr.For { source, body, .. }                                                           = (expr_row_with source known).join (&block_row_with body known)
  | e is Expr.Loop { body, .. } and escaping known                                               = (block_row_with body known).without (&Effect.Diverges)
  | e is Expr.Loop { body, .. }                                                                  = (block_row_with body known).join (&Row.single Effect.Diverges)
  | e is Expr.Continue { .. }                                                                    = escape known
  | _                                                                                            = Row.empty!
```

`awaited` adds `async` to a row unless the row is only a callee's variables, which the
callee's own row decides. `call_row` is a named call's row as `expr_row_with` computes it,
and `parallel_body_row` is the row of a parallel comprehension's body, leaving out the first
source, which the parallel iterator drives.

```voltaic
pub awaited : Row -> Row
awaited reached =
  | reached.variables!.is_empty! = reached.join (&Row.single Effect.Suspends)
  | _                            = reached

pub call_row : &str -> &[Expr] -> &[(String, Row)] -> Row
call_row name args known =
  passed : Vec Row = (args.iter!.map (a -> argument_row a known)).collect!
  (called_name name known).instantiated name passed.as_slice!

pub parallel_body_row : &Expr -> &[Qualifier] -> &[(String, Row)] -> Row
parallel_body_row element qualifiers known =
  found      = expr_row_with element known
  first_seen = false
  it = qualifiers.iter!
  loop
    Some qualifier = it.next! else break
    | qualifier is Qualifier.Draw { .. } and not first_seen =
      first_seen = true
    | qualifier is Qualifier.Draw { source, .. }            =
      found = found.join (&expr_row_with source known)
    | qualifier is Qualifier.Guard held                     =
      found = found.join (&expr_row_with held known)
  found
```

`argument_row` is what passing an argument contributes to an effect variable: a lambda's
body row, since passing a lambda performs nothing until it is called. `condition_row_with`
joins a condition's operands, `all_rows_with` a list, and `do_row_with` a `do` block's
statements, each `await` in it contributing its value's row.

```voltaic
argument_row argument known =
  | argument is Expr.Lambda { body, .. } = expr_row_with body known
  | argument is Expr.Paren { inner, .. } = argument_row inner known
  | argument is other                    = expr_row_with other known

condition_row_with : &Condition -> &[(String, Row)] -> Row
condition_row_with condition known =
  found = Row.empty!
  it = condition.operands.iter!
  loop
    Some operand = it.next! else break
    reached =
      | operand is ConditionOperand.Expr held              = expr_row_with held known
      | operand is ConditionOperand.Pattern { source, .. } = consumed (expr_row_with source known) known
    found = found.join (&reached)
  found

all_rows_with : &[Expr] -> &[(String, Row)] -> Row
all_rows_with items known =
  found = Row.empty!
  it = items.iter!
  loop
    Some item = it.next! else break
    found = found.join (&expr_row_with item known)
  found

do_row_with : &Block -> &[(String, Row)] -> Row
do_row_with body known =
  found = Row.empty!
  it = body.stmts.iter!
  loop
    Some stmt = it.next! else break
    reached =
      | &stmt.expr is Expr.Await { value, .. } = expr_row_with value known
      | &stmt.expr is other                    = expr_row_with other known
    found = found.join (&reached)
  found
```

`escape_row_with` walks with the escape marker, so `break` and `continue` count as
`diverge` and a loop's own `diverge` is dropped; `escaping` and `escape` read the marker
([doc 106](<../../../docs/106 - 108 - Total Functions.md>)).

```voltaic
pub escape_row_with : &Expr -> &[(String, Row)] -> Row
escape_row_with e known =
  mut marked = known.to_vec!
  marked.push (ESCAPES.to_string!, Row.empty!)
  expr_row_with e $ marked.as_slice!

escaping : &[(String, Row)] -> bool
escaping known = known.iter!.any (k -> k.0 == ESCAPES)

escape : &[(String, Row)] -> Row
escape known =
  | escaping known = Row.single Effect.Diverges
  | _              = Row.empty!
```

`tried_row` walks with the `TRIED` marker and keeps only the fallible effects: the errors
a `?` in the clauses would propagate ([doc 105](<../../../docs/105 - 107 - Inferred Error Unions.md>)).
Under the marker `consumed` keeps an operand's fallible effects instead of discharging
them, `called` contributes nothing for a callee, and `tried_inner` walks a `?`'s operand
without the marker. Otherwise `called` looks a callee's row up in the table, dropping
`diverge` when escapes are being counted. In a table marked `MEMBERS`, `called_member`
reads a method call's callee only among the members, and `called_name` reads a call by
name among the free functions first and the members after, since a member may call
another bare; `member_key` is a member's key.

```voltaic
pub tried_row : &[voltaic_ast.Clause] -> &[(String, Row)] -> Row
tried_row clauses known =
  mut marked = known.to_vec!
  marked.push (TRIED.to_string!, Row.empty!)
  reached = clause_row_with clauses $ marked.as_slice!
  Row.from_effects $ reached.fallible!.into_iter!.cloned!.collect!

tried : &[(String, Row)] -> bool
tried known = known.iter!.any (k -> k.0 == TRIED)

tried_inner : &Expr -> &[(String, Row)] -> Row
tried_inner inner known =
  plain : Vec (String, Row) = (known.iter!.filter (k -> k.0 != TRIED)).cloned!.collect!
  expr_row_with inner $ plain.as_slice!

consumed : Row -> &[(String, Row)] -> Row
consumed reached known =
  | tried known = reached
  | _           = reached.discharge_fallible!

pub member_key : &str -> String
member_key name = format ".{name}"

called_member : &str -> &[(String, Row)] -> Row
called_member name known =
  | known.iter!.any (k -> k.0 == MEMBERS) = called (&member_key name) known
  | _                                     = called name known

called_name : &str -> &[(String, Row)] -> Row
called_name name known =
  | known.iter!.any (k -> k.0 == MEMBERS) and not known.iter!.any (k -> k.0 == name) = called (&member_key name) known
  | _                                                                                = called name known

called : &str -> &[(String, Row)] -> Row
called name known = 'done
  | tried known = Row.empty!
  | _           =
    it = known.iter!
    loop
      Some pair = it.next! else break
      | pair.0 == name and escaping known =
        break 'done ~pair.1.without (&Effect.Diverges)

      | pair.0 == name =
        break 'done ~pair.1.clone!
    Row.empty!
```

`io_path` asks whether a path is one of the `io` paths or below one, `under` is that
prefix test, and `imported_io` finds a name that an import made an alias of one.
`io_imports` lists those aliases for a program: `leaves_of` and `imported_leaves` flatten
each import, braces and renames included, into local names and full paths, by way of
`expand`, `top_level_parts`, `leaf`, `joined` and `last_segment`; `io_aliases` then names
each local spelling that reaches an `io` path.

```voltaic
pub io_path : &str -> bool
io_path text =
  bare = text.trim_start_matches "::"
  IO_PATHS.iter!.any (entry -> under bare entry)

under : &str -> &str -> bool
under text entry =
  | text.strip_prefix entry is Some rest = rest.is_empty! or rest.starts_with "::"
  | _                                    = false

imported_io : &str -> &[(String, Row)] -> bool
imported_io text known = 'done
  it = known.iter!
  loop
    Some pair = it.next! else break
    | pair.0.strip_prefix "::" is Some alias and under text alias and pair.1.holds (&Effect.Performs) =
      break 'done true
  false

pub io_imports : &Program -> Vec (String, Row)
io_imports program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl =
      it1 = (leaves_of decl).iter!
      loop
        Some named = it1.next! else break
        it2 = (io_aliases (&named.0) $ &named.1).into_iter!
        loop
          Some alias = it2.next! else break
          found.push (format "::{alias}", Row.single Effect.Performs)
  found

leaves_of : &voltaic_ast.ImportDecl -> Vec (String, String)
leaves_of decl =
  leaves = Vec.new!
  expand "" (&decl.path) $ leaves
  | decl.alias.as_ref! is Some renamed and leaves.len! == 1 =
    leaves[0].0 = renamed.text.clone!
  leaves

pub(crate) imported_leaves : &Program -> Vec (String, String)
imported_leaves program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl = found.extend (leaves_of decl)
  found

expand : &str -> &str -> &mut Vec (String, String) -> ()
expand prefix text found =
  trimmed = text.trim!
  | trimmed.split_once '{' is Some opened =
    head  = joined prefix $ opened.0.trim_end_matches "::"
    inner = (opened.1.trim_end!.strip_suffix '}').unwrap_or opened.1
    it = (top_level_parts inner).into_iter!
    loop
      Some part = it.next! else break
      expand head (&part) found
    ()
  | _                                     =
    | leaf prefix trimmed is Some named = found.push named
    ()

top_level_parts : &str -> Vec String
top_level_parts text =
  parts       = Vec.new!
  depth : i32 = 0
  current     = String.new!
  it = text.chars!
  loop
    Some c = it.next! else break
    | c == '{' =
      depth += 1

    | c == '}' =
      depth -= 1

    | c == ',' and depth == 0 =
      parts.push current.clone!
      current = String.new!
    | _                       = current.push c
  parts.push current
  parts

leaf : &str -> &str -> Option (String, String)
leaf prefix text =
  | text.is_empty! or text == "*" = None
  | _                             =
    | text.split_once " as " is Some renamed = Some (renamed.1.trim!.to_string!, joined prefix $ renamed.0.trim!)
    | _                                      =
      | text == "self" = Some (last_segment prefix, prefix.to_string!)
      | _              =
        full = joined prefix text
        Some (last_segment $ full, full)

joined : &str -> &str -> String
joined prefix text =
  | prefix.is_empty! = text.to_string!
  | _                = format "{prefix}::{text}"

last_segment : &str -> String
last_segment path = ((path.rsplit "::").next!.unwrap_or path).to_string!

io_aliases : &str -> &str -> Vec String
io_aliases local full =
  found = Vec.new!
  | io_path full =
    found.push local.to_string!
    found
  | _            =
    marker = format "{full}::"
    it = IO_PATHS.iter!
    loop
      Some entry = it.next! else break
      | entry.strip_prefix marker.as_str! is Some rest = found.push (format "{local}::{rest}")
    found
```

`root_of` names the variable at the root of an assigned place, `self` for a field of
`self`, which is the region a `mut` effect carries; `discards` tells `_ := e` from an
assignment, since a discard writes no region and `_ = e`, its spelling from #511, carries no
`mut`. `fail_of` reads the effect a written
result type implies: `Result T E` fails with `E`, and `Option T` may be absent.

```voltaic
root_of : &Expr -> String
root_of (Expr.Ident name) = name.text.clone!
root_of (Expr.Field { recv, .. }) = root_of recv
root_of (Expr.Index { recv, .. }) = root_of recv
root_of (Expr.SelfField { .. }) = "self".to_string!
root_of (Expr.Paren { inner, .. }) = root_of inner
root_of _ = "?".to_string!

discards : &Expr -> bool
discards (Expr.Ident name) = name.text == "_"
discards _ = false

pub fail_of : &Ty -> Option Effect
fail_of declared =
  | declared is Ty.Con { name, args, .. } =
    | name == "Result" and args.len! == 2 = Some $ Effect.Fails $ args[1].clone!
    | name == "Option" and args.len! == 1 = Some Effect.Absent
    | _                                   = None
  | _                                     = None

test "a pure body has a pure row"
  assert (expr_row $ &Expr.Unit span: (0, 2)).is_empty!

test "break and continue escape only where an escape is asked about"
  continued = Expr.Continue label: None span: (0, 8)
  assert $ (expr_row $ &continued).is_empty!
  assert $ (escape_row_with (&continued) NO_CALLEES).holds (&Effect.Diverges)

test "a Result return type reads as a fail effect carrying its error"
  declared = Ty.applied "Result" (vec (Ty.named "i32") (Ty.named "String"))
  assert_eq (fail_of $ &declared) (Some $ Effect.Fails $ Ty.named "String")

test "an Option return type reads as the absence effect"
  declared = Ty.applied "Option" (vec $ Ty.named "char")
  assert_eq (fail_of $ &declared) (Some Effect.Absent)

test "an ordinary type carries no effect"
  assert_eq (fail_of $ &Ty.named "u64") None
  assert_eq (fail_of $ &Ty.applied "Vec" (vec $ Ty.named "u8")) None

test "the io macros are the four printing ones"
  assert $ performs_io "println"
  assert $ not performs_io "std::println"
  assert (not performs_io "format") "format! performs no io"

test "a mention of a name with no known row contributes nothing"
  mentioned = Expr.Ident (voltaic_ast.Ident text: "announce".to_string! span: (0, 8))
  assert $ (expr_row $ &mentioned).is_empty!

test "a mention of a name with a known row carries that row to the caller"
  mentioned = Expr.Ident (voltaic_ast.Ident text: "announce".to_string! span: (0, 8))
  known     = vec ("announce".to_string!, Row.single Effect.Performs)
  assert $ (expr_row_with (&mentioned) $ known.as_slice!).holds (&Effect.Performs)

test "an unrelated name in the table is not picked up"
  mentioned = Expr.Ident (voltaic_ast.Ident text: "quiet".to_string! span: (0, 5))
  known     = vec ("announce".to_string!, Row.single Effect.Performs)
  assert (expr_row_with (&mentioned) $ known.as_slice!).is_empty!
```
