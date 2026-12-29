# Raising across calls

Two of the things Lattice infers about a function depend on the functions it calls: the
mode its receiver needs, and its effect row. A caller that passes a binder to a method
needing it unique needs it unique too, and a caller's row holds every effect of its
callees. This module runs both to a fixed point over the call graph: modes in
[doc 94 §10.6](<../../../docs/94 - 96 - Mode Inference.md#106-four-rounds-was-not-a-fixed-point-industrialvoltaic162>),
rows in [doc 93 §1.3](<../../../docs/93 - 95 - Effect Rows.md#13-propagation-up-discharge-down>).

```voltaic
import crate.declarations.Declarations
import crate.ty.Ty
```

`raise_receivers` builds the call edges once, then repeats rounds until nothing
changes or the bound runs out. Each round looks at every edge: when the callee's
receiver mode is known, the caller's mode for the binder it passed is raised to it.
The bound is twice the number of edges plus one, since a mode only rises.

```voltaic
pub(crate) raise_receivers : &mut [Inferred] -> &Program -> &Declarations -> ()
raise_receivers definitions program known =
  calls   = call_edges program known
  bound   = calls.len! * 2 + 1
  rounds  = 0
  changed = true
  loop
    | not (changed and rounds < bound) =
      break
    changed = false
    rounds += 1
    it = calls.iter!
    loop
      Some edge = it.next! else break
      | receiver_mode definitions (&edge.0) edge.1.as_deref! is Some needed and raise_in definitions (&edge.2) edge.3.as_deref! (&edge.4) needed =
        changed = true
```

`raise_rows` repeats rounds in the same way. Each round builds the table of every
definition's current row, with the `io` imports and the function's own effect
parameters, then recomputes each function's row from its clauses. A function with no
written return type also takes the row of what it tries. A function that recurses
without a witness of termination adds `Diverges`, and one with run-time contract checks
adds `Panics`. A row that grew is joined into the definition, and the loop ends when no
row grows. Termination reads `receivers`, the type of each method call's receiver, so a
method call of another type's same-named method is not taken for recursion
([#737](https://github.com/Industrial/voltaic/issues/737)). Why the bound is the number of definitions is
[doc 93 §10.10](<../../../docs/93 - 95 - Effect Rows.md#1010-the-round-bound-counted-the-wrong-thing-industrialvoltaic196>).

```voltaic
pub(crate) raise_rows : &mut [Inferred] -> &Program -> &crate.driver.Outcome -> &[crate.error_union.ErrorUnion] -> &[(voltaic_ast.Span, String)] -> ()
raise_rows definitions program outcome unions receivers =
  bound      = definitions.len! + 1
  rounds     = 0
  changed    = true
  imported   = crate.infer_row.io_imports program
  parameters = effect_parameters definitions program outcome
  unfounded  = crate.termination.witnesses_with program receivers
  loop
    | not (changed and rounds < bound) =
      break
    changed = false
    rounds += 1
    mut known = row_table definitions unions program
    known.extend (imported.iter!.cloned!)
    it = program.items.iter!
    loop
      Some item = it.next! else break
      it1 = (methods_of item).into_iter!
      loop
        Some f = it1.next! else break
        mut local = parameters_of parameters.as_slice! $ &f.name.text
        local.extend (known.iter!.cloned!)
        plain = crate.infer_row.clause_row_with f.clauses.as_slice! local.as_slice!
        reached =
          | f.sig.ret.is_none! = plain.join (&crate.infer_row.tried_row f.clauses.as_slice! local.as_slice!)
          | _                  = plain
        total =
          | crate.termination.recurses unfounded.as_slice! (&f.name.text) = reached.join (&crate.row.Row.single crate.effect.Effect.Diverges)
          | _                                                             = reached
        asserted =
          | crate.promise.checks_at_run_time f = total.join (&crate.row.Row.single crate.effect.Effect.Panics)
          | _                                  = total
        | join_into definitions (&f.name.text) $ &asserted =
          changed = true
```

`effect_parameters` gives each function-typed parameter of each function an effect
variable, numbered by its rank among those parameters, so a higher-order function's row
can name the row of the function it is passed
([doc 93 §10.15](<../../../docs/93 - 95 - Effect Rows.md#1015-leaf-5-effect-variables-analysis-only-leaf-4-moves-to-45-2026-12-07>)).

```voltaic
pub(crate) effect_parameters : &[Inferred] -> &Program -> &crate.driver.Outcome -> Vec (String, Vec (String, crate.row.Row))
effect_parameters definitions program outcome =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    it1 = (methods_of item).into_iter!
    loop
      Some f = it1.next! else break
      | definitions.iter!.find (d -> d.name == f.name.text) is Some definition =
        mut rest    = definition.judged outcome
        mut entries = Vec.new!
        mut rank    = 0
        it2 = f.sig.params.iter!.enumerate!
        loop
          Some p = it2.next! else break
          Ty::Con {
            args,
            ..
          } = rest.clone! else break
          | not rest.is_arrow! =
            break

          | args[0].is_arrow! =
            held = crate.effect_variable.EffectVariable.of_parameter (&f.name.text) p.0 rank
            entries.push ((crate.infer_mode.binder_of $ &p.1.name.text).to_string!, crate.row.Row.variable held)
            rank += 1
          rest = args[1].clone!
        | not entries.is_empty! = found.push (f.name.text.clone!, entries)
  found
```

`row_of` computes one function's row from its written signature alone: its clauses'
row, `Suspends` when it is `async`, and the failure its written return type raises.
`written_parameters` gives the function-typed parameters of a written signature their
effect variables, and gives none when any parameter's type is not written.

```voltaic
pub(crate) row_of : &str -> &voltaic_ast.Signature -> &[voltaic_ast.Clause] -> crate.row.Row
row_of name sig clauses =
  known = written_parameters name sig
  found = crate.infer_row.clause_row_with clauses known.as_slice!
  | sig.is_async =
    found = found.join (&crate.row.Row.single crate.effect.Effect.Suspends)

  | sig.ret.as_ref! is Some written and crate.infer_row.fail_of (&crate.annotation.read written) is Some raised =
    found = found.join (&crate.row.Row.single raised)
  found

pub(crate) written_parameters : &str -> &voltaic_ast.Signature -> Vec (String, crate.row.Row)
written_parameters name sig =
  found = Vec.new!
  rank  = 0
  'done
    it = sig.params.iter!.enumerate!
    loop
      Some p = it.next! else break
      Some written = p.1.ty.as_ref! else break 'done Vec.new!
      | (crate.annotation.read written).is_arrow! =
        held = crate.effect_variable.EffectVariable.of_parameter name p.0 rank
        found.push ((crate.infer_mode.binder_of $ &p.1.name.text).to_string!, crate.row.Row.variable held)
        rank += 1
    found
```

`row_scope` hands the driver the row table and the effect parameters, so the rows can
be computed again outside this loop; `parameters_of` looks up one function's
parameters.

```voltaic
pub type RowTable = Vec (String, crate::row::Row)

pub row_scope : &[Inferred] -> &[crate.error_union.ErrorUnion] -> &Program -> &crate.driver.Outcome -> (RowTable, Vec (String, RowTable))
row_scope definitions unions program outcome =
  known = row_table definitions unions program
  known.extend (crate.infer_row.io_imports program)
  (known, effect_parameters definitions program outcome)

pub parameters_of : &[(String, Vec (String, crate.row.Row))] -> &str -> Vec (String, crate.row.Row)
parameters_of parameters name = 'done
  it = parameters.iter!
  loop
    Some entry = it.next! else break
    | entry.0 == name =
      break 'done ~entry.1.clone!
  Vec.new!
```

`row_table` lists every definition's row, presenting a generated error union in place
of the failures it gathers. It is marked `MEMBERS`, and keys a member by `member_key`, so a
method call never reads a free function's row
([#737](https://github.com/Industrial/voltaic/issues/737)); `members_of` lists the spans of
the program's members. `join_into` joins a reached row into a definition's, and
says whether it grew.

```voltaic
row_table : &[Inferred] -> &[crate.error_union.ErrorUnion] -> &Program -> Vec (String, crate.row.Row)
row_table definitions unions program =
  members = members_of program
  found   = vec $ (crate.infer_row.MEMBERS.to_string!, crate.row.Row.empty!)
  it = definitions.iter!
  loop
    Some definition = it.next! else break
    shown =
      | unions.iter!.find (u -> u.function == definition.name and definition.owner.is_none!) is Some held = held.presented $ &definition.row
      | _                                                                                                 = definition.row.clone!
    key =
      | definition.owner.is_some! or members.contains (&definition.span) = crate.infer_row.member_key $ &definition.name
      | _                                                                = definition.name.clone!
    found.push (key, shown)
  found

members_of : &Program -> Vec voltaic_ast.Span
members_of program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and (f.owner.is_some! or f.member) = found.push f.span
    | item is Item.Fn _                                    = ()
    | _                                                    = found.extend ((methods_of item).iter!.map (f -> f.span))
  found

join_into : &mut [Inferred] -> &str -> &crate.row.Row -> bool
join_into definitions name reached =
  changed = false
  it = definitions.iter_mut!
  loop
    Some definition = it.next! else break
    | definition.name == name and not reached.is_subrow_of (&definition.row) =
      definition.row = definition.row.join reached
      changed = true
  changed
```

An `Edge` is one call that passes a binder as a method's receiver: the method's name,
the receiver's type when known, the caller, the caller's owning type, and the binder.
`call_edges` lists every such call in the program.

```voltaic
type Edge = (String, Option String, String, Option String, String)

call_edges : &Program -> &Declarations -> Vec Edge
call_edges program known =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    owner = owner_in item
    it1 = (methods_of item).into_iter!
    loop
      Some f = it1.next! else break
      it2 = (crate.infer_mode.reached_on $ f.clauses.as_slice!).into_iter!
      loop
        Some call = it2.next! else break
        target = receiver_type f owner.as_deref! call.1.as_slice! known
        found.push (call.0, target, f.name.text.clone!, owner.clone!, call.1[0].clone!)
  found
```

`owner_in` is the type an `instance` block is for. `receiver_type` follows a receiver
path, `self` or a written parameter then any field accesses, through the declarations
to the name of the type it ends at
([doc 94 §10.13](<../../../docs/94 - 96 - Mode Inference.md#1013-a-caller-is-raised-by-its-callees-type-not-its-name-industrialvoltaic652>)).
`written_parameter` reads a parameter's written type, and `referent` looks through
references.

```voltaic
pub(crate) owner_in : &Item -> Option String
owner_in (Item.Instance block) = Some $ block.target.head.text.clone!
owner_in _ = None

pub(crate) receiver_type : &voltaic_ast.FnDecl -> Option (&str) -> &[String] -> &Declarations -> Option String
receiver_type f owner path known =
  root = path.first!
  at =
    | root == "self" and owner is Some target = Ty.named target
    | _                                       = written_parameter f root owner
  'done
    it = path.iter!.skip 1
    loop
      Some step = it.next! else break
      Ty::Con {
        name,
        ..
      } = known.expand (&(referent $ &at)) else break 'done None
      | not known.is_field (&name) step =
        break 'done None
      declared = known.member (&name) step
      at       = declared.clone!
    | known.expand (&(referent $ &at)) is Ty.Con { name, .. } =
      | known.knows (&name) = Some name
      | _                   = None
    | _                                                       = None

written_parameter : &voltaic_ast.FnDecl -> &str -> Option (&str) -> Option Ty
written_parameter f root owner =
  p       = f.sig.params.iter!.find (p -> crate.infer_mode.binder_of (&p.name.text) == root)
  written = p.ty.as_ref!?
  read    = crate.annotation.read written
  | owner is Some target = Some $ crate.annotation.with_owner (&read) target
  | _                    = Some read

referent : &Ty -> Ty
referent t =
  | t is Ty.Con { name, args, .. } and (name == "&" or name == "&mut") and args.len! == 1 = referent $ &args[0]
  | _                                                                                     = t.clone!
```

`methods_of` lists the functions an item holds: the function itself, or the methods of
an instance or a class.

```voltaic
pub(crate) methods_of : &Item -> Vec (&voltaic_ast.FnDecl)
methods_of item =
  found = Vec.new!
  | item is Item.Fn f           = found.push f
  | item is Item.Instance block =
    it = block.members.iter!
    loop
      Some member = it.next! else break
      | member is ClassMember.Method f = found.push f
  | item is Item.Class block    =
    it = block.members.iter!
    loop
      Some member = it.next! else break
      | member is ClassMember.Method f = found.push f
  | _                           = ()
  found
```

`receiver_mode` is the receiver mode of a method: the one defined for the receiver's
type when there is one, otherwise a free function's or any method's inferred receiver.
`raise_in` raises the caller's mode for a binder to the one needed, and says whether it
changed.

```voltaic
pub(crate) receiver_mode : &[Inferred] -> &str -> Option (&str) -> Option crate.mode.Mode
receiver_mode definitions name target =
  | target is Some head =
    | definitions.iter!.find (d -> d.name == name and d.owner.as_deref! == Some head) is Some held = held.receiver!
    | _                                                                                            = (definitions.iter!.find (d -> d.name == name and d.owner.is_none! and d.inferred_receiver!.is_some!)).and_then (d -> d.inferred_receiver!)
  | _                   = (definitions.iter!.find (d -> d.name == name and d.inferred_receiver!.is_some!)).and_then (d -> d.inferred_receiver!)

raise_in : &mut [Inferred] -> &str -> Option (&str) -> &str -> crate.mode.Mode -> bool
raise_in definitions caller owner binder needed =
  changed = false
  it = definitions.iter_mut!
  loop
    Some definition = it.next! else break
    | definition.name == caller and definition.owner.as_deref! == owner =
      it1 = definition.modes.iter_mut!
      loop
        Some pair = it1.next! else break
        | pair.0 == binder and pair.1 < needed =
          pair.1 = needed
          changed = true
  changed
```
