# What a `par` body may do

`par` runs its body on several threads, so the body's effect row may hold only `panic`.
This check reads the row of every `par` body from Lattice and refuses one that holds
anything else, naming the effect. [doc 108, Safe Data Parallelism](<../../../docs/108 - 110 - Safe Data Parallelism.md>) is the design.

`Plan` carries the rows of the program's definitions and of the current function's
parameters. With `probing` set the walk only notes that a `par` exists. With `hinting`
set it does the opposite: it ignores every `par` and keeps each sequential list
comprehension whose body the same rule would admit, as a `ParCandidate`, for
[the hint](#the-par-hint) below.

```voltaic
import std.cell.RefCell
import std.path.Path

import voltaic_ast.{BinaryOp, ClassMember, Container, Expr, FnDecl, Item, Program, Qualifier, Span}
import voltaic_diag.Code
import voltaic_lattice.{Effect, Outcome, Query, Report, Row, Site, Ty}

import crate.annotate.Unresolved
import crate.visit.Pass

ADMITTED_HELP : &str = "`par` runs its body on several threads at once, so the body's row may hold only `panic`, which is re-raised in the caller with the worker's own payload. A body that performs `io`, writes through `mut`, suspends with `async`, fails with `fail` or `none`, or may `diverge` (a `loop`, or recursion that is not structural) is refused. Move the effect out of the comprehension, or write the sequential `[…]` (#154)."
PARAMETER_HELP : &str = "`par` runs its body on several threads at once, so the body's row may hold only `panic`. A function passed in as a parameter carries its caller's row, which is not known where the `par` is written, so a body that calls one is refused. Call a named function instead, or write the sequential `[…]` (#154)."

@derive Debug PartialEq Eq
pub data Plan
  pub known      (Vec (String, Row))
  pub parameters (RefCell (Vec (String, Row)))
  pub probing    bool
  pub hinting    bool
  pub refused    (RefCell (Vec Unresolved))
  pub candidates (RefCell (Vec ParCandidate))

@derive Debug Clone PartialEq Eq
pub data ParCandidate
  pub element    Expr
  pub qualifiers (Vec Qualifier)
  pub span       Span
```

`check` first probes, and returns at once for a program with no `par`, which is nearly
all of them. Only then does it ask Lattice for the rows in scope and walk each function
with its parameters' rows, through `walk_functions`, which the hint shares.

```voltaic
pub(crate) check : &mut Program -> &Report -> &Outcome -> Vec Unresolved
check program report outcome =
  probe = Plan
    known: Vec.new!
    parameters: RefCell.new $ Vec.new!
    probing: true
    hinting: false
    refused: RefCell.new $ Vec.new!
    candidates: RefCell.new $ Vec.new!
  crate.visit.rewrite_program program (Pass.Parallel $ &probe)
  | probe.refused.borrow!.is_empty! = Vec.new!
  | _                               =
    scope = voltaic_lattice.row_scope report.definitions.as_slice! report.unions.as_slice! program outcome
    plan = Plan
      known: scope.0
      parameters: RefCell.new $ Vec.new!
      probing: false
      hinting: false
      refused: RefCell.new $ Vec.new!
      candidates: RefCell.new $ Vec.new!
    walk_functions program plan $ scope.1.as_slice!
    open = plan.refused.into_inner!
    open.sort_by_key (u -> u.span)
    open

walk_functions : &mut Program -> &Plan -> &[(String, Vec (String, Row))] -> ()
walk_functions program plan parameters =
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Fn f           = check_fn f plan parameters
    | item is Item.Instance block =
      it1 = block.members.iter_mut!
      loop
        Some member = it1.next! else break
        | member is ClassMember.Method f = check_fn f plan parameters
    | _                           =
      _ = plan.parameters.replace $ Vec.new!
      crate.visit.rewrite_item item (Pass.Parallel plan)
```

`check_site` is the hook: at a `par` it computes the body's row and refuses each effect
in it that is not admitted. An effect that comes from calling a function parameter
gets its own help, since the caller decides what that parameter does. `refused_row` is that
row less `panic`, which a hint also asks of a sequential list comprehension.

```voltaic
check_fn : &mut FnDecl -> &Plan -> &[(String, Vec (String, Row))] -> ()
check_fn f plan parameters =
  _ = plan.parameters.replace $ voltaic_lattice.parameters_of parameters (&f.name.text)
  crate.visit.rewrite_fn f (Pass.Parallel plan)

pub(crate) check_site : &mut Expr -> &Plan -> ()
check_site e plan = 'done
  Expr.Comprehension {
    element,
    qualifiers,
    container,
    parallel,
    span,
  } = e else break 'done ()
  | plan.hinting =
    | not *parallel and *container == Container.Seq and (refused_row plan element $ qualifiers.as_slice!).is_empty! = plan.candidates.borrow_mut!.push (ParCandidate element: (element.as_ref!.clone!) qualifiers: qualifiers.clone! span: (*span))
    ()
  | _            =
    | not *parallel = ()
    | _             =
      | plan.probing =
        plan.refused.borrow_mut!.push (refusal (*span) String.new! ADMITTED_HELP)
        ()
      | _            =
        refused = refused_row plan element $ qualifiers.as_slice!
        | refused.is_empty! = ()
        | _                 =
          effects : Vec String = (refused.effects!.iter!.map (found -> format "`{found}`")).collect!
          | effects.is_empty! =
            plan.refused.borrow_mut!.push (refusal (*span) "the body of this `par` calls a function parameter, whose row is its caller's and not known here".to_string! PARAMETER_HELP)
            ()
          | _                 =
            listed = effects.join ", "
            plan.refused.borrow_mut!.push (refusal (*span) (format "the body of this `par` has {listed} in its row, and a `par` body may only `panic`") ADMITTED_HELP)
            ()
          ()
        ()
      ()
    ()

refused_row : &Plan -> &Expr -> &[Qualifier] -> Row
refused_row plan element qualifiers =
  mut known = plan.parameters.borrow!.clone!
  known.extend (plan.known.iter!.cloned!)
  body = voltaic_lattice.parallel_body_row element qualifiers known.as_slice!
  body.without (&Effect.Panics)

refusal : Span -> String -> &str -> Unresolved
refusal span shown help = Unresolved name: help.to_string! shown: shown span: span code: Code.ParallelShape related: Vec.new!
```

## The `par` hint

The compiler never writes `par`, but it can say where `par` would be safe: #528's hint,
the lint `VLT1007` ([doc 141 §8](<../../../docs/141 - Names, Records and Declarations.md#8-528--par-as-a-hint-and-a-code-action>)).
It is `allow` by default, so no build prints it; the language server shows it as a hint
with a code action that inserts `par `, and `par_hints` is what both ask. A sequential list
comprehension is offered when all of these hold:

- its body's row holds at most `panic` and calls no function parameter, the very rule
  `par` enforces, so applying the action cannot produce `VLT0154`;
- its element type, its result type and the type of every local it captures are
  **known-sendable**, a cautious structural reading of the types Lattice inferred, not a
  `Send` check: primitives, `String`, `str` behind `&`, and `Vec`, `Box`, `Option`,
  `Result` and tuples of known-sendable types, and a `data` of this file with no type
  parameters whose fields are all known-sendable. Anything else, `Rc`, `RefCell`, `Cell`, a
  raw pointer, a type variable or a foreign type, is not known, and the hint is withheld.
  The list holds no interior-mutable type, so a capture every worker borrows is `Sync`
  too. It can be wrong only by omission, which withholds a hint, never by offering one
  rustc refuses;
- its body is not trivial: a body with no call, only operators, fields, literals and
  constructors, drawn from a literal list or a range with literal bounds, under 1,000
  elements, costs less than starting the threads, so it is not offered. Everything else
  is, and the message says it *may* run faster for large inputs: the compiler can prove
  the change safe, not that it is faster.

`par_hints` takes the Voltaic text of a file, a literate page's translation as the caller
makes it (the language server already holds it), parses it, asks Lattice for the rows in
scope as `check` does, walks every function with `hinting` set to collect the candidates,
and keeps the eligible ones. Their spans are into that text, whose code lines sit at the
page's line indices, so a line and column found in it is one in the page.
`par_hint_diagnostics` turns them into diagnostics coded `VLT1007`.

```voltaic
pub PAR_HINT_MESSAGE : &str = "this comprehension can run in parallel: its body may only `panic`, and everything it reads is sendable"
pub PAR_HINT_HELP : &str = "write `par` before the `[` to run it on several threads; it may run faster for large inputs: the compiler proves it safe, not faster (doc 141 §8)"

SMALL : u64 = 1000
SENDABLE_LEAVES : [&str; 18] = ["i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize", "f32", "f64", "bool", "char", "String", "str"]
SENDABLE_WRAPPERS : [&str; 4] = ["Vec", "Box", "Option", "Result"]

pub par_hints : &Path -> &str -> Vec Span
par_hints path source =
  | voltaic_parser.parse_source source is Ok parsed =
    | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
      program = parsed
      crate.settle_members_at (&mut program) path
      imported = crate.dependency_signatures (&program) path
      query    = Query.importing (&program) (&imported)
      scope    = voltaic_lattice.row_scope query.report.definitions.as_slice! query.report.unions.as_slice! (&program) (&query.outcome)
      plan = Plan
        known: scope.0
        parameters: RefCell.new $ Vec.new!
        probing: false
        hinting: true
        refused: RefCell.new $ Vec.new!
        candidates: RefCell.new $ Vec.new!
      walk_functions (&mut program) plan $ scope.1.as_slice!
      found          = plan.candidates.into_inner!
      out : Vec Span = ((found.iter!.filter (c -> eligible (&query) (&program) tokens.as_slice! c)).map (c -> c.span)).collect!
      out.sort!
      out.dedup!
      out
    | _                                                                                                  = Vec.new!
  | _                                               = Vec.new!

pub par_hint_diagnostics : &Path -> &str -> Vec voltaic_diag.Diagnostic
par_hint_diagnostics path source =
  shown = path.display!.to_string!
  ((par_hints path source).into_iter!.map (span -> voltaic_diag.Diagnostic
    code: voltaic_diag.DiagnosticCode.from Code.ParallelEligible
    severity: voltaic_diag.Severity.Warning
    message: PAR_HINT_MESSAGE.to_string!
    span: span
    related: Vec.new!
    notes: Vec.new!
    help: Some $ PAR_HINT_HELP.to_string!
    path: shown.clone!
    source: source.to_string!)).collect!
```

`eligible` asks the three questions of one candidate. Lattice records no type inside a
comprehension (the comprehension itself is one expression whose type it leaves open), so
the element's type is read structurally by `element_type`, from what Lattice does know: a
literal is a primitive, an operator's result is its left operand's type or `bool`, a call of
a function of this file is that function's result type, a name the comprehension draws is
the element type of its source, and any other name is the solved type of its binder outside
the comprehension. Anything else has no known type, and the hint is withheld.
`captures_sendable` reads the identifiers inside the comprehension from the tokens: each
one not after a `.`, not drawn by the comprehension, and bound outside it as a local is a
capture, and its solved type must be known-sendable. A top-level definition is not a
capture, and a name with no binder (a function from a dependency, a constructor) captures
nothing.

```voltaic
eligible : &Query -> &Program -> &[voltaic_lexer.Token] -> &ParCandidate -> bool
eligible query program tokens candidate =
  | trivial candidate = false
  | _                 =
    drawn = drawn_names tokens candidate
    | (element_type query candidate drawn.as_slice! $ &candidate.element) is Some element = sendable program (&element) 0 and captures_sendable query program tokens candidate drawn.as_slice!
    | _                                                                                   = false

drawn_names : &[voltaic_lexer.Token] -> &ParCandidate -> Vec String
drawn_names tokens candidate =
  out : Vec String = Vec.new!
  it = candidate.qualifiers.iter!
  loop
    Some q = it.next! else break
    | q is Qualifier.Draw { pattern, .. } =
      at = pattern.span!
      out.extend (((tokens.iter!.filter (t -> at.0 <= t.span.0 and t.span.1 <= at.1)).filter_map (t -> ident_text $ &t.kind)).map (name -> name.to_string!))
  out

ident_text : &voltaic_lexer.TokenKind -> Option (&str)
ident_text (voltaic_lexer.TokenKind.Ident name) = Some $ name.as_str!
ident_text _ = None

element_type : &Query -> &ParCandidate -> &[String] -> &Expr -> Option Ty
element_type query candidate drawn e =
  | e is Expr.Num { .. }                                = Some $ Ty.applied "i64" Vec.new!
  | e is Expr.Bool { .. }                               = Some $ Ty.applied "bool" Vec.new!
  | e is Expr.Char { .. }                               = Some $ Ty.applied "char" Vec.new!
  | e is Expr.StrLit { .. }                             = Some $ Ty.applied "String" Vec.new!
  | e is Expr.Paren { inner, .. }                       = element_type query candidate drawn inner
  | e is Expr.Binary { op, .. } and compares (*op)      = Some $ Ty.applied "bool" Vec.new!
  | e is Expr.Binary { op, lhs, .. } and computes (*op) = element_type query candidate drawn lhs
  | e is Expr.Ident id and drawn.contains (&id.text)    = ~drawn_type query candidate $ &id.text
  | e is Expr.Ident id                                  = ~outside_type query candidate $ &id.text
  | e is Expr.Call { callee, .. }                       = called_type query candidate callee
  | e is Expr.Tuple { items, .. }                       =
    parts : Option (Vec Ty) = (items.iter!.map (item -> element_type query candidate drawn item)).collect!
    parts.map (args -> Ty.applied voltaic_lattice.TUPLE args)
  | _                                                   = None

compares : BinaryOp -> bool
compares op = op is BinaryOp.Eq or BinaryOp.Ne or BinaryOp.Lt or BinaryOp.Gt or BinaryOp.Le or BinaryOp.Ge or BinaryOp.And or BinaryOp.Or

computes : BinaryOp -> bool
computes op = op is BinaryOp.Add or BinaryOp.Sub or BinaryOp.Mul or BinaryOp.Div or BinaryOp.Rem or BinaryOp.BitAnd or BinaryOp.BitOr or BinaryOp.BitXor
```

`drawn_type` is the element type of the source a name is drawn from: a range draws
numbers, and a local source draws its collection's element type (`Ty::drawn`, through a
reference). A pattern that binds several names (`binds_only` asks for a plain binder), and
any other source, has no known type.
`outside_type` is the solved type of the binder a name has where the comprehension starts,
and `called_type` the result type of a function of this file the element calls.

```voltaic
drawn_type : &Query -> &ParCandidate -> &str -> Option Ty
drawn_type query candidate name = 'done
  it = candidate.qualifiers.iter!
  loop
    Some q = it.next! else break
    | q is Qualifier.Draw { pattern, source } =
      | not (binds_only pattern name) = ()
      | _                             =
        | source is Expr.Binary { op, .. } and (*op == BinaryOp.Range or *op == BinaryOp.RangeInclusive) =
          break 'done Some $ Ty.applied "i64" Vec.new!

        | source is Expr.Ident held =
          whole = (~outside_type query candidate $ &held.text)?
          break 'done ~whole.drawn!
        break 'done None
  None

binds_only : &voltaic_ast.Pattern -> &str -> bool
binds_only (voltaic_ast.Pattern.Binding binder) name = binder.text == name
binds_only _ _ = false

outside_type : &Query -> &ParCandidate -> &str -> Option Ty
outside_type query candidate name =
  named = query.scope_at candidate.span.0
  found = named.iter!.find (n -> n.name == name)
  | found.site == Site.Defined = None
  | _                          = (query.type_at found.span.0).map (typing -> typing.ty)

called_type : &Query -> &ParCandidate -> &Expr -> Option Ty
called_type query candidate callee = 'done
  | callee is Expr.Ident id =
    named  = query.scope_at candidate.span.0
    found  = named.iter!.find (n -> n.name == id.text and n.site == Site.Defined)
    solved = query.type_at found.span.0
    ty     = solved.ty
    loop
      | not ty.is_arrow! =
        break 'done Some ty
      Ty.Con {
        args,
        ..
      } = ty.clone! else break 'done None
      ty = args[1].clone!
  | _                       = None

captures_sendable : &Query -> &Program -> &[voltaic_lexer.Token] -> &ParCandidate -> &[String] -> bool
captures_sendable query program tokens candidate drawn = 'done
  inside = candidate.span
  named  = query.scope_at inside.0
  it = tokens.iter!.enumerate!
  loop
    Some pair = it.next! else break
    token     = pair.1
    after_dot = pair.0 > 0 and tokens[pair.0 - 1].kind == voltaic_lexer.TokenKind.Dot
    | token.span.0 < inside.0 or token.span.1 > inside.1 or after_dot = ()
    | (ident_text $ &token.kind) is Some name                         =
      | drawn.contains (&name.to_string!)                    = ()
      | named.iter!.find (n -> n.name == name) is Some found =
        | found.site == Site.Defined = ()
        | _                          =
          Some typing = query.type_at found.span.0 else break 'done false
          | not (sendable program (&typing.ty) 0) =
            break 'done false
  true
```

`sendable` is the known-sendable reading of a solved type, and `sendable_data` (through
`data_of`) and
`sendable_text` of a `data` of this file, whose fields are type text: every name in a
field's type must itself be known-sendable. The depth bounds a recursive `data`, which is
withheld rather than chased.

```voltaic
sendable : &Program -> &Ty -> usize -> bool
sendable program ty depth = 'done
  | depth > 8 = false
  | _         =
    | ty is Ty.Nil = true
    | _            =
      Ty.Con {
        name,
        args,
      } = ty else break 'done false
      | args.is_empty! and SENDABLE_LEAVES.contains (&name.as_str!)                                = true
      | SENDABLE_WRAPPERS.contains (&name.as_str!) or name == voltaic_lattice.TUPLE or name == "&" = args.iter!.all (a -> sendable program a $ depth + 1)
      | args.is_empty!                                                                             = sendable_data program name $ depth + 1
      | _                                                                                          = false

sendable_data : &Program -> &str -> usize -> bool
sendable_data program name depth =
  | (program.items.iter!.filter_map data_of).find (d -> d.name.text == name) is Some decl =
    | not decl.generics.is_empty! or not decl.params.is_empty! or decl.is_union = false
    | _                                                                         = decl.constructors.iter!.all (c -> fields_sendable program (&c.fields) depth)
  | _                                                                                     = false

data_of : &Item -> Option (&voltaic_ast.DataDecl)
data_of (Item.Data d) = Some d
data_of _             = None

fields_sendable : &Program -> &voltaic_ast.ConstructorFields -> usize -> bool
fields_sendable program (voltaic_ast.ConstructorFields.Tuple types) depth = types.iter!.all (t -> sendable_text program (&t.text) depth)
fields_sendable program (voltaic_ast.ConstructorFields.Record named) depth = named.iter!.all (f -> sendable_text program (&f.ty.text) depth)
fields_sendable _ _ _ = true

sendable_text : &Program -> &str -> usize -> bool
sendable_text program text depth = 'done
  | depth > 8 = false
  | _         =
    it = (text.split not_word_char).filter (w -> not w.is_empty!)
    loop
      Some word = it.next! else break
      known = SENDABLE_LEAVES.contains (&word) or SENDABLE_WRAPPERS.contains (&word) or sendable_data program word (depth + 1)
      | not known =
        break 'done false
    true

not_word_char : char -> bool
not_word_char c = not (c.is_alphanumeric! or c == '_')
```

`trivial` is the cheapness rule: no call in the body or a guard, and every source a small
literal. `no_call` admits literals, names, operators, fields, tuples and a constructor's
application, and nothing else; `small_source` a literal list or a range with literal bounds
under `SMALL` elements apart.

```voltaic
trivial : &ParCandidate -> bool
trivial candidate = no_call (&candidate.element) and candidate.qualifiers.iter!.all small_qualifier

small_qualifier : &Qualifier -> bool
small_qualifier q =
  | q is Qualifier.Guard e             = no_call e
  | q is Qualifier.Draw { source, .. } = small_source source

no_call : &Expr -> bool
no_call e =
  | e is Expr.Ident _ or Expr.Num { .. } or Expr.Bool { .. } or Expr.Char { .. } or Expr.StrLit { .. } = true
  | e is Expr.Binary { lhs, rhs, .. }                                                                  = no_call lhs and no_call rhs
  | e is Expr.Unary { operand, .. }                                                                    = no_call operand
  | e is Expr.Paren { inner, .. }                                                                      = no_call inner
  | e is Expr.Field { recv, .. }                                                                       = no_call recv
  | e is Expr.Tuple { items, .. }                                                                      = items.iter!.all no_call
  | e is Expr.Call { callee, args, .. }                                                                = names_a_constructor callee and args.iter!.all no_call
  | _                                                                                                  = false

names_a_constructor : &Expr -> bool
names_a_constructor (Expr.Ident id) = id.text.chars!.next!.is_some_and (c -> c.is_uppercase!)
names_a_constructor _ = false

small_source : &Expr -> bool
small_source e =
  | e is Expr.List { items, .. }                           = items.len! as u64 < SMALL and items.iter!.all no_call
  | e is Expr.Paren { inner, .. }                          = small_source inner
  | e is Expr.Binary { op, lhs, rhs, .. } and op.is_range! = literal_bounds lhs rhs
  | _                                                      = false

literal_bounds : &Expr -> &Expr -> bool
literal_bounds low high =
  | literal_number low is Some from =
    | literal_number high is Some upto = upto >= from and upto - from < SMALL
    | _                                = false
  | _                               = false

literal_number : &Expr -> Option u64
literal_number e =
  | e is Expr.Num { text, .. } = (text.replace "_" "").parse!.ok!
  | _                          = None
```
