# The analysis pipeline

Everything between a parsed program and the emitter happens here, in one function.
`analyse_with` runs each rewriting pass and each check in a fixed order, asks
`voltaic-lattice` for the types and modes it inferred, writes those into the signatures
the source left out, and returns what could not be settled. The emitter then prints a
program that states every type; [doc 92, The Lattice Crate](<../../../docs/92 - 94 - The Lattice Crate.md>) describes the inference and [doc 94, Mode Inference](<../../../docs/94 - 96 - Mode Inference.md>) the modes.

`Filled` is one inferred signature waiting to be written down.

```voltaic
import voltaic_ast.Span
import voltaic_lattice.{Mode, Outcome, Store, Ty}

data Filled
  name  String
  ty    Ty
  span  voltaic_ast.Span
  modes (Vec (String, Mode))
```

An `Unresolved` is one refusal from any pass: the name it is about, the text to show, a
span, a diagnostic code and related spans. Every pass in this crate reports in this type,
and `refusals` at the end of this file turns a list of them into diagnostics.

An `Analysis` is the result: the refusals in `open`, the spans that resolved to method
calls, and the instances read as lowering oracles.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Unresolved
  pub name    String
  pub shown   String
  pub span    voltaic_ast.Span
  pub code    Code
  pub related (Vec (Span, String))

@derive Debug Clone
pub data Analysis
  pub open      (Vec Unresolved)
  pub methods   (Vec Span)
  pub instances (Vec crate.lowering.Oracle)
```

`annotate`, `analyse` and `analyse_at` are `analyse_with` with defaults: no directory to
resolve imports from, and refinement checking on.

```voltaic
pub annotate : &mut Program -> Vec Unresolved
annotate program = (analyse_at program $ Path.new "").open

pub analyse : &mut Program -> Analysis
analyse program = analyse_at program $ Path.new ""

pub analyse_at : &mut Program -> &Path -> Analysis
analyse_at program from = analyse_with program from true
```

`analyse_with` settles the units a file imports before the analysis and leaves the program
only its own dimensions after it ([`units`](units.vlt.md)), so every path that analyses a
file also emits it with the arithmetic of imported units declared once, in their own file.

```voltaic
pub analyse_with : &mut Program -> &Path -> bool -> Analysis
analyse_with program from refining =
  settled = crate.units.settle_units program from
  | not settled.1.is_empty! = Analysis open: settled.1 methods: Vec.new! instances: Vec.new!
  | _                       =
    analysis = analyse_in program from refining
    crate.units.strip_units program $ &settled.0
    analysis
```

The order `analyse_with` works in:

0. [`dotted`](dotted.vlt.md) reads each dotted chain whose head is a module or a type as
   the path it spells; a head it cannot read ends the run.
1. [`provide`](provide.vlt.md) expands type providers; a failure there ends the run.
2. [`open_record`](open_record.vlt.md) opens record parameters,
   [`publish`](publish.vlt.md) injects imported templates, [`scope`](scope.vlt.md)'s
   `reassign` turns each inner-scope `=` over an outer name into the assignment #511 reads it
   as (a pattern that would both assign and bind is `VLT0303`), and `settle` (below) moves
   members into their instance blocks.
3. [`fold`](fold.vlt.md) folds `$` applications by arity,
   [`macro_names`](macro_names.vlt.md) decides which called names are macros, and
   [`resumable_machine`](resumable_machine.vlt.md) prepares resumable functions.
4. Lattice walks the program against the signatures of its dependencies
   ([`dependency`](dependency.vlt.md)) and of the crates upstream of it
   ([`resolve`](resolve.vlt.md)), and solves. It solves a second time when the first
   outcome names types declared elsewhere in the crate.
5. The passes that need the outcome run: open records are closed, error unions united,
   the arguments a callee's parameter type borrows written `&` or `&mut` (#514) and the
   bindings a use mutates made `mut` (#518), both in [`borrow`](borrow.vlt.md), and the
   closures that escape made `move` (#519, [`capture`](capture.vlt.md)), then `parallel`, `conversion`, the oracles of [`lowering`](lowering.vlt.md),
   `resumable_machine`, `typed_hole`, [`specialise`](specialise.vlt.md), `wrapped`,
   `parameter`, `colourless`, `arrow` and both halves of
   [`discharge`](discharge.vlt.md).
6. Contracts are proved by [`refine`](refine.vlt.md) when `refining` is set, and what is
   left becomes runtime assertions ([`assertion`](assertion.vlt.md)).
7. Instances that were only oracles are erased, and `broadcast`, `ranged`, `linear`,
   `via`, `lazy`, `const_eval` and `python` run.
8. Each function with no written return type, or with a hole in its signature, is filled
   from its inferred type by `fill`. One that cannot be filled is a refusal.
9. [`borrow`](borrow.vlt.md) rewrites the call sites of parameters that became borrows,
   and [`effect`](effect.vlt.md) threads capabilities.

```voltaic
analyse_in : &mut Program -> &Path -> bool -> Analysis
analyse_in program from refining =
  outdated = crate.interface.interface_refusals program from
  | not outdated.is_empty! = Analysis open: outdated methods: Vec.new! instances: Vec.new!
  | _                      =
    dotted = crate.dotted.resolve_dotted program from
    | not dotted.is_empty! = Analysis open: dotted methods: Vec.new! instances: Vec.new!
    | _                    =
      provided = crate.provide.provide program from
      | not provided.is_empty! = Analysis open: provided methods: Vec.new! instances: Vec.new!
      | _                      =
        records    = crate.open_record.open program
        injected   = crate.publish.inject program from
        reassigned = crate.scope.reassign program
        unmet      = settle program from
        imported   = crate.fold.imported_arities program from
        crate.fold.fold_dollars_with program $ imported.as_slice!
        crate.fold.call_bare_nullaries program $ imported.as_slice!
        macros = crate.macro_names.recognise_macros_at program from
        crate.awaited.infer_async program
        crate.lazy.mark_imports program from
        crate.typestate.mark_markers program from
        prepared      = crate.resumable_machine.prepare program
        mut found     = voltaic_lattice.walk_with program (&crate.dependency.dependency_signatures program from)
        mut published = crate.resolve.upstream program from
        published.implements = found.known.implements.clone!
        it = published.members.iter!
        loop
          Some m = it.next! else break
          found.known.members.push m.clone!
        it = published.types.iter!
        loop
          Some t = it.next! else break
          found.known.types.push t.clone!
        found.known.fallible.extend published.fallible.clone!
        first   = voltaic_lattice.solve_with (&found.store) (&found.known)
        foreign = crate.resolve.declared_elsewhere program from (&first) (&mut found.known)
        outcome =
          | not foreign = first
          | _           = voltaic_lattice.solve_with (&found.store) (&found.known)
        refilled = crate.sibling.refilled program from (&published) (found, outcome)
        found    = refilled.0
        outcome  = refilled.1
        | crate.discharge.opted_in program =
          again   = propagated_walk program from (&found.known) $ &published
          found   = again.0
          outcome = again.1
          published.implements = found.known.implements.clone!
        capabilities = voltaic_lattice.capabilities program (&found.store) (&outcome)
        mut reached  = crate.open_record.close program records.0.as_slice! (&found.store) (&outcome) (&found.known)
        reached.extend (crate.open_record.close_imported program from (&found.store) (&outcome) (&found.known))
        crate.unite.fallible_unions found.unions.as_slice! (&mut found.known)
        crate.unite.unite program found.unions.as_slice!
        methods     = method_spans (&found.store) (&outcome) (&found.known) $ found.definitions.as_slice!
        asked       = voltaic_lattice.Query report: found.clone! outcome: outcome.clone!
        lent        = crate.borrow.borrow_arguments program from (&asked)
        mut mutable = crate.borrow.mutable_bindings program from (&asked) lent.as_slice!
        mutable.extend (crate.mutable.lent_handlers (&capabilities) (&asked))
        crate.borrow.make_mutable program mutable
        crate.borrow.make_moving program $ crate.capture.moving_closures program (&asked)
        filled = Vec.new!
        it = found.definitions.iter!
        loop
          Some definition = it.next! else break
          | definition.written.is_none! = filled.push (Filled
            name: definition.name.clone!
            ty: definition.judged (&outcome)
            span: definition.span
            modes: definition.modes.clone!)
        open = crate.lowering.kind_refusals program
        open.extend macros
        open.extend records.1
        open.extend reached
        open.extend injected
        open.extend reassigned
        open.extend unmet
        open.extend (pinned_below program $ found.definitions.as_slice!)
        open.extend (crate.parallel.check program (&found) (&outcome))
        open.extend (crate.conversion.check program (&found.store) (&outcome) (&found.known))
        read = crate.lowering.oracles program
        open.extend read.1
        instances = read.0
        open.extend (crate.resumable_machine.lower program (&found.store) (&outcome) instances.as_slice! (&prepared))
        open.extend (crate.suspend.double_resumes program prepared.resumes.as_slice!)
        open.extend (crate.typed_hole.refusals program (&found.store) (&outcome))
        open.extend (crate.specialise.specialise program (&found.store) (&outcome) (&published) instances.as_slice!)
        open.extend (crate.wrapped.specialise_data program (&found.store) (&outcome))
        open.extend (crate.parameter.thread program instances.as_slice!)
        open.extend (crate.colourless.split program found.definitions.as_slice!)
        open.extend (crate.arrow.arrows program)
        open.extend (crate.discharge.propagate program (&found.known))
        open.extend (crate.discharge.discharge program (&found.known) (&found.store) (&outcome))
        assertions =
          | refining =
            upstream = crate.resolve.upstream_ensures program from
            planned  = crate.refine.refine_planned program (&voltaic_lattice.Solver.discover!) found.definitions.as_slice! upstream.as_slice!
            open.extend planned.0
            planned.1
          | _        = crate.assertion.everything program
        crate.assertion.assert_contracts program (&assertions)
        crate.lowering.erase program
        open.extend (crate.broadcast.lower program (&found.store) (&outcome))
        open.extend (crate.ranged.lower program (&found.store) (&outcome))
        open.extend (crate.linear.check program)
        open.extend (crate.via.check program)
        open.extend (crate.lazy.check program)
        crate.const_eval.infer_const_fns program $ found.definitions.as_slice!
        open.extend (crate.const_eval.lower program found.definitions.as_slice!)
        open.extend (crate.python.export program from found.definitions.as_slice! (&outcome))
        | filled.is_empty! =
          open.extend (crate.effect.thread program (&capabilities))
          Analysis open: open methods: methods instances: instances
        | _                =
          borrowing = crate.borrow.eligible program
          owned_types = crate.borrow.owned_types program
          sites : Vec (String, Vec bool) = Vec.new!
          it2 = program.items.iter_mut!
          loop
            Some item = it2.next! else break
            it1 = (methods_of item).into_iter!
            loop
              Some f = it1.next! else break
              holed = voltaic_lattice.holed_signature $ &f.sig
              refused =
                | holed = Code.HoleUnsolved
                | _     = Code.SignatureNotInferred
              | f.sig.ret.is_none! or holed or f.member and f.sig.params.iter!.any (p -> p.ty.is_none! and p.span.0 == p.span.1) =
                | written_for (&f.name.text) f.span filled.as_slice! is Some whole =
                  inferred_modes = modes_for (&f.name.text) f.span $ filled.as_slice!
                  | not fill f (&whole) (&inferred_modes) (&borrowing) (&owned_types) sites = open.push (Unresolved
                    name: f.name.text.clone!
                    shown: whole.to_string!
                    span: f.span
                    code: refused
                    related: Vec.new!)
                | _                                                                = open.push (Unresolved
                  name: f.name.text.clone!
                  shown: "?".to_string!
                  span: f.span
                  code: refused
                  related: Vec.new!)
          crate.borrow.apply program sites
          open.extend (crate.effect.thread program (&capabilities))
          Analysis open: open methods: methods instances: instances
```

`refinable` takes a program as far as `analyse_in` has taken it when the refinement pass
runs: dotted chains read as paths, members settled, `$` folded, macros recognised and the
arguments a callee borrows written `&`. [`refine_in`](refine.vlt.md) runs it on a copy, so
a 4.0 spelling (`Port.parse`, `Box.new`, `top s` for `top (&s)`) is proved exactly as the
build proves it (#794). What these steps refuse is the build's to report, so it is dropped.

```voltaic
pub(crate) refinable : &mut Program -> &Path -> ()
refinable program from =
  _        = crate.dotted.resolve_dotted program from
  _        = crate.open_record.open program
  _        = crate.publish.inject program from
  _        = crate.scope.reassign program
  _        = settle program from
  imported = crate.fold.imported_arities program from
  crate.fold.fold_dollars_with program $ imported.as_slice!
  crate.fold.call_bare_nullaries program $ imported.as_slice!
  _ = crate.macro_names.recognise_macros_at program from
  crate.awaited.infer_async program
  found     = voltaic_lattice.walk_with program (&crate.dependency.dependency_signatures program from)
  published = crate.resolve.upstream program from
  first     = voltaic_lattice.solve_with (&found.store) (&found.known)
  walked =
    | crate.discharge.opted_in program = propagated_walk program from (&found.known) $ &published
    | _                                = (found, first)
  asked = voltaic_lattice.Query report: walked.0 outcome: walked.1
  _     = crate.borrow.borrow_arguments program from (&asked)
```

`rewalked` walks and solves a program a second time, in every file that propagates errors,
which since #513 is every file: by then `propagate` has written the `?` each
fallible call gets, so Lattice reads every propagated call as its payload and its failure
as the function's, which is what gives an unsigned function its inferred error union
([doc 140 §7.2](<../../../docs/140 - 141 - What Is Implicit.md#72-the-lowering>), doc 105
§6), and it is the walk in which the prelude's constructors are typed, which a binding's
mode needs in a file whose functions are all signed as much as in one with an unsigned one. It walks a copy without the attribute, since the `?` are now written.

`propagated_walk` is that second walk as `analyse_with` takes it. In a file with an unsigned
free function `propagate` writes its `?` into the program itself, since the inferred union
depends on them; in any other file it writes them into a copy, and the program keeps its
calls bare until the propagation after specialisation, which sees a generic callee's
specialised parameters (a `Result` passed to `both` keeps its value there) where this one
would see only `m a`.

```voltaic
pub(crate) propagated_walk : &mut Program -> &Path -> &voltaic_lattice.Declarations -> &voltaic_lattice.Declarations -> (voltaic_lattice.Report, Outcome)
propagated_walk program from known published =
  | crate.discharge.unsigned_free program =
    _ = crate.discharge.propagate program known
    rewalked program from published
  | _                                     =
    copy = program.clone!
    _    = crate.discharge.propagate (&mut copy) known
    rewalked (&copy) from published

pub(crate) rewalked : &Program -> &Path -> &voltaic_lattice.Declarations -> (voltaic_lattice.Report, Outcome)
rewalked program from published =
  copy      = crate.discharge.unarmed program
  mut found = voltaic_lattice.walk_with (&copy) (&crate.dependency.dependency_signatures (&copy) from)
  found.known.members.extend (published.members.iter!.cloned!)
  found.known.types.extend (published.types.iter!.cloned!)
  found.known.fallible.extend (published.fallible.iter!.cloned!)
  first   = voltaic_lattice.solve_with (&found.store) (&found.known)
  foreign = crate.resolve.declared_elsewhere (&copy) from (&first) (&mut found.known)
  | not foreign = crate.sibling.refilled (&copy) from published (found, first)
  | _           =
    outcome = voltaic_lattice.solve_with (&found.store) (&found.known)
    crate.sibling.refilled (&copy) from published (found, outcome)
```

`sidecar_report` is the report a sidecar is rendered from. In a file with an unsigned free
function, where an inferred error union can arise, it is `rewalked`'s, over a copy whose `?` `propagate` has written, as `analyse_with`
does, with nothing from upstream added, since a sidecar lists only the file's own: since every file propagates errors, the first walk leaves the prelude's constructors
untyped, and a function whose body is `Some x` would publish no type for it, which #585 fixed
([doc 140 §7.2](<../../../docs/140 - 141 - What Is Implicit.md#72-the-lowering>)).
The walk reads a copy that `infer_async` has marked, as the build's does, so a function or
member under `@async` publishes `async` in its row (#520, #688). `coloured_rows` then makes
each function's `async` its emitted colour ([`colours`](awaited.vlt.md)): a function the
build writes `async fn` publishes `async`, and one it writes `fn` does not, though it calls
an async function or returns an `async move` block, since neither suspends it.

```voltaic
pub sidecar_report : &Program -> &Path -> voltaic_lattice.Report
sidecar_report program from =
  marked = program.clone!
  crate.awaited.infer_async $ &mut marked
  found = voltaic_lattice.walk_with (&marked) (&crate.dependency.dependency_signatures (&marked) from)
  report =
    | not (crate.discharge.opted_in (&marked) and crate.discharge.unsigned_free (&marked)) = found
    | _                                                                                    =
      copy = marked.clone!
      _    = crate.discharge.propagate (&mut copy) $ &found.known
      (rewalked (&copy) from $ &voltaic_lattice.Declarations.default!).0
  coloured_rows (&marked) report

pub(crate) coloured_rows : &Program -> voltaic_lattice.Report -> voltaic_lattice.Report
coloured_rows program report =
  colours  = crate.awaited.colours program
  mut kept = report
  it = kept.definitions.iter_mut!
  loop
    Some d = it.next! else break
    | colours.iter!.find (c -> c.0 == d.span) is Some found =
      d.row =
        | found.1 = d.row.join (&voltaic_lattice.Row.single voltaic_lattice.Effect.Suspends)
        | _       = d.row.clone!.without (&voltaic_lattice.Effect.Suspends)
  kept
```

`pinned_below` reports each mode conflict Lattice found: a parameter or receiver whose
written mode is one thing where a use needs another.

```voltaic
pinned_below : &Program -> &[voltaic_lattice.Inferred] -> Vec Unresolved
pinned_below program definitions =
  found = Vec.new!
  it = (voltaic_lattice.mode_conflicts program definitions).into_iter!
  loop
    Some conflict = it.next! else break
    written  = conflict.written.emits!.trim!
    demanded = conflict.demanded.emits!.trim!
    label =
      | conflict.binder == "self" = "the receiver".to_string!
      | _                         = format "`{conflict.binder}`"
    note = format "{label} is pinned {conflict.written} here"
    found.push (Unresolved
      name: conflict.name.clone!
      shown: format "`{conflict.name}` takes {label} as `{written}` ({conflict.written}), and this use needs `{demanded}` ({conflict.demanded})"
      span: conflict.used
      code: Code.ModeConflict
      related: vec (conflict.pinned, note))
  found
```

`settle` is the part of the pipeline that needs no types, so the formatter and the
migrator can run it alone through `settle_members`. It reads the class requirements
published upstream, resolves bare names ([`names`](names.vlt.md)), attaches members to
instance blocks ([`attach`](attach.vlt.md)), and reports an instance that lacks a member
its class requires. `settle_members` also runs [`dotted`](dotted.vlt.md) first, then
[`scope`](scope.vlt.md)'s `reassign`, and
[`macro_names`](macro_names.vlt.md) after, so every caller that walks Lattice over a settled
program, `voltaic sig` and the language server among them, reads `std.fs.read path` as
a path, an inner `=` over an outer name as the assignment it is, and `print "…"` and
`T::now!` as the macro call and the call they are, exactly as
the build does; the
ambiguities it reports are the build's to show. [doc 96, Structural Classes](<../../../docs/96 - 98 - Structural Classes.md>) is the design.

```voltaic
pub settle_members : &mut Program -> ()
settle_members program =
  _ = crate.dotted.resolve_dotted program $ Path.new ""
  _ = crate.scope.reassign program
  _ = settle program $ Path.new ""
  _ = crate.macro_names.recognise_macros program

pub settle_members_at : &mut Program -> &Path -> ()
settle_members_at program from =
  _ = crate.dotted.resolve_dotted program from
  _ = crate.scope.reassign program
  _ = settle program from
  _ = crate.macro_names.recognise_macros_at program from

settle : &mut Program -> &Path -> Vec Unresolved
settle program from =
  known   = crate.resolve.upstream_requirements program from
  retired = retired_headers program $ known.as_slice!
  retired.extend (crate.culled.culled program)
  retired.extend (crate.names.resolve_names program from)
  issues = (crate.attach.class_block_problems program.items.as_slice! (crate.attach.published $ known.as_slice!)).into_iter!
  loop
    Some issue = issues.next! else break
    retired.push (Unresolved name: issue.0 shown: issue.1 span: issue.2 code: Code.MissingMember related: Vec.new!)
  attached = crate.attach.attach program known.as_slice!
  locals = (crate.attach.attach_locals program $ known.as_slice!).into_iter!
  loop
    Some issue = locals.next! else break
    retired.push (Unresolved name: issue.0 shown: issue.1 span: issue.2 code: Code.MissingMember related: Vec.new!)
  settle_items (&mut program.items) (&mut known) $ &mut Vec.new!
  crate.attach.it_items $ &mut program.items
  crate.visit.rewrite_program program crate.visit.Pass.LocalReceivers
  | not attached.iter!.any (a -> a.class_name.is_some!) = retired
  | _                                                   =
    declared = voltaic_lattice.collect program
    unmet    = retired
    it = attached.iter!
    loop
      Some block = it.next! else break
      | &block.class_name is Some class_name =
        | block.blanket = ()
        | _             =
          absent = declared.missing (&block.owner) class_name
          | absent.is_empty! = ()
          | _                =
            named = (absent.iter!.map (n -> format "`{n}`")).collect! : Vec String
            unmet.push (Unresolved
              name: class_name.clone!
              shown: format "`{block.owner}` is missing {(.join ", " named)}, which `{class_name}` requires"
              span: block.span
              code: Code.MissingMember
              related: Vec.new!)
    unmet
```

`settle_items` walks the items after attachment. It adds each class's requirements to the
known list, notes the classes over a type constructor, and settles the members of each
instance written under a class; `latest_head` finds a member's declared head.

```voltaic
settle_items : &mut [Item] -> &mut Vec Requirement -> &mut Vec (String, String) -> ()
settle_items items known kinded =
  it = items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Class c        =
      known.extend (Requirement.of_class c)
      | voltaic_lattice.is_higher_kinded c = kinded.push (c.name.text.clone!, TypeApp.rust_name $ &c.params[0].text)
      ()
    | item is Item.Instance block =
      | &block.r#class is Some named =
        variable = (kinded.iter!.rev!.find (k -> k.0 == named.head.text)).map (k -> k.1.clone!)
        lowering = (variable.as_ref!.and_then (_ -> (crate.lowering.read block (&named.head.text)).ok!)).map (o -> o.lowering)
        it1 = block.members.iter_mut!
        loop
          Some member = it1.next! else break
          | member is ClassMember.Method f and f.sig.ret.is_none! and latest_head known.as_slice! (&named.head.text) (&f.name.text) is Some head =
            signed = voltaic_parser.sign_member head (&block.target) f
            | signed and &variable is Some held = crate.specialise_sites.at_instance f held (&block.target) lowering.as_ref!
        ()
    | item is Item.Module m       =
      | &mut m.items is Some inner = settle_items inner known kinded
      ()
    | _                           = ()

latest_head : &'a [Requirement] -> &str -> &str -> Option (&'a voltaic_ast.SignatureHead)
latest_head known class_name member = 'done
  it = known.iter!.rev!
  loop
    Some held = it.next! else break
    | held.class_name == class_name and held.name == member and &held.head is Some head =
      break 'done Some head
  None
```

The helpers that write a signature down. `written_for` and `modes_for` find the inferred
type and modes of a function by name and span. `fill` splits the type along its arrows
with `spine_of`, writes each parameter's type with the mode's `&` or `&mut`, writes the
return type, and returns `false` when the type still holds a variable.
`name_lifetimes` adds a named lifetime where a borrowed parameter escapes into the result.
`method_spans` lists the accesses `x.f` that call a method rather than read a field. A
nullary access inside the member of its own name and type stays a field read
(`own_access`): as a call it could only recurse forever with nothing changed, so it is the
field the member returns, as in `name it = it.name` over a field Lattice was not shown
([#743](https://github.com/Industrial/voltaic/issues/743)).

```voltaic
method_spans : &Store -> &Outcome -> &Declarations -> &[voltaic_lattice.Inferred] -> Vec Span
method_spans store outcome known definitions =
  found = Vec.new!
  it = store.all!.into_iter!
  loop
    Some c = it.next! else break
    at = c.provenance.span
    | &c.obligation is Obligation.Member { name, .. } and voltaic_lattice.receiver_owner store outcome at is Some owner and known.is_method (&owner) name and not (c.provenance.reason == voltaic_lattice.Reason.FieldAccess and own_access definitions (&owner) name at) = found.push at
  found

own_access : &[voltaic_lattice.Inferred] -> &str -> &str -> Span -> bool
own_access definitions owner name at = definitions.iter!.any (d -> d.name == name and d.owner.as_deref! == Some owner and d.span.0 <= at.0 and at.1 <= d.span.1)

methods_of : &mut Item -> Vec (&mut FnDecl)
methods_of item =
  found = Vec.new!
  | item is Item.Fn f           = found.push f
  | item is Item.Instance block =
    it = block.members.iter_mut!
    loop
      Some member = it.next! else break
      | member is ClassMember.Method f = found.push f
  | item is Item.Module m       =
    | &mut m.items is Some inner =
      it = inner.iter_mut!
      loop
        Some nested = it.next! else break
        found.extend (methods_of nested)
  | _                           = ()
  found

written_for : &str -> voltaic_ast.Span -> &[Filled] -> Option Ty
written_for name span filled = 'done
  it = filled.iter!
  loop
    Some row = it.next! else break
    | row.span == span and (row.name == name or row.name.ends_with (&format "::{name}")) =
      break 'done Some $ row.ty.clone!
  None

modes_for : &str -> voltaic_ast.Span -> &[Filled] -> Vec (String, Mode)
modes_for name span filled = 'done
  it = filled.iter!
  loop
    Some row = it.next! else break
    | row.span == span and (row.name == name or row.name.ends_with (&format "::{name}")) =
      break 'done row.modes.clone!
  Vec.new!

receiver_mode : &[(String, Mode)] -> Mode
receiver_mode modes = 'done
  it = modes.iter!
  loop
    Some row = it.next! else break
    | row.0 == "self" =
      break 'done row.1
  Mode.Owned

fill : &mut FnDecl -> &Ty -> &[(String, Mode)] -> &[voltaic_ast.Span] -> &[String] -> &mut Vec (String, Vec bool) -> bool
fill f whole modes borrowing owned_types sites =
  parts = spine_of whole $ f.sig.params.len!
  | parts is Some rows =
    free   = borrowing.contains (&f.span)
    member = f.member
    flags  = Vec.new!
    it = f.sig.params.iter_mut!.zip rows.0.iter!
    loop
      Some pair = it.next! else break
      implicit = member and pair.0.ty.is_none! and pair.0.span.0 == pair.0.span.1
      | implicit or (Mode.of_receiver $ &pair.0.name.text).is_some! =
        flags.push false
        prefix = (receiver_mode modes).emits!
        pair.0.name.text = format "{prefix}self"
      | _                                                           =
        borrow = free and crate.borrow.mode_of modes (&pair.0.name.text) == Mode.Shared and crate.borrow.borrowable pair.1 owned_types
        flags.push borrow
        shown = pair.1.clone!
        | borrow =
          shown = format "&{shown}"
        pair.0.ty = Some (TypeExpr text: shown span: pair.0.span)
    | flags.iter!.any (b -> *b) =
      held = Vec.new!
      at = f.sig.params.iter!.zip flags.iter!
      loop
        Some pair = at.next! else break
        | *pair.1 = held.push pair.0.name.text.clone!
      crate.borrow.deref_in f (&held)
      sites.push (f.name.text.clone!, flags)
    kept = f.sig.ret.as_ref!.is_some_and (written -> written.text.contains '\'')
    | not kept =
      f.sig.ret = Some (TypeExpr text: rows.1.clone! span: f.sig.span)
    name_lifetimes f modes
    true
  | _                  = false

name_lifetimes : &mut FnDecl -> &[(String, Mode)] -> ()
name_lifetimes f modes = 'done
  | &f.sig.ret is Some ret =
    | not ret.text.contains '&' or ret.text.contains '\'' = ()
    | _                                                   =
      borrowed  = Vec.new!
      positions = 0
      it = f.sig.params.iter!.enumerate!
      loop
        Some pair = it.next! else break
        | Mode.of_receiver (&pair.1.name.text) is Some receiver and receiver != Mode.Owned =
          break 'done ()

        | &pair.1.ty is Some written =
          held = (written.text.matches '&').count!
          positions += held
          | held > 0 = borrowed.push pair.0
      | positions == 1 = ()
      | _              =
        reaching : Vec usize = (borrowed.iter!.copied!.filter (at -> escapes (&f.sig.params[*at].name.text) modes)).collect!
        | reaching.is_empty! =
          reaching = borrowed
        it1 = reaching.into_iter!
        loop
          Some at = it1.next! else break
          | &mut f.sig.params[at].ty is Some written =
            written.text = lifetime_named $ &written.text
        | &mut f.sig.ret is Some written =
          written.text = lifetime_named $ &written.text
        f.sig.generics.insert 0 "'__vlt_a".to_string!
        ()
      ()
    ()
  | _                      = ()

escapes : &str -> &[(String, Mode)] -> bool
escapes binder modes = modes.iter!.any (row -> row.0 == binder and row.1 == Mode.Owned)

lifetime_named : &str -> String
lifetime_named text =
  out = String.new!
  it = text.chars!
  loop
    Some c = it.next! else break
    out.push c
    | c == '&' = out.push_str "'__vlt_a "
  out

spine_of : &Ty -> usize -> Option (Vec String, String)
spine_of whole arity =
  cursor = whole.clone!
  params = Vec.new!
  taken  = 0
  loop
    | not (taken < arity) =
      break
    next = arrow_parts $ &cursor
    params.push (voltaic_lattice.write_type $ &next.0)
    cursor = next.1
    taken += 1
  ret = voltaic_lattice.write_type $ &cursor
  Some (params, ret)

arrow_parts : &Ty -> Option (Ty, Ty)
arrow_parts held =
  | held is Ty.Con { name, args, .. } =
    | name == voltaic_lattice.ARROW and args.len! == 2 = Some (args[0].clone!, args[1].clone!)
    | _                                                = None
  | _                                 = None
```

`refusals` makes one error diagnostic per `Unresolved`. `refusal_message` and
`refusal_help` choose the wording by code.

```voltaic
pub refusals : &Path -> &str -> &[Unresolved] -> Vec Diagnostic
refusals path source open =
  shown       = path.display!.to_string!
  diagnostics = Vec.new!
  it = open.iter!
  loop
    Some one = it.next! else break
    diagnostics.push (Diagnostic
      code: DiagnosticCode.from one.code
      severity: Severity.Error
      message: refusal_message one
      span: one.span
      related: one.related.clone!
      notes: Vec.new!
      help: Some $ refusal_help one
      path: shown.clone!
      source: source.to_string!)
  diagnostics

refusal_message : &Unresolved -> String
refusal_message one =
  | one.code is Code.ProvideShape or Code.ProvidePath or Code.SchemaSyntax or Code.SchemaType or Code.SchemaName                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              = one.shown.clone!
  | one.code is Code.KaniParameter or Code.KaniShape or Code.UnitShape                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        = one.shown.clone!
  | one.code is Code.HoleUnsolved                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             = format "`{one.name}` has a `_` in its signature that nothing in its body fills: the most Lattice can say is `{one.shown}`"
  | one.code is Code.InstanceUnresolved and one.shown.is_empty!                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               = "cannot resolve which instance this `do` binds through".to_string!
  | one.code is Code.RetiredSpelling or Code.HoleUnfilled or Code.ResumableShape or Code.ResumableLoop or Code.ResumableUnsolved or Code.DoubleResume or Code.InstanceUnresolved or Code.KindShape or Code.LoweringShape or Code.SpecialisationDiverges or Code.ParameterPosition or Code.ArrowPosition or Code.ContinuationCapture or Code.ModeConflict or Code.NothingToDischarge or Code.TwoLayers or Code.HandlerWithoutError or Code.ValueUnknown or Code.EffectNotAdmitted or Code.RefinementOutsideFragment or Code.RefinementUnanswered or Code.RefinementUnproved or Code.RefinementCheckShape or Code.MissingMember or Code.AmbiguousName or Code.TemplateEscape or Code.BroadcastShape or Code.RecordShape or Code.MissingField or Code.LinearValue or Code.ViaShape or Code.AsyncRecursion or Code.UnawaitedCopy or Code.CopyNameCollision or Code.UnhandledEffect or Code.HandlerShape or Code.FromlessJoin or Code.ParallelShape or Code.RangeLiteral or Code.ConstIneligible or Code.ModuleValueNotConst or Code.DataNameClash or Code.WrapperUnresolved or Code.LazyPlacement or Code.LazyShape or Code.ExportType or Code.ExportShape or Code.ExportSite or Code.ExportClass or Code.ExportError or Code.FieldShadow or Code.MacroAmbiguous or Code.DottedHeadAmbiguous or Code.UnknownDottedHead or Code.MixedPatternAssignment or Code.InterfaceNewerMajor = one.shown.clone!
  | _                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         = format "cannot infer a signature for `{one.name}`"

refusal_help : &Unresolved -> String
refusal_help one =
  | one.code is Code.InterfaceNewerMajor                                                                                                                                                                                                                               = "build with the voltaic that wrote it or a newer one, or run `voltaic fmt` on its source to regenerate it with this one".to_string!
  | one.code is Code.ProvideShape                                                                                                                                                                                                                                      = "`@voltaic::provide \"schema/app.sql\"` above an inline `module` fills it with a type per table and enum of the schema. The path is a string, relative to the `.vlt`, followed by any type mappings, `uuid = uuid::Uuid`; the formats are SQL DDL in a `.sql` file, a directory of `.sql` migrations applied in name order, and JSON Schema in a `.json` file (doc 124 §2).".to_string!
  | one.code is Code.ProvidePath                                                                                                                                                                                                                                       = "a schema is named relative to the `.vlt` that provides it and must lie inside the repository, so an absolute path, a `..` that leaves it and a symbolic link out of it are refused (doc 124 §5).".to_string!
  | one.code is Code.SchemaSyntax                                                                                                                                                                                                                                      = "the SQL provider reads a PostgreSQL DDL subset: `CREATE TABLE` with columns, `NOT NULL`, `NULL` and `PRIMARY KEY`, and `CREATE TYPE … AS ENUM`, then `ALTER TABLE` (one of `ADD COLUMN`, `DROP COLUMN`, `ALTER COLUMN`, `RENAME`), `ALTER TYPE … ADD VALUE`, `DROP TABLE` and `DROP TYPE` over what an earlier statement created. A JSON Schema is read as objects and string `enum`s under `$defs`, and a titled root object. Anything else is refused at its line rather than guessed at (doc 124 §3, §8).".to_string!
  | one.code is Code.SchemaType                                                                                                                                                                                                                                        = "`smallint`, `integer`, `bigint`, `real`, `double precision`, `boolean`, `text`, `varchar`, `char` and `bytea` have a type in `std`, and an enum the schema declares is its generated type. Any other SQL type names a crate, which a generated file may name only when its author does, so it must be mapped on the attribute (doc 124 §4). In a JSON Schema every `type` has a type in `std`, and a `$ref` names a schema under `$defs` of the same file (doc 124 §8).".to_string!
  | one.code is Code.SchemaName                                                                                                                                                                                                                                        = "a table or enum becomes a type named in PascalCase, with no singularising, so `users` is `Users`, and a label becomes a variant the same way. Two names that become one, or one that clashes with an item already in the module, are refused rather than renamed (doc 124 §4).".to_string!
  | one.code is Code.KaniParameter                                                                                                                                                                                                                                     = "`--kani` writes a harness per exported function that calls it with `kani::any()` for every parameter, so each parameter needs a value Kani can make up: an integer, `bool`, `char`, a tuple, `Option`, array or plain `data` of those, a `Vec` or slice of them (bounded by `--kani-bound`), or a reference to one. Leave the function private to keep it out of the export (doc 123 §3).".to_string!
  | one.code is Code.KaniShape                                                                                                                                                                                                                                         = "`--kani` exports each `pub` function with a refinement as one Kani contract, `requires` from its refined parameters and `ensures` from `where result`, so it must be a top-level function with one clause whose parameters are names (doc 123 §2).".to_string!
  | one.code is Code.HoleUnsolved                                                                                                                                                                                                                                      = "a `_` in a written signature is a hole Lattice fills from the body, and rustc refuses a `_` in a function signature (E0121), so every hole must be solved. Write the type in place of the `_` (Industrial/voltaic#46)".to_string!
  | one.code is Code.RetiredSpelling and one.name != RETIRED_HEADER                                                                                                                                                                                                    = one.name.clone!
  | one.code is Code.RetiredSpelling                                                                                                                                                                                                                                   = "write each member with its receiver, `area (self Square) = …`, a member that takes no `self` as `Square::unit = …`, and a constant or a type with its owner, `const SIDES Square : u32 = 4`. `voltaic migrate --headers` rewrites a whole tree. A foreign trait, a `* -> *` class, `unsafe`, a constrained instance and a block with an attribute keep the header (doc 96 §10).".to_string!
  | one.code is Code.InstanceUnresolved and one.shown.starts_with "more than one instance"                                                                                                                                                                             = "outside a template, a plain `do`, `pure` or `bind` finds its instance by its constructor alone, and this constructor has an instance of more than one higher-kinded class, so which one answers would be declaration order. Name the bind method instead, as in `do .and_then`, or move the code into a template whose class fixes it (doc 103 §5).".to_string!
  | one.code is Code.InstanceUnresolved and one.name == "do"                                                                                                                                                                                                           = "a plain `do` takes its bind from a specialised class instance, and none is resolved here. Name the bind method instead, as in `do .and_then` (doc 103 §5).".to_string!
  | one.code is Code.InstanceUnresolved                                                                                                                                                                                                                                = "a template is copied once per constructor it is called at, so each use must be a call whose arguments or expected type fix that constructor. Passing a template as a value would need a `forall` Voltaic does not have (doc 103 §2.4).".to_string!
  | one.code is Code.SpecialisationDiverges                                                                                                                                                                                                                            = "each copy of a template is made at one constructor, and a call inside a copy that fixes no constructor would need a copy at every one. Write the constructor down, or call a function that is not a template (doc 103 §2.4).".to_string!
  | one.code is Code.KindShape and one.name.starts_with "__vlt_"                                                                                                                                                                                                       = "a copy is named `__vlt_<template>_<constructor>`, with the constructor in snake case, so two different pairs can spell one name, and milestone 1 refuses rather than rename one of them. Rename a template (doc 103 §3.3).".to_string!
  | one.code is Code.KindShape and one.name.is_empty!                                                                                                                                                                                                                  = "a copy keeps the instance's remaining arguments as its own generics, beside the template's type variables, and milestone 1 renames neither, so the two must not share a name (doc 103 §3.3).".to_string!
  | one.code is Code.TemplateEscape                                                                                                                                                                                                                                    = "a template is copied into the file that calls it, where every name in its body is looked up again, so a template published to another file may name only its classes, their members and other published templates. Publish the helper as well, or move the template beside it into the caller (doc 103 §6.6).".to_string!
  | one.code is Code.KindShape                                                                                                                                                                                                                                         = "a higher-kinded class has exactly one parameter, every member takes no receiver, and the parameter is applied to the same number of arguments everywhere, one as in `m<a>` or two as in `p<a, c>`: it is never a type on its own. A field holds one only in a record that applies it to one argument everywhere, as in `data User` with `name (f String)` (doc 103 §2, doc 115 §2, §5).".to_string!
  | one.code is Code.BroadcastShape                                                                                                                                                                                                                                    = one.name.clone!
  | one.code is Code.RecordShape or Code.MissingField or Code.LinearValue or Code.ViaShape or Code.ParallelShape or Code.ConstIneligible or Code.ModuleValueNotConst or Code.ExportType or Code.ExportShape or Code.ExportSite or Code.ExportClass or Code.ExportError = one.name.clone!
  | one.code is Code.AsyncRecursion or Code.UnawaitedCopy or Code.CopyNameCollision or Code.UnitShape                                                                                                                                                                  = one.name.clone!
  | one.code is Code.DataNameClash or Code.WrapperUnresolved or Code.FieldShadow or Code.MacroAmbiguous or Code.DottedHeadAmbiguous or Code.UnknownDottedHead or Code.MixedPatternAssignment                                                                           = one.name.clone!
  | one.code is Code.UnhandledEffect or Code.HandlerShape                                                                                                                                                                                                              = one.name.clone!
  | one.code is Code.FromlessJoin                                                                                                                                                                                                                                      = "`?` hands its error to `From::from` for the function's declared error type, so that type needs a `From` for each error raised into it. Add a variant `<Variant> from <Error>` and its message to its `data`, write `instance From <Error> <Declared>`, or convert at the call with `.map_err`. Without a written error type Lattice infers a union instead (doc 112 §8).".to_string!
  | one.code is Code.RangeLiteral or Code.LazyPlacement or Code.LazyShape                                                                                                                                                                                              = one.name.clone!
  | one.code is Code.AmbiguousName                                                                                                                                                                                                                                     = "write the path of the one meant, as in `crate::module::Name` or `dependency::Name`, or `import` it: an explicit import wins, and a name bound in this file wins over both.".to_string!
  | one.code is Code.MissingMember                                                                                                                                                                                                                                     = format "an equation whose receiver pattern names a type attaches to `{one.name}`, because `{one.name}` requires its name, and a type implements a class only with every member the class requires and gives no default. Write the missing ones the same way, as in `name (s Type) = …` (doc 96 §5.5)."
  | one.code is Code.RefinementOutsideFragment                                                                                                                                                                                                                         = "a refinement admits integer arithmetic over the function's parameters, their fields and `.len`, with `+`, `-`, multiplication by a constant, the six comparisons, `not`, `and` and `or`, and functions of this file with an empty effect row applied to all their arguments, which the solver never unfolds. A `@voltaic::measure` also has one equation per constructor of its `data`, recursion only on a field it binds, and an integer or `bool` result. A predicate with `&`, `|`, `^`, `<<`, `>>` or a `wrapping_` method is solved over bit-vectors at its parameters' one integer width, and may not mix in integer arithmetic. Nothing else is admitted, so that every check terminates, and anything further is refused before a solver runs (doc 86 §7.3, doc 95 §10.15 to §10.17).".to_string!
  | one.code is Code.RefinementUnanswered                                                                                                                                                                                                                              = "the refinement solver is Z3 (`z3` on `PATH`, or `VOLTAIC_SOLVER`). A refinement it cannot answer within its time limit, or a solver that will not start, fails the build rather than passing it; `--no-refine` skips the stage (doc 95 §1.4).".to_string!
  | one.code is Code.RefinementUnproved                                                                                                                                                                                                                                = "guard the call with a condition that implies the refinement, such as the ladder row `| xs.len > 0 =`, or refine the caller's own parameter so its callers carry the obligation (doc 95 §3). A postcondition, `: u64 where result <= n`, is proved at every result the same way. `@checked` above the function turns what cannot be proved into an `assert!` at entry or exit instead (doc 95 §10.14).".to_string!
  | one.code is Code.RefinementCheckShape                                                                                                                                                                                                                              = "a refined type is a `data` with one unnamed field, its predicate written after `where` about that field as `it.0`, and `@voltaic::refine check = Type::function` above it, naming a function in the same file that returns `Option Type` or `Result Type _`. That function is the one place a value is checked at run time; everywhere else the predicate is proved (doc 95 §10.13). `@checked` on a function asserts at run time the contract the solver cannot prove, so it needs a contract to assert (doc 95 §10.14).".to_string!
  | one.code is Code.NothingToDischarge                                                                                                                                                                                                                                = "`else` discharges a value that can fail or be absent, and here nothing says it can: a call to a function declared `-> Result<..>` or `-> Option<..>` does, and so does a name whose written type is one, as in `held : Option u32 = …`. Write the fallible call on the left, as in `port = parse_port text else 80`, or delete the `else`. Where the value comes from a function Lattice has no signature for, such as one of the standard library's, write `.unwrap_or 80` or `.unwrap_or_else (\\e -> …)` on it (doc 93 §10.13).".to_string!
  | one.code is Code.TwoLayers                                                                                                                                                                                                                                         = "one `else` discharges one layer, so a value that can both fail and be absent needs two: discharge the inner one first, as in `(first else x -> 0) else 1`, and keep the fallbacks apart (doc 93 §10.13).".to_string!
  | one.code is Code.HandlerWithoutError                                                                                                                                                                                                                               = "`else x -> body` binds the error, and an absent value carries none. Drop the name, as in `value else 0`, or return a `Result` so there is an error to bind (doc 93 §10.13).".to_string!
  | one.code is Code.ValueUnknown                                                                                                                                                                                                                                      = "Lattice solves a method call from a method declared in this program or one it imports, and from a few standard ones such as `.parse`. For a method of the standard library or of a Rust crate, write `.unwrap_or 0` or `.unwrap_or_else (\\e -> …)` on the call, or bind it with its type first, as in `held : Option u32 = …`, and write `(held else 0)`. For a method of your own, declare it with a return type of `Result<..>` or `Option<..>` (doc 93 §10.13).".to_string!
  | one.code is Code.EffectNotAdmitted                                                                                                                                                                                                                                 = "a call to a function declared `-> Result<..>` or `-> Option<..>` propagates its failure up without a `?`, but only into a function whose own return type is the same kind. Declare the enclosing function `-> Result<..>` (or `-> Option<..>`), or discharge the call with `else`, as in `parse a else 0` (doc 93 section 1.3).".to_string!
  | one.code is Code.ModeConflict                                                                                                                                                                                                                                      = "a written mode is a pin, and no use may need more than it allows. Voltaic never copies a value to make a pin hold (doc 86 §6.5), so either write the mode the use needs, or delete the signature and let inference choose it.".to_string!
  | one.code is Code.LoweringShape and one.shown.starts_with "this row is"                                                                                                                                                                                             = "each row of a `do` before the last is bound through the instance's bind, in statement form as `row?;` and in closure form as `row.method(move |_| …)`, so a row with no value is a type error in both. Write it before the `do`, or inside a row's own expression (doc 103 §10.4).".to_string!
  | one.code is Code.LoweringShape and one.shown.ends_with "nothing to copy it for"                                                                                                                                                                                    = "an instance of a class over two-argument constructors is copied, one function per member per constructor it is called at, so it may define only the members its class declares (doc 115 §3).".to_string!
  | one.code is Code.LoweringShape                                                                                                                                                                                                                                     = "a higher-kinded instance says how its bind is written in Rust: `\#[voltaic::lowering(statement)]` with `bind m f = f m?`, `\#[voltaic::lowering(closure)]` with `bind m f = m.method f`, or `\#[voltaic::lowering(parameter, mut)]` (or `ref`) with `bind m f = f m`, and a `pure a` that uses `a` exactly once (doc 103 §4).".to_string!
  | one.code is Code.ArrowPosition                                                                                                                                                                                                                                     = "a parenthesised arrow is `impl Fn(A) -> B` as a parameter or a result, and a `fn(A) -> B` pointer in a field, a variant, an ascription, an alias or inside another type; `fn (A -> B)` asks for the pointer and `dyn (A -> B)` for `dyn Fn`. Bracket the arrow where it stands, as in `Vec (A -> B)`, and give each curried parameter its own; a generic takes its bound in the signature's clause or `where`, as in `f -> B where f: A -> B`.".to_string!
  | one.code is Code.ParameterPosition                                                                                                                                                                                                                                 = "under `\#[voltaic::lowering(parameter, ..)]` a function returning the instance's type gains the state as its last parameter and returns the element, so a value of that type exists only as a call: a row of the `do` that is such a function's whole body, its tail, or a call given the state as its last argument (doc 103 §6.3).".to_string!
  | one.code is Code.ContinuationCapture and one.shown.contains "resumable"                                                                                                                                                                                            = "a resumable `do` is an enum with one variant per bind, and each variant stores the values live there, so a stored value must own what it holds: a borrow cannot outlive the step that made it. Voltaic never clones one (#54, doc 125 §4).".to_string!
  | one.code is Code.HoleUnfilled                                                                                                                                                                                                                                      = "a `?name` hole asks the language server what fits there: its code action lists the names in scope, then functions that return the type, ranked, and inserts one. A build has nothing to write for it, so replace the hole with an expression (#53, doc 126).".to_string!
  | one.code is Code.ResumableShape                                                                                                                                                                                                                                    = "a resumable `do` lowers to an enum and a `step` method, so it is the whole body of the one function that returns its instance's type, and its binds sit in the block, an `if` branch or a `for` body (#54, doc 125 §3).".to_string!
  | one.code is Code.ResumableLoop                                                                                                                                                                                                                                     = "a state enum is a finite list of variants, one per bind, and a bind inside `loop` would need one per iteration: draw from a collection instead, `mut c = xs.into_iter ()` then a `loop` opening with `Some x = c.next () else break`, which is a `for` whose index the state holds (#54, doc 125 §3).".to_string!
  | one.code is Code.ResumableUnsolved                                                                                                                                                                                                                                 = "every value live across a bind becomes a field of the state enum, and a field's type is written in the Rust, so Lattice must solve it: ascribe the binding (#54, doc 125 §4).".to_string!
  | one.code is Code.DoubleResume                                                                                                                                                                                                                                      = "`resume` moves the suspended frame into the computation and returns the frame of its next suspension, so the frame it was given is spent: bind what it returns and resume that, `state := resume state answer`. Resuming one frame twice is a multi-shot handler, which copies the frame (#549, doc 125 §9).".to_string!
  | one.code is Code.ContinuationCapture                                                                                                                                                                                                                               = "a `do` at a closure instance writes each row inside the closure the row before it binds through, and that closure takes the values it uses by move: under `repeated` it runs once per element, and under `static` it must own them. Voltaic never clones one: bind the value in the row before, or build it in the row itself (doc 103 §6.4, §6.5).".to_string!
  | _                                                                                                                                                                                                                                                                  = format "Lattice reached `{one.shown}`, which has no Rust spelling. Write the signature, or annotate a parameter so inference can reach one. `voltaic sig --why {one.name}` shows the chain."

test "the solver resolves a method and a field through an annotated receiver"
  source  = "data Cursor = Cursor {{ pos : usize }}\n\ninstance Cursor\n  pub depth : &Self -> usize\n  depth it = 1\n\nreach : &Cursor -> usize\nreach c = c.depth\n\nread : &Cursor -> usize\nread c = c.pos\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  found   = voltaic_lattice.walk $ &program
  outcome = voltaic_lattice.solve_with (&found.store) (&found.known)
  assert $ found.known.is_method "Cursor" "depth"
  assert $ found.known.is_field "Cursor" "pos"
  named : Vec String = Vec.new!
  it = found.store.all!.into_iter!
  loop
    Some c = it.next! else break
    | &c.obligation is Obligation.Member { name, .. } and voltaic_lattice.receiver_owner (&found.store) (&outcome) c.provenance.span is Some owner = named.push (format "{owner}.{name}")
  assert $ named.contains (&"Cursor.depth".to_string!)
  assert $ named.contains (&"Cursor.pos".to_string!)

test "a borrowed receiver binds self, so a method call on it is resolved"
  source   = "data Cursor = Cursor {{ pos : usize }}\n\npub depth : &Self -> usize\ndepth (it Cursor) = it.pos\n\npub twice : &Self -> usize\ntwice (it Cursor) = it.depth\n"
  program  = (voltaic_parser.parse_source source).expect "should parse"
  analysis = analyse $ &mut program
  assert_eq analysis.methods.len! 1

test "a member's nullary access of its own name reads the field, never recurses"
  source   = "data Tag = Tag {{ name : usize }}\n\npub name : &Self -> usize\nname (it Tag) = it.name\n"
  program  = (voltaic_parser.parse_source source).expect "should parse"
  analysis = analyse $ &mut program
  assert $ analysis.methods.is_empty!

test "analyse reports the method call's span, which is what the emitter asks about"
  source   = "data Cursor = Cursor {{ pos : usize }}\n\npub depth : &Self -> usize\ndepth (it Cursor) = it.pos\n\nreach : &Cursor -> usize\nreach c = c.depth\n"
  program  = (voltaic_parser.parse_source source).expect "should parse"
  analysis = analyse $ &mut program
  assert $ analysis.open.is_empty!
  assert_eq analysis.methods.len! 1

test "a program with no methods reports no spans, so the default stays field"
  source   = "data Cursor = Cursor {{ pos : usize }}\n\nreach : &Cursor -> usize\nreach c = c.pos\n"
  program  = (voltaic_parser.parse_source source).expect "should parse"
  analysis = analyse $ &mut program
  assert $ analysis.methods.is_empty!

test "a program whose definitions are all signed is left alone"
  program = (voltaic_parser.parse_source "twice : u64 -> u64\ntwice n = n + n\n").expect "should parse"
  assert $ (annotate $ &mut program).is_empty!
  | &program.items[0] is Item.Fn f = assert_eq (f.sig.ret.as_ref!.expect "a written return").text "u64"

test "an unsigned definition gains the inferred types"
  program = (voltaic_parser.parse_source "scaled : u64 -> u64\nscaled n = n * 2\n\ndoubled n = scaled n\n").expect "should parse"
  assert $ (annotate $ &mut program).is_empty!
  | &program.items[1] is Item.Fn f =
    assert_eq (f.sig.ret.as_ref!.expect "a return").text "u64"
    assert_eq (f.sig.params[0].ty.as_ref!.expect "a param").text "u64"

test "an unsigned nullary definition gains only a return type"
  program = (voltaic_parser.parse_source "ready =\n  true\n").expect "should parse"
  assert $ (annotate $ &mut program).is_empty!
  | &program.items[0] is Item.Fn f =
    assert $ f.sig.params.is_empty!
    assert_eq (f.sig.ret.as_ref!.expect "a return").text "bool"

test "a definition inference cannot reach is refused, not guessed"
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64 }}\nacross p = p.x\n").expect "should parse"
  open    = annotate $ &mut program
  assert_eq open.len! 1
  assert_eq open[0].name "across"

test "a refusal is an error naming the type it got to and the command that explains it"
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64 }}\nacross p = p.x\n").expect "should parse"
  open    = annotate $ &mut program
  shown   = refusals (Path.new "probe.vlt") "" $ open.as_slice!
  assert_eq shown.len! 1
  assert_eq shown[0].severity Severity.Error "an unemittable program must not build"
  help = shown[0].help.clone!.expect "a help line"
  assert (help.contains "sig --why across") "{help}"

test "a chain of unsigned definitions resolves through the globals fixed point"
  program = (voltaic_parser.parse_source "scaled : u64 -> u64\nscaled n = n * 2\n\ndoubled n = scaled n\n\nquadrupled n = doubled n\n").expect "should parse"
  assert $ (annotate $ &mut program).is_empty!
  | &program.items[2] is Item.Fn f = assert_eq (f.sig.ret.as_ref!.expect "a return").text "u64"

test "annotating twice is the same as annotating once"
  source = "scaled : u64 -> u64\nscaled n = n * 2\n\ndoubled n = scaled n\n"
  once   = (voltaic_parser.parse_source source).expect "should parse"
  _      = annotate $ &mut once
  twice  = (voltaic_parser.parse_source source).expect "should parse"
  _      = annotate $ &mut twice
  _      = annotate $ &mut twice
  assert_eq once twice "a second pass sees signed definitions and must not re-decide"
```

`retired_headers` reports an `instance` header that [`unheader`](unheader.vlt.md) says
has to go, since each member names its type itself.

```voltaic
pub(crate) retired_headers : &Program -> &[Requirement] -> Vec Unresolved
retired_headers program known =
  found = Vec.new!
  it = (crate.unheader.headers program known).into_iter!
  loop
    Some pair = it.next! else break
    | pair.1 == crate.unheader.Header.Goes = found.push (Unresolved
      name: RETIRED_HEADER.to_string!
      shown: "the `instance` header was deleted by plan 98: each member names its type itself".to_string!
      span: pair.0
      code: Code.RetiredSpelling
      related: Vec.new!)
  found

pub(crate) RETIRED_HEADER : &str = "instance"
```
