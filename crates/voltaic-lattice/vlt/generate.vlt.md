# Constraint generation

The entry point of Lattice. `walk` turns a parsed file into a constraint store and one
`Inferred` record per definition, solving as it goes to settle what later steps depend on:
the types of top-level functions other definitions call, the receivers that body calls
raise, the error unions, and the capabilities each function needs. The constraints
themselves come from `expr_type`, one per expression, with the nested forms in
`generate_nested`
([doc 92 §1.1](<../../../docs/92 - 94 - The Lattice Crate.md#11-one-crate-four-engines-one-solve-loop>),
[§10.9](<../../../docs/92 - 94 - The Lattice Crate.md#109-constraint-generation-and-the-corpus-2026-11-14>)).

```voltaic
import voltaic_ast.{BinaryOp, Block, ClassMember, ClauseBody, Expr, Item, Program, Signature, Visibility}

import crate.annotation
import crate.constraint.Obligation
import crate.driver.arrow_of
import crate.generate_nested.{arguments, bind_statement, called_method, condition_scope, deep_block, deeper, do_type, holds_do, is_method_ref, method_result, record_type, statement_type, str_ref, tried_type, tuple_type, widened}
import crate.prelude.prelude_constructors
import crate.query.Site
import crate.raise.raise_receivers
import crate.reason.Reason
import crate.scheme.{generic_functions, generic_schemes, quantified, reads_records}
import crate.scope.{Scope, lookup}
import crate.store.Store
import crate.ty.Ty
import crate.variable.Variable
import crate.variant.variants_of
```

An `Inferred` is what Lattice knows about one definition: its type as generated, its effect
row, the capabilities it needs, the inferred mode of each parameter, the signature and modes
it was written with, whether it is published or opaque, and its owner when it is a method.
`declared` and `judged` are the written and the solved type with the owner put back in place
of `Self`. `ascribed` holds the constraint that unifies the body with a written result, and
the definition's type with that result in place of the body's. `stated` is the type a
definition publishes: the judged one, unless that constraint failed, when it is the type
with the written result, so the sidecar says what the source writes and rustc judges the
body against it ([#768](https://github.com/Industrial/voltaic/issues/768)). A diagnostic
still quotes `judged`, which is what the body was inferred to be. `inferred_receiver` and `receiver` give the receiver's mode, a written `unique`
taking precedence, and `shown_modes` is the list `sig` prints.

```voltaic
@derive Debug Clone
pub data Inferred
  pub name          String
  pub ty            Ty
  pub row           crate.row.Row
  pub needs         (Vec String)
  pub modes         (Vec (String, crate.mode.Mode))
  pub written       (Option Ty)
  pub written_modes (Vec (String, crate.mode.Mode))
  pub receiverless  bool
  pub published     bool
  pub opaque        bool
  pub owner         (Option String)
  pub span          voltaic_ast.Span
  pub ascribed      (Option (usize, Ty))

  pub declared : &Self -> Option Ty
  declared =
    written_local = written.as_ref!?
    Some $ self_free written_local it

  pub judged : &Self -> &crate.driver.Outcome -> Ty
  judged outcome = self_free (&outcome.resolved (&ty)) it

  pub stated : &Self -> &crate.driver.Outcome -> Ty
  stated outcome =
    | &ascribed is Some (at, whole) and outcome.failures.iter!.any (f -> f.at == *at) = self_free (&outcome.resolved whole) it
    | _                                                                                    = it.judged outcome

  pub inferred_receiver : &Self -> Option crate.mode.Mode
  inferred_receiver = (modes.iter!.find (m -> m.0 == "self")).map (m -> m.1)

  pub receiver : &Self -> Option crate.mode.Mode
  receiver =
    | (written_modes.iter!.find (m -> m.0 == "self")).map (m -> m.1) == Some crate.mode.Mode.Unique = Some crate.mode.Mode.Unique
    | _                                                                                                  = it.inferred_receiver!

  pub shown_modes : &Self -> Vec (String, crate.mode.Mode)
  shown_modes =
    pinned = ((written_modes.iter!.find (m -> m.0 == "self")).map (m -> m.1)).filter (m -> *m != crate.mode.Mode.Owned or written.is_some!)
    (modes.iter!.map (m -> (m.0.clone!, (pinned.filter (_ -> m.0 == "self")).unwrap_or m.1))).collect!
```

`self_free` and `owned` replace the owner's name in a method's type.

```voltaic
self_free : &Ty -> &Inferred -> Ty
self_free t definition = owned t $ definition.owner.as_deref!

owned : &Ty -> Option (&str) -> Ty
owned t (Some target) = annotation.with_owner t target
owned t _             = t.clone!
```

A `Report` is the result of a walk: the store, the definitions, the declarations in scope,
the published constants, the error unions, and the global functions whose types were
settled. `find` looks a definition up by name, and `receivers` solves the store again for
the type of each method call's receiver, which termination reads.

```voltaic
@derive Debug Clone
pub data Report
  pub store       Store
  pub definitions (Vec Inferred)
  pub known       crate.declarations.Declarations
  pub constants   (Vec (String, Ty))
  pub unions      (Vec crate.error_union.ErrorUnion)
  pub globals     (Vec (String, Ty))

  pub find : &str -> Option (&Inferred)
  find name = ~definitions.iter!.find (d -> d.name == name)

  pub receivers : &Self -> Vec (voltaic_ast.Span, String)
  receivers = crate.driver.receivers (&store) (&crate.driver.solve_with (&store) (&known))
```

`GLOBAL_ROUNDS` bounds how many times the walk regenerates with more globals settled.

```voltaic
pub GLOBAL_ROUNDS : u32 = 4
```

`walk` and `walk_with` run the whole sequence. They collect the declarations, set aside the
templates of specialised classes and the generic functions, which get schemes instead of
monomorphic types, and start the globals from the functions with written signatures and the
inline modules. Generation and a solve then repeat while the solve settles more global
types. A second loop raises receivers, solves, raises rows for broadcasts that can panic,
computes and binds the error unions, and regenerates if the unions settled more globals;
when nothing grows it attaches capability needs and returns the report.
`published_constants` lists the public constants with their written types. `walk_deep` walks
in the deep scope whatever the file holds, so a binding inside a `loop`, a `for` or a guard
row is typed and recorded too; the driver asks it only for the bindings the ordinary walk
left unrecorded, to see whether one is mutated (#518).

```voltaic
pub walk : &Program -> Report
walk program = walk_with program $ &crate.declarations.Declarations.empty!

pub walk_with : &Program -> &crate.declarations.Declarations -> Report
walk_with program imported = walk_in program imported false

pub walk_deep : &Program -> &crate.declarations.Declarations -> Report
walk_deep program imported = walk_in program imported true

walk_in : &Program -> &crate.declarations.Declarations -> bool -> Report
walk_in program imported forced =
  known = crate.declarations.collect_with program imported
  schematic = templates program $ &known
  skipped : Vec String = (schematic.iter!.map (t -> t.0.clone!)).collect!
  generic = generic_functions program skipped.as_slice!
  skipped.extend (generic.iter!.map (g -> g.0.clone!))
  inner   = crate.inline.inline_modules program imported
  globals = written_globals program $ skipped.as_slice!
  globals.extend (inner.1.iter!.cloned!)
  built  = infer_all program globals.as_slice! schematic.as_slice! generic.as_slice! (&known) forced
  rounds = 0
  loop
    | not (rounds < GLOBAL_ROUNDS) =
      break
    rounds += 1
    outcome = crate.driver.solve_with (&built.0) (&known)
    grown   = grown_globals built.1.as_slice! (&outcome) globals.as_slice! $ skipped.as_slice!
    | grown.len! == globals.len! =
      break
    globals = grown
    built   = infer_all program globals.as_slice! schematic.as_slice! generic.as_slice! (&known) forced
  united = 0
  'done
    loop
      mut store       = built.0.clone!
      mut definitions = built.1.clone!
      crate.std_receiver.raise_std_receivers definitions.as_mut_slice! program (&known)
      raise_receivers definitions.as_mut_slice! program (&known)
      solved = crate.driver.solve_with (&store) (&known)
      crate.broadcast.raise_panics definitions.as_mut_slice! (&store) (&solved)
      receivers = crate.driver.receivers (&store) (&solved)
      unions    = crate.error_union.unite definitions.as_mut_slice! program (&solved) $ receivers.as_slice!
      crate.error_union.bind_unions (&mut store) definitions.as_slice! unions.as_slice! (&solved)
      united += 1
      grown =
        | unions.is_empty! or united > GLOBAL_ROUNDS = globals.clone!
        | _                                          = grown_globals definitions.as_slice! (&crate.driver.solve_with (&store) (&known)) globals.as_slice! $ skipped.as_slice!
      | grown.len! == globals.len! =
        crate.capability.attach_needs definitions.as_mut_slice! program (&store) (&known)
        definitions.extend inner.0
        break 'done Report
          store: store
          definitions: definitions
          known: known
          constants: published_constants program
          unions: unions
          globals: globals
      globals = grown
      built   = infer_all program globals.as_slice! schematic.as_slice! generic.as_slice! (&known) forced

published_constants : &Program -> Vec (String, Ty)
published_constants program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Const c and is_published (&c.visibility) = found.push (c.name.text.clone!, annotation.read $ &c.ty)
  found
```

`infer_all` generates constraints for the whole file. It makes a store that knows the file's
units, builds the scope with the templates, generic schemes, variants, the prelude's
constructors and the dependencies' schemes, and then calls `one` for each function, each
instance member and each class member.

```voltaic
infer_all : &Program -> &[(String, Ty)] -> &[(String, Signature, Vec String)] -> &[(String, Signature)] -> &crate.declarations.Declarations -> bool -> (Store, Vec Inferred)
infer_all program globals schematic generic known forced =
  store   = Store.measuring $ &program.units
  records = reads_records program
  scope   = scope_of schematic globals (forced or not known.kinded.is_empty! or records or crate.kind.wraps_data program) $ store
  scope.borrows = records
  scope.schemed = std.rc.Rc.new $ ((known.foreign.iter!.filter (m -> m.ty.is_arrow!)).map (m -> m.name.clone!)).collect!
  scope.generic = generic_schemes generic store
  scope.variants = std.rc.Rc.new $ variants_of program
  scope.generic.extend ((prelude_constructors program scope.deep store).into_iter!.map (c -> (c.0, c.1, Vec.new!)))
  | scope.deep or not crate.prelude.propagates program = scope.generic.extend (crate.variant.constructor_schemes scope.variants.as_slice! (&mut store))
  scope.generic.extend (crate.scheme.external_schemes known.external.as_slice! (&mut store))
  definitions = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f           =
      under = constructors_under (&f.sig) known $ store
      definitions.push (one f None store scope $ under.as_slice!)
    | item is Item.Instance block =
      owner = block.target.head.text.clone!
      it1 = block.members.iter!
      loop
        Some member = it1.next! else break
        | member is ClassMember.Method f = definitions.push (one f (Some $ &owner) store scope $ &[])
    | item is Item.Class block    =
      it1 = block.members.iter!
      loop
        Some member = it1.next! else break
        | member is ClassMember.Method f = definitions.push (one f None store scope $ &[])
    | _                           = ()
  (store, definitions)
```

`templates` lists the functions and the class members that are written over a constructor
variable. `scope_of` gives each a scheme quantified over its constructor heads and its type
variables, and builds the scope with the known globals. The scope is deep, typing every
nested form, when the file uses kinds, reads records or wraps data.
`constructors_under` gives each constructor variable of a signature a fresh variable.

```voltaic
templates : &Program -> &crate.declarations.Declarations -> Vec (String, Signature, Vec String)
templates program known =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f        =
      constructors = known.constructors_of (&f.sig)
      | not constructors.is_empty! and (signature_type (&f.sig) None).is_some! = found.push (f.name.text.clone!, f.sig.clone!, constructors)
      ()
    | item is Item.Class block =
      | known.is_higher_kinded (&block.name.text) and block.params.len! == 1 =
        parameter = voltaic_ast.TypeApp.rust_name $ &block.params[0].text
        it1 = block.members.iter!
        loop
          Some member = it1.next! else break
          | member is ClassMember.Method f and (signature_type (&f.sig) None).is_some! = found.push (f.name.text.clone!, f.sig.clone!, vec $ parameter.clone!)
      ()
    | _                        = ()
  found

scope_of : &[(String, Signature, Vec String)] -> &[(String, Ty)] -> bool -> &mut Store -> Scope
scope_of schematic globals deep store =
  mut schemes = Vec.new!
  it = schematic.iter!
  loop
    Some held = it.next! else break
    mut under = Vec.new!
    it1 = held.2.iter!
    loop
      Some name = it1.next! else break
      under.push (name.clone!, store.fresh!)
    heads : Vec Variable = (under.iter!.map (u -> u.1)).collect!
    mut params           = Vec.new!
    it1 = held.1.params.iter!
    loop
      Some p = it1.next! else break
      | p.ty.as_ref! is Some written = params.push (annotation.read_under written under.as_slice!)
    ret =
      | held.1.ret.as_ref! is Some written = annotation.read_under written under.as_slice!
      | _                                  = Ty.unit!
    mut variables = Vec.new!
    it1 = held.1.generics.iter!
    loop
      Some name = it1.next! else break
      | not held.2.contains name and not name.starts_with '\'' = variables.push (name.clone!, store.fresh_hole!)
    body = quantified (&arrow_of params.as_slice! (&ret)) variables.as_slice! store
    schemes.push (held.0.clone!, crate.scheme.generalise (&body) (&[]), heads)
  Scope
    values: globals.to_vec!
    schemes: schemes
    generic: Vec.new!
    variants: std.rc.Rc.new $ Vec.new!
    deep: deep
    borrows: false
    extent: (0, usize.MAX)
    schemed: std.rc.Rc.new $ Vec.new!

constructors_under : &Signature -> &crate.declarations.Declarations -> &mut Store -> Vec (String, Variable)
constructors_under sig known store =
  found = Vec.new!
  it = (known.constructors_of sig).into_iter!
  loop
    Some name = it.next! else break
    found.push (name, store.fresh!)
  found
```

`grown_globals` adds each top-level function whose solved type has no hole left, and
`written_globals` starts from those with a complete written signature, and from each
instance member with one under its path, `Counter::start`, with `Self` read as the
instance's type (`associated_globals`), so a call through the type is typed
([#788](https://github.com/Industrial/voltaic/issues/788)). A member two instances of one
type both define is left out, since the path alone does not say which.

```voltaic
grown_globals : &[Inferred] -> &crate.driver.Outcome -> &[(String, Ty)] -> &[String] -> Vec (String, Ty)
grown_globals definitions outcome globals skipped =
  found = globals.to_vec!
  it = definitions.iter!
  loop
    Some definition = it.next! else break
    | definition.owner.is_some! or skipped.contains (&definition.name) or found.iter!.any (pair -> pair.0 == definition.name) = ()
    | _                                                                                                                       =
      resolved = definition.judged outcome
      | resolved.holes!.is_empty! = found.push (definition.name.clone!, resolved)
  found

written_globals : &Program -> &[String] -> Vec (String, Ty)
written_globals program skipped =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and not skipped.contains (&f.name.text) and not annotation.holed_signature (&f.sig) and signature_type (&f.sig) None is Some written = found.push (f.name.text.clone!, written)
  found.extend (associated_globals program)
  found

associated_globals : &Program -> Vec (String, Ty)
associated_globals program =
  found : Vec (String, Ty) = Vec.new!
  twice : Vec String       = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Instance block and block.target.args.is_empty! and block.r#given.is_none! and block.constraints.is_empty! =
      owner = block.target.head.text.as_str!
      it1 = block.members.iter!
      loop
        Some member = it1.next! else break
        | member is ClassMember.Method f and not annotation.holed_signature (&f.sig) and signature_type (&f.sig) (Some owner) is Some written =
          name = format "{owner}::{f.name.text}"
          | found.iter!.any (pair -> pair.0 == name) = twice.push name
          | _                                        = found.push (name, written)
  found.retain (pair -> not twice.contains (&pair.0))
  found
```

`one` generates the constraints of one definition. Each parameter is a fresh hole, unified
with its written type or, for a method's receiver, with the owner. The clauses give the body
type, which is unified with the written return type. A written `()` is not unified with the
body: the emitter writes such a body as statements and drops its last value, so the
definition returns `()` whatever that value is, and the written `()` is its result (#709). A
method whose receiver is implicit and whose return type is written keeps that return type. So
does a written return type that names a `dyn` type anywhere (`unsized`): the body's concrete
type reaches it by an unsizing coercion, which unification cannot express, so the two are not
unified and the written type is the definition's result
([#683](https://github.com/Industrial/voltaic/issues/683)). So does one that names an
associated type of `Self` (`projected`), such as `Self::Item`: Lattice does not resolve the
projection to the instance's `type Item`, so the body's type would contradict it once the
receiver is typed ([#743](https://github.com/Industrial/voltaic/issues/743)). The definition's whole type is bound
in the store, and its row and modes are read from the source.

```voltaic
pub(crate) one : &voltaic_ast.FnDecl -> Option (&str) -> &mut Store -> &Scope -> &[(String, Variable)] -> Inferred
one f owner store scope under =
  mut env    = scope.within f.span
  mut params = Vec.new!
  it = f.sig.params.iter!
  loop
    Some p = it.next! else break
    hole     = store.fresh_hole!
    declared = p.ty.as_ref!.map (written -> annotation.opened (&owned (&annotation.read_under written under) owner) store)
    | &declared is Some right = store.require (Obligation.Unify left: hole.clone! right: right.clone!) p.span Reason.Ascribed

    | crate.infer_mode.binder_of (&p.name.text) == "self" and owner is Some target = store.require (Obligation.Unify left: hole.clone! right: (Ty.named target)) p.span Reason.ClassRequirement
    binder = voltaic_ast.Ident text: (crate.infer_mode.binder_of $ &p.name.text).to_string! span: p.name.span
    env.bind (&binder) (receiver_type (&p.name.text) $ &hole) Site.Parameter store
    params.push hole
  body         = clause_type f.clauses.as_slice! store $ &env
  declared     = f.sig.ret.as_ref!.map (written -> annotation.opened (&owned (&annotation.read_under written under) owner) store)
  unit_written = f.sig.ret.is_some! and f.sig.returns_unit!
  unsizing     = declared.as_ref!.is_some_and (t -> unsized t or projected t)
  ascription =
    | not unit_written and not unsizing and &declared is Some right = Some $ store.require (Obligation.Unify left: body.clone! right: right.clone!) f.sig.span Reason.Ascribed
    | _                                                             = None
  holed        = annotation.holed_signature $ &f.sig
  signed       = signature_type (&f.sig) owner
  written      = signed.filter (_ -> not holed)
  receiverless = written.is_none! and f.sig.ret.is_some! and f.sig.params.iter!.any (p -> p.ty.is_none! and p.span.0 == p.span.1 and crate.infer_mode.binder_of (&p.name.text) == "self")
  result =
    | (unit_written or receiverless or unsizing) and not holed and &declared is Some stated = stated.clone!
    | _                                                                                     = body
  whole = arrow_of params.as_slice! result
  ascribed =
    | not holed and ascription is Some at and &declared is Some stated = Some (at, arrow_of params.as_slice! stated)
    | _                                                                = None
  store.bind (&f.name.text) f.name.span whole.clone! Site.Defined scope.extent
  Inferred
    name: f.name.text.clone!
    ty: whole
    row: crate.raise.row_of (&f.name.text) (&f.sig) f.clauses.as_slice!
    needs: Vec.new!
    modes: modes_of (&f.sig) f.clauses.as_slice! $ scope.values.as_slice!
    written: written
    written_modes: written_modes_of $ &f.sig
    receiverless: receiverless
    published: is_published $ &f.visibility
    opaque: f.leading.iter!.any (t -> t.is_opaque!)
    owner: owner.map (o -> o.to_string!)
    span: f.span
    ascribed: ascribed
```

`receiver_type` is the type the body sees for a parameter. A receiver spelled `&self` or
`&mut self` binds `self` to a reference to the owner, as Rust's does, while the
definition's own type keeps the owner in that place, as `signature_type` writes it
([#743](https://github.com/Industrial/voltaic/issues/743)). Every other parameter is its hole.

```voltaic
receiver_type : &str -> &Ty -> Ty
receiver_type spelled hole =
  | crate.mode.Mode.of_receiver spelled == Some crate.mode.Mode.Shared = Ty.applied "&" (vec hole.clone!)
  | crate.mode.Mode.of_receiver spelled == Some crate.mode.Mode.Unique = Ty.applied "&mut" (vec hole.clone!)
  | _                                                                  = hole.clone!
```

`is_published` reads a visibility, `unsized` whether a type names a `dyn` type, and
`projected` whether it names an associated type of `Self`. `modes_of` infers each parameter's mode from the clauses,
reading the last line as a statement when the body's result is `()`
([`returns_unit`](infer_mode.vlt.md)), and `written_modes_of` reads the modes a signature writes. `signature_type` is the type a
signature writes, when every parameter and the result are written.

```voltaic
is_published : &Visibility -> bool
is_published (Visibility.Private) = false
is_published _ = true

unsized : &Ty -> bool
unsized ty =
  | ty is Ty.Con { name, args } = name.starts_with "dyn " or args.iter!.any unsized
  | ty is Ty.Apply { args, .. } = args.iter!.any unsized
  | _                           = false

projected : &Ty -> bool
projected ty =
  | ty is Ty.Con { name, args } = name.starts_with "Self::" or args.iter!.any projected
  | ty is Ty.Apply { args, .. } = args.iter!.any projected
  | _                           = false

modes_of : &voltaic_ast.Signature -> &[voltaic_ast.Clause] -> &[(String, Ty)] -> Vec (String, crate.mode.Mode)
modes_of sig clauses globals =
  unit  = crate.infer_mode.returns_unit sig clauses globals
  found = Vec.new!
  it = sig.params.iter!
  loop
    Some p = it.next! else break
    found.push ((crate.infer_mode.binder_of $ &p.name.text).to_string!, crate.infer_mode.mode_with (&p.name.text) clauses unit)
  found

written_modes_of : &voltaic_ast.Signature -> Vec (String, crate.mode.Mode)
written_modes_of sig =
  found = Vec.new!
  it = sig.params.iter!
  loop
    Some p = it.next! else break
    binder = (crate.infer_mode.binder_of $ &p.name.text).to_string!
    | crate.mode.Mode.of_receiver (&p.name.text) is Some receiver = found.push (binder, receiver)
    | p.ty.as_ref! is Some written                                = found.push (binder, crate.mode.Mode.of_written $ &annotation.read written)
  found

pub(crate) signature_type : &voltaic_ast.Signature -> Option (&str) -> Option Ty
signature_type sig owner =
  declared   = sig.ret.as_ref!?
  mut params = Vec.new!
  'done
    it = sig.params.iter!
    loop
      Some p = it.next! else break
      | p.ty.as_ref! is Some written                                                 = params.push (annotation.read written)
      | p.span.0 == p.span.1                                                         =
        break 'done None
      | crate.infer_mode.binder_of (&p.name.text) == "self" and owner is Some target = params.push (Ty.named target)
      | _                                                                            =
        break 'done None
    ret   = annotation.read declared
    whole = arrow_of params.as_slice! (&ret)
    | owner is Some target = Some $ annotation.with_owner (&whole) target
    | _                    = Some whole
```

`clause_type` unifies the type of every clause and every guarded arm into one result, and
types a guard either as a pattern condition that binds names or as `bool`. `where_scope`
binds a clause's `where` statements.

```voltaic
clause_type : &[voltaic_ast.Clause] -> &mut Store -> &Scope -> Ty
clause_type clauses store env =
  result = store.fresh_hole!
  it = clauses.iter!
  loop
    Some clause = it.next! else break
    here  = env.within clause.span
    local = where_scope clause.wheres.as_slice! store $ &here
    | &clause.body is ClauseBody.Plain block  =
      found = block_type block store $ &local
      store.require (Obligation.Unify left: result.clone! right: found) clause.span Reason.EquationBody
      ()
    | &clause.body is ClauseBody.Guarded arms =
      it1 = arms.iter!
      loop
        Some arm = it1.next! else break
        mut inner = local.within arm.span
        | arm.condition.as_ref! is Some condition =
          | condition.has_pattern! = condition_scope condition store $ &mut inner
          | _                      =
            it2 = condition.sources!.into_iter!
            loop
              Some held = it2.next! else break
              seen = expr_type held store $ &inner
              store.require (Obligation.Unify left: seen right: (Ty.named "bool")) arm.span Reason.GuardCondition
        found = block_type (&arm.body) store $ &inner
        store.require (Obligation.Unify left: result.clone! right: found) arm.span Reason.EquationBody
  result

where_scope : &[voltaic_ast.Stmt] -> &mut Store -> &Scope -> Scope
where_scope wheres store env =
  mut local = env.clone!
  it = wheres.iter!
  loop
    Some stmt = it.next! else break
    _ =
      | local.deep = statement_type (&stmt.expr) store $ local
      | _          = plain_statement (&stmt.expr) store $ local
  local
```

`block_type` is the type of a block's last statement, through `deep_block` in the deep scope.
`plain_statement` binds a binding and types anything else, and `expr_type` records the type
of every expression's span after `expr_shape` computes it.

`tail_type` is the tail rule of [doc 139 §5.1](<../../../docs/139 - Voltaic 4 Tokens.md#51-the-40-spelling-and-the-tail-rule>):
a block whose last line is a statement is `()`, as a Rust block ending in `let` or an item
is. A binding and a nested item are the statements whose type was otherwise a fresh hole,
which is what left a signature-free `main` ending in a binding at `VLT0128`; an assignment,
a `for` and an `over` already type as `()`. A `loop` is `()` only when it is left by a plain
`break` and by no `break` carrying a value, since a loop no `break` leaves never ends and
may stand where any type is expected. `return`, `break` and `continue` keep their hole for
the same reason.

```voltaic
pub(crate) block_type : &Block -> &mut Store -> &Scope -> Ty
block_type block store env =
  | env.deep = deep_block block store env
  | _        =
    inner = env.within block.span
    last  = Ty.unit!
    it = block.stmts.iter!
    loop
      Some stmt = it.next! else break
      last = plain_statement (&stmt.expr) store $ &mut inner
    tail_type block last

pub(crate) tail_type : &Block -> Ty -> Ty
tail_type block last =
  | block.stmts.last! is Some stmt and ends_as_statement (&stmt.expr) = Ty.unit!
  | _                                                                 = last

ends_as_statement : &Expr -> bool
ends_as_statement e =
  | e is Expr.Binding _ or Expr.Item { .. } = true
  | e is Expr.Loop { body, .. }             =
    found = loop_exits body
    found.0 and not found.1
  | _                                       = false

loop_exits : &Block -> (bool, bool)
loop_exits block =
  plain  = false
  valued = false
  it = block.stmts.iter!
  loop
    Some stmt = it.next! else break
    found  = exits_of $ &stmt.expr
    plain  = plain or found.0
    valued = valued or found.1
  (plain, valued)

exits_of : &Expr -> (bool, bool)
exits_of e =
  | e is Expr.Break { label, value, .. }         = (value.is_none! and label.is_none!, value.is_some! or label.is_some!)
  | e is Expr.Binding b                          =
    | &b.r#otherwise is Some other = loop_exits other
    | _                            = (false, false)
  | e is Expr.Block { body, .. }                 = loop_exits body
  | e is Expr.If { then_block, r#otherwise, .. } =
    first = loop_exits then_block
    | r#otherwise is Some other =
      second = loop_exits other
      (first.0 or second.0, first.1 or second.1)
    | _                         = first
  | e is Expr.Ladder { rows, .. }                =
    plain  = false
    valued = false
    it = rows.iter!
    loop
      Some row = it.next! else break
      found  = loop_exits $ &row.body
      plain  = plain or found.0
      valued = valued or found.1
    (plain, valued)
  | e is Expr.Case { arms, .. }                  =
    plain  = false
    valued = false
    it = arms.iter!
    loop
      Some arm = it.next! else break
      found  = exits_of $ &arm.body
      plain  = plain or found.0
      valued = valued or found.1
    (plain, valued)
  | _                                            = (false, false)

pub(crate) plain_statement : &Expr -> &mut Store -> &mut Scope -> Ty
plain_statement e store env =
  | e is Expr.Binding b = bind_statement b store env
  | _                   = expr_type e store env

pub(crate) expr_type : &Expr -> &mut Store -> &Scope -> Ty
expr_type e store env =
  seen = expr_shape e store env
  store.typed e.span! seen.clone!
  seen
```

`expr_shape` is the type of one expression. Literals have their own types, a numeric literal
a hole the solver may default. A field access, a method call and a call each leave an
obligation for the solver over a fresh result: `Member` for the first two and `Callable` for
the third. A call of a method a dependency gives a member scheme also types its arguments,
which no other method call here does. An ascription unifies with its written type, a broadcast is recorded, and an
arithmetic operator goes to `measure`. A `vec!` whose body passes through as Rust is a
`Vec` of an element nothing here reads, which is still enough for a call to see that it is a
value and not a reference (#514). The forms that need the deep scope, or hold a
broadcast, go to `deeper`.

```voltaic
expr_shape : &Expr -> &mut Store -> &Scope -> Ty
expr_shape e store env =
  | crate.collection.vector_source e is Some items                                            = crate.collection.vector_type items store env
  | e is _ and widened e and (env.deep or crate.broadcast.holds e)                            = deeper e store env
  | e is Expr.Num { span, .. }                                                                = store.literal_hole $ *span
  | e is Expr.Quantity { unit, .. }                                                           = crate.measure.quantity_type unit store
  | e is Expr.Bool { .. }                                                                     = Ty.named "bool"
  | e is Expr.Char { .. }                                                                     = Ty.named "char"
  | e is Expr.StrLit { .. }                                                                   = str_ref!
  | e is Expr.StrInterp { .. }                                                                =
    crate.scope.mention e store env
    Ty.named "String"
  | e is Expr.Unit { .. }                                                                     = Ty.unit!
  | e is Expr.Field { recv, name, span, .. }                                                  =
    owner  = expr_type recv store env
    result = store.fresh_hole!
    store.require (Obligation.Member recv: owner name: name.text.clone! args: Vec.new! result: result.clone!) (*span) Reason.FieldAccess
    result
  | e is Expr.Paren { inner, .. }                                                             = expr_type inner store env
  | e is Expr.Is { inner, .. }                                                                =
    _seen = expr_type inner store env
    Ty.named "bool"
  | e is Expr.Ident name                                                                      = lookup (&name.text) name.span store env
  | e is Expr.Path { text, span, .. }                                                         = lookup text (*span) store env
  | e is Expr.Ascribe { inner, ty, span, .. }                                                 =
    declared = annotation.read ty
    seen     = expr_type inner store env
    store.require (Obligation.Unify left: seen right: declared.clone!) (*span) Reason.Ascribed
    declared
  | e is Expr.Cast { inner, ty, .. }                                                          =
    _seen = expr_type inner store env
    annotation.read ty
  | e is Expr.ModeAscribe { inner, mode, .. }                                                 =
    seen = expr_type inner store env
    | mode.text.as_str! is "shared" = Ty.applied "&" (vec seen)
    | mode.text.as_str! is "unique" = Ty.applied "&mut" (vec seen)
    | _                             = seen
  | e is Expr.Binary { op, lhs, rhs, span, .. }                                               =
    left  = expr_type lhs store env
    right = expr_type rhs store env
    | op.is_broadcast! = crate.broadcast.record e left right store
    | _                = crate.measure.arithmetic (*op) left right (*span) store
  | e is Expr.Call { callee, args, span, .. } and is_method_ref callee and not args.is_empty! = method_result callee args.as_slice! Vec.new! (*span) store env
  | e is Expr.Dot { recv, name, args, span } and env.schemed.contains (&name.text)            =
    typed = arguments args.as_slice! false store env
    called_method (&name.text) recv typed (*span) store env
  | e is Expr.Dot { recv, name, span, .. }                                                    = called_method (&name.text) recv Vec.new! (*span) store env
  | e is Expr.Call { callee, args, .. } and crate.typed_macro.is_print_call callee args       =
    _ = expr_type callee store env
    _ = expr_type (&args[0]) store env
    Ty.unit!
  | e is Expr.Call { callee, args, span, .. }                                                 =
    head     = expr_type callee store env
    mut seen = Vec.new!
    it = args.iter!
    loop
      Some a = it.next! else break
      seen.push (expr_type a store env)
    result = store.fresh_hole!
    store.require (Obligation.Callable callee: head args: seen result: result.clone!) (*span) Reason.CallCallee
    result
  | e is Expr.Block { body, .. }                                                              = block_type body store env
  | e is Expr.Try { inner, span }                                                             = tried_type inner (*span) store env
  | e is Expr.Do { body, span, .. }                                                           = do_type body (*span) store env
  | e is Expr.Binding b and (holds_do $ &b.value)                                             =
    seen = expr_type (&b.value) store env
    | b.ty.as_ref! is Some written = store.require (Obligation.Unify left: seen right: (annotation.read written)) b.span Reason.Ascribed
    store.fresh_hole!
  | e is Expr.Tuple { items, .. }                                                             = tuple_type items.as_slice! store env
  | e is Expr.Case { .. } or Expr.If { .. } or Expr.Lambda { .. } or Expr.BinaryBuild { .. }  = deeper e store env
  | e is Expr.Record { head, fields, base, span }                                             =
    | record_type head fields.as_slice! base.as_deref! (*span) store env is Some typed = typed
    | _                                                                                = store.fresh_hole!
  | e is Expr.Assign { target, op, value, span }                                              =
    held = expr_type target store env
    seen = expr_type value store env
    _    = crate.measure.arithmetic ((*op).unwrap_or BinaryOp.Eq) held seen (*span) store
    Ty.unit!
  | e is Expr.MacroVerbatim { name, .. } and name.trim_end_matches '!' == "vec"               = Ty.applied "Vec" (vec $ store.fresh_hole!)
  | e is Expr.MacroCall { name, .. } and crate.typed_macro.is_text_macro name                 =
    crate.scope.mention e store env
    crate.typed_macro.text_macro_type name
  | e is Expr.MacroCall { name, args, .. } and name == "vec"                                  =
    crate.scope.mention e store env
    crate.typed_macro.macro_type name args.as_slice! store env
  | e is Expr.MacroCall { name, .. } and crate.typed_macro.is_io_macro name                   =
    crate.scope.mention e store env
    Ty.unit!
  | e is Expr.MacroCall { .. }                                                                =
    crate.scope.mention e store env
    crate.ranged.negated e store
  | _                                                                                         = crate.ranged.negated e store
```
