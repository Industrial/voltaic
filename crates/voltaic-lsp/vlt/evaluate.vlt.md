# What inline evaluation evaluates

Inline evaluation shows the value of a binding beside it in the editor. This module
decides what can be evaluated and whether it may run on save; it runs nothing.
[`evaluations`](evaluations.vlt.md) runs the candidates and keeps their outcomes. What
counts as a candidate is [doc 113 §2](<../../../docs/113 - 115 - Inline Evaluation.md#2-what-is-evaluated>), the gate that lets one
run on save is [§3](<../../../docs/113 - 115 - Inline Evaluation.md#3-the-purity-gate>), and the expressions inside a body are
[§7](<../../../docs/113 - 115 - Inline Evaluation.md#7-a-closed-binding-inside-a-body-slice-2>).

```voltaic
import std.hash.{DefaultHasher, Hash, Hasher}

import voltaic_ast.{Block, Clause, ClauseBody, Expr, FnDecl, Item, Program, Span, Stmt}
import voltaic_lattice.{Query, Site, Ty}
import voltaic_lexer.{Keyword, Token, TokenKind}
```

`LIMIT` is the width of a value shown in a hint. `PRIMITIVES` are the path heads that
do not count as reaching outside the file.

```voltaic
pub(crate) LIMIT : usize = 80
pub(crate) PRIMITIVES : &[&str] = &["std", "core", "alloc", "i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize", "f32", "f64", "bool", "char", "str"]
```

A `Candidate` is one binding that can be evaluated: its name, its item's span, the
offset its hint is shown at, the cache key of its outcome, whether it runs on save, and,
for an expression inside a body, the binding that hoists it to the top level.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Candidate
  pub(crate) name    String
  pub(crate) item    Span
  pub(crate) at      usize
  pub(crate) key     u64
  pub(crate) auto    bool
  pub(crate) hoisted String
```

An `Outcome` is what an evaluation answered: a value with its type, a type alone when
the value has no `Debug`, a failure with its message, or the time limit. `label` is the
short form shown in a hint and `full` the long form shown in its tooltip and in hover.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Outcome
  = Shown String String
  | Typed String
  | Failed String
  | TimedOut

  pub(crate) label : String
  label =
    | it is Outcome.Shown _ value = format "⇒ {(cut value)}"
    | it is Outcome.Typed ty      = format "⇒ : {ty}"
    | it is Outcome.Failed _      = "⇒ failed".to_string!
    | it is Outcome.TimedOut      = "⇒ timed out".to_string!

  pub(crate) full : String
  full =
    | it is Outcome.Shown ty value = format "⇒ {value} : {ty}"
    | it is Outcome.Typed ty       = format "⇒ : {ty}, which has no `Debug`, so only its type is shown"
    | it is Outcome.Failed message = format "⇒ failed:\n{message}"
    | it is Outcome.TimedOut       = "⇒ timed out: the evaluation did not finish within its time limit".to_string!
```

`cut` flattens a value to one line and shortens it to `LIMIT` characters with an
ellipsis.

```voltaic
pub(crate) cut : &str -> String
cut text =
  flat = text.replace '\n' " "
  | flat.chars!.count! <= LIMIT = flat
  | _                           =
    kept : String = (flat.chars!.take (LIMIT - 1)).collect!
    format "{kept}…"

test "a short value is shown whole"
  assert_eq (Outcome.Shown "i32".to_string! "55".to_string!).label! "⇒ 55"

test "a long value is cut to eighty characters"
  long  = "x".repeat 200
  label = (Outcome.Shown "String".to_string! long).label!
  @voltaic::allow unwrap
  shown = .expect "the label carries the arrow" $ label.strip_prefix "⇒ "
  assert_eq (shown.chars!.count!) LIMIT
  assert $ shown.ends_with '…'

test "a type with no Debug shows only its type"
  assert_eq (Outcome.Typed $ "Opaque".to_string!).label! "⇒ : Opaque"
```

`read_output` reads what `voltaic eval` printed. The last line beginning `- : ` carries
the type, with any effect row after ` ! ` dropped, and the lines after it are the value.
No such line is a failure, and nothing after it is a type with no value.

```voltaic
pub(crate) read_output : &str -> Outcome
read_output text =
  lines : Vec (&str) = text.lines!.collect!
  | lines.iter!.rposition (line -> line.starts_with "- : ") is Some at =
    head = (lines[at].get (4..lines[at].len!)).unwrap_or ""
    ty   = (head.split " ! ").next!.unwrap_or head
    rest = (lines.get (at + 1..lines.len!)).unwrap_or (&[])
    | rest.is_empty! = Outcome.Typed $ ty.to_string!
    | _              = Outcome.Shown ty.to_string! (rest.join "\n")
  | _                                                                  = Outcome.Failed $ text.trim!.to_string!

test "an answer with a value"
  assert_eq (read_output "- : Option<i32> ! none\nSome(1)\n") (Outcome.Shown "Option<i32>".to_string! "Some(1)".to_string!)

test "an answer with no Debug"
  assert_eq (read_output "- : Opaque\n") (Outcome.Typed $ "Opaque".to_string!)

test "output before the answer is not the answer"
  assert_eq (read_output "- : noise\n- : i32\n7\n") (Outcome.Shown "i32".to_string! "7".to_string!)

test "no judgement is a failure"
  assert_eq (read_output "error: nothing\n") (Outcome.Failed $ "error: nothing".to_string!)
```

`candidates` lists every candidate of a document. For each top-level binding that
`bound` accepts, it follows the binding's closure through the file's other top-level
names, and hashes into its key the binding's name, the file's unnamed items, the
`Cargo.lock` it builds against, and either the binding's Merkle hash from the driver or
the text of everything it reaches. It runs on save only when it is pure, nothing it
reaches holds `rust` or `unsafe` or reaches a dependency, and the file does not import
from its own crate. The expressions inside bodies follow, from `inner`.

```voltaic
pub(crate) candidates : &str -> &str -> Vec Candidate
candidates source lock =
  | voltaic_parser.parse_source source is Ok parsed =
    | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok toks =
      program = parsed
      voltaic_driver.settle_members $ &mut program
      query   = Query.of $ &program
      defined = named $ &program
      ambient = surrounding (&program) (&toks) source
      imports = imported $ &program
      sealed  = program.items.iter!.any imports_its_crate
      hashes  = (voltaic_driver.hash_source (Path.new "document.vlt") source).unwrap_or_default!
      found   = Vec.new!
      it = program.items.iter!
      loop
        Some item = it.next! else break
        | (bound item $ &query) is Some binding =
          reached    = closure defined (&toks) binding.1
          mut hasher = DefaultHasher.new!
          binding.0.hash (&mut hasher)
          ambient.0.hash (&mut hasher)
          lock.hash (&mut hasher)
          merkle = hashes.iter!.find (h -> h.name == binding.0)
          | merkle is Some h = h.hash.hash (&mut hasher)
          mut escaped = ambient.1
          mut foreign = false
          each = reached.iter!
          loop
            Some span = each.next! else break
            | merkle.is_none!                       = ((source.get (span.0..span.1)).unwrap_or "").hash (&mut hasher)
            | escapes (&toks) $ *span               =
              escaped = true
            | reaches_out (&toks) (*span) $ imports =
              foreign = true
          found.push (Candidate
            name: binding.0.clone!
            item: binding.1
            at: equation_end source (&binding.0) binding.1
            key: hasher.finish!
            auto: binding.2 and not escaped and not foreign and not sealed
            hoisted: String.new!)
      found.extend (inner (&program) (&query) (&toks) source defined.as_slice! (&ambient.0) lock)
      found
    | _                                                                                                = Vec.new!
  | _                                               = Vec.new!
```

`inner` walks each top-level function's equations and offers three kinds of
expression: the result of an equation with parameters, each single-name binding in a
body, and each sub-expression of a statement or a guard's result. Each is hoisted to a
top-level binding of its own and is evaluated only when asked.

```voltaic
inner : &Program -> &Query -> &[Token] -> &str -> &[(String, Span)] -> &str -> &str -> Vec Candidate
inner program query toks source defined ambient lock =
  found = Vec.new!
  items = program.items.iter!
  loop
    Some item = items.next! else break
    | item is Item.Fn decl =
      | decl.owner.is_some! or decl.member = ()
      | _                                  =
        returned = returned_type decl query
        clauses = decl.clauses.iter!
        loop
          Some clause = clauses.next! else break
          | tail_of clause returned.as_ref! query toks source defined is Some lifted = found.push (candidate lifted.0 lifted.1 toks source defined ambient lock)
          stmts = (statements $ clause_blocks clause).into_iter!
          loop
            Some stmt = stmts.next! else break
            | hoistable stmt query toks source defined is Some lifted = found.push (candidate lifted stmt.span toks source defined ambient lock)
          mut seen : Vec Span = Vec.new!
          parts = (parts_of clause).into_iter!
          loop
            Some part = parts.next! else break
            bare = unwrapped part
            | seen.contains (&bare.span!) = ()
            | _                           =
              seen.push bare.span!
              | part_hoist bare query toks source defined is Some lifted = found.push (Candidate
                at: part.span!.1
                ...candidate lifted part.span! toks source defined ambient lock)
  found
```

`parts_of` and the three helpers after it collect the sub-expressions of an equation:
the result of each guarded arm and every operand, argument, receiver and branch inside
each statement. `unwrapped` sees through parentheses.

```voltaic
parts_of : &Clause -> Vec (&Expr)
parts_of clause =
  mut found = Vec.new!
  | &clause.body is ClauseBody.Guarded arms =
    each = arms.iter!
    loop
      Some arm = each.next! else break
      tail_into (&arm.body) $ found
  stmts = (statements $ clause_blocks clause).into_iter!
  loop
    Some stmt = stmts.next! else break
    parts_into (&stmt.expr) $ found
  found

tail_into : &'a Block -> &mut Vec (&'a Expr) -> ()
tail_into block found =
  | block.stmts.last! is Some stmt = found.push (&stmt.expr)

parts_into : &'a Expr -> &mut Vec (&'a Expr) -> ()
parts_into e found =
  | e is Expr.Paren { inner, .. } or Expr.Try { inner, .. } or Expr.Unary { operand = inner, .. } or Expr.Field { recv = inner, .. } or Expr.Ascribe { inner, .. } or Expr.Cast { inner, .. } = parts_into inner found
  | e is Expr.Binding b                                                                                                                                                                       = parts_into (&b.value) found
  | e is Expr.Binary { lhs, rhs, .. }                                                                                                                                                         =
    parts_into lhs found
    parts_into rhs found
  | e is Expr.Call { callee, args, .. }                                                                                                                                                       =
    parts_into callee found
    arguments_into args.as_slice! found
  | e is Expr.Dot { recv, args, .. }                                                                                                                                                          =
    parts_into recv found
    arguments_into args.as_slice! found
  | e is Expr.Case { scrutinee, arms, .. }                                                                                                                                                    =
    parts_into scrutinee found
    each = arms.iter!
    loop
      Some arm = each.next! else break
      found.push (&arm.body)
      parts_into (&arm.body) found
  | e is Expr.Ladder { rows, .. }                                                                                                                                                             =
    each = rows.iter!
    loop
      Some row = each.next! else break
      tail_into (&row.body) found
  | e is Expr.If { then_block, r#otherwise, .. }                                                                                                                                              =
    tail_into then_block found
    | r#otherwise is Some other = tail_into other found
  | _                                                                                                                                                                                         = ()

arguments_into : &'a [Expr] -> &mut Vec (&'a Expr) -> ()
arguments_into args found =
  each = args.iter!
  loop
    Some arg = each.next! else break
    found.push arg
    parts_into arg found

unwrapped : &Expr -> &Expr
unwrapped (Expr.Paren { inner, .. }) = unwrapped inner
unwrapped e = e
```

`part_hoist` hoists one sub-expression that fits on a line, naming it after its line
and column.

```voltaic
part_hoist : &Expr -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option (String, Span, String)
part_hoist e query toks source defined =
  | opaque e = None
  | _        =
    span = e.span!
    text = source.get (span.0..span.1)
    | text.contains '\n' = None
    | _                  =
      ty   = query.type_of span
      line = (((source.get (0..span.0)).unwrap_or "").matches '\n').count! + 1
      name = format "evaluated_{line}_{(column source span.0) + 1}"
      hoist_as (name, span.0) span (&ty) query toks source defined
```

`tail_of` hoists an equation's final expression when the function's result type is
known.

```voltaic
tail_of : &Clause -> Option (&Ty) -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option ((String, Span, String), Span)
tail_of clause returned query toks source defined =
  body = clause.body.plain!?
  last = body.stmts.last!
  ty   = returned?
  | opaque $ &last.expr = None
  | _                   =
    lifted = hoist last.span.0 last.expr.span! ty query toks source defined
    Some (lifted, last.span)
```

`candidate` makes the `Candidate` for a hoisted expression, keyed by its name, its
hoisted text, the file's unnamed items, the lock, and the text it reaches. Its hint goes
at the end of its first line.

```voltaic
candidate : (String, Span, String) -> Span -> &[Token] -> &str -> &[(String, Span)] -> &str -> &str -> Candidate
candidate lifted item toks source defined ambient lock =
  hasher = DefaultHasher.new!
  lifted.0.hash (&mut hasher)
  lifted.2.hash (&mut hasher)
  ambient.hash (&mut hasher)
  lock.hash (&mut hasher)
  reached = (closure defined toks lifted.1).into_iter!
  loop
    Some span = reached.next! else break
    ((source.get (span.0..span.1)).unwrap_or "").hash (&mut hasher)
  Candidate
    name: lifted.0
    item: item
    at: line_end source item.0
    key: hasher.finish!
    auto: false
    hoisted: lifted.2
```

`clause_blocks` and `statements` list every statement of an equation, nested blocks
included, in source order.

```voltaic
clause_blocks : &Clause -> Vec (&Block)
clause_blocks clause =
  | &clause.body is ClauseBody.Plain block  = vec block
  | &clause.body is ClauseBody.Guarded arms = (arms.iter!.map (a -> &a.body)).collect!

statements : Vec (&Block) -> Vec (&Stmt)
statements blocks =
  found : Vec (&Stmt) = Vec.new!
  pending             = blocks
  loop
    Some block = pending.pop! else break
    each = block.stmts.iter!
    loop
      Some stmt = each.next! else break
      found.push stmt
      pending.extend stmt.expr.statement_blocks!
      | &stmt.expr is Expr.Ladder { rows, .. } = pending.extend (rows.iter!.map (r -> &r.body))
  found.sort_by_key (s -> s.span.0)
  found
```

`opaque` is true for an expression with nothing to show: a statement form, a literal
or a name, or a block, ladder, case, `rust` or `unsafe` block, or verbatim macro.

```voltaic
opaque : &Expr -> bool
opaque e =
  | e.is_statement_form!                                                                                                                                               = true
  | e is Expr.Num { .. } or Expr.Quantity { .. } or Expr.StrLit { .. } or Expr.Bool { .. } or Expr.Char { .. } or Expr.Unit { .. } or Expr.Ident _ or Expr.Path { .. } = true
  | e is Expr.Block { .. } or Expr.Ladder { .. } or Expr.Case { .. } or Expr.RustHatch { .. } or Expr.UnsafeBlock { .. } or Expr.MacroVerbatim { .. }                  = true
  | _                                                                                                                                                                  = false
```

`returned_type` is a function's judged type with one arrow peeled per parameter.

```voltaic
returned_type : &FnDecl -> &Query -> Option Ty
returned_type decl query =
  | decl.sig.params.is_empty! = None
  | _                         =
    inferred = query.report.definitions.iter!.find (d -> d.span == decl.span and d.owner.is_none!)
    ty       = inferred.judged $ &query.outcome
    peeled ty decl.sig.params.len!

peeled : Ty -> usize -> Option Ty
peeled ty arrows =
  | arrows == 0                = Some ty
  | &ty is Ty.Con { args, .. } =
    | ty.is_arrow! = peeled args[1].clone! $ arrows - 1
    | _            = None
  | _                          = None
```

`hoistable` accepts a binding of exactly one name, not `mut` and with no `else`, whose
type Lattice knows. `hoist` names it after its line.

```voltaic
hoistable : &Stmt -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option (String, Span, String)
hoistable stmt query toks source defined =
  | &stmt.expr is Expr.Binding b =
    binders = b.pattern.binders!
    | binders.len! != 1 or b.is_mut or b.r#otherwise.is_some! = None
    | _                                                       =
      typed = query.type_at stmt.span.0
      | typed.name != binders[0] = None
      | _                        = hoist stmt.span.0 b.value.span! (&typed.ty) query toks source defined
  | _                            = None

hoist : usize -> Span -> &Ty -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option (String, Span, String)
hoist start rhs ty query toks source defined =
  line = (((source.get (0..start)).unwrap_or "").matches '\n').count! + 1
  hoist_as (format "evaluated_{line}", start) rhs ty query toks source defined
```

`hoist_as` writes the hoisted binding, `name : type` and `name =` with the expression
under it. It declines a type with holes, an expression that names a local or holds
`rust`, or a name the file already defines.

```voltaic
hoist_as : (String, usize) -> Span -> &Ty -> &Query -> &[Token] -> &str -> &[(String, Span)] -> Option (String, Span, String)
hoist_as named rhs ty query toks source defined =
  name = named.0
  text = source.get (rhs.0..rhs.1)
  | not ty.holes!.is_empty! = None
  | _                       =
    locals : Vec String = (((query.scope_at rhs.0).into_iter!.filter (n -> n.site != Site.Defined)).map (n -> n.name)).collect!
    | names_any toks rhs locals.as_slice! or escapes toks rhs or defined.iter!.any (d -> d.0 == name) = None
    | _                                                                                               =
      shown = surface ty
      body  = reindented source named.1 rhs.0 text
      Some (name.clone!, rhs, format "\n{name} : {shown}\n{name} =\n  {body}\n")
```

`reindented` moves a multi-line expression's continuation lines to sit under the
hoisted binding at the depth they had, and `column` is an offset's column.

```voltaic
reindented : &str -> usize -> usize -> &str -> String
reindented source start from text =
  between = (source.get (start..from)).unwrap_or ""
  base =
    | between.contains '\n' = column source from
    | _                     = column source start
  out = String.new!
  lines = text.lines!.enumerate!
  loop
    Some pair = lines.next! else break
    line = pair.1
    | pair.0 == 0 =
      out.push_str line
      ()
    | _           =
      out.push '\n'
      | line.trim!.is_empty! = ()
      | _                    =
        kept = line.len! - line.trim_start!.len!
        out.push_str (&" ".repeat (kept.saturating_sub base + 2))
        out.push_str line.trim_start!
  out

column : &str -> usize -> usize
column source at =
  before = (source.get (0..at)).unwrap_or ""
  at - (before.rfind '\n').map_or 0 (+ 1)

test "a continuation keeps its depth below the hoisted line"
  source = "f n =\n  total = base\n    + 2\n"
  start  = 8
  from   = 16
  assert_eq (reindented source start from "base\n    + 2") "base\n    + 2"
```

`surface` writes a Lattice type the way Voltaic spells it, `Option (Vec u64)` and
`&str`, and declines a function type. `argument` parenthesises a type with a space in it.

```voltaic
pub(crate) surface : &Ty -> Option String
surface ty =
  | ty is Ty.Nil                                                                                          = Some $ "()".to_string!
  | ty is Ty.Con { name, .. } and name == voltaic_lattice.ARROW                                           = None
  | ty is Ty.Con { name, args, .. } and (name == "&" or name == "&mut") and args.len! == 1                =
    inner = surface $ &args[0]
    separator =
      | name == "&mut" = " "
      | _              = ""
    Some $ format "{name}{separator}{(argument (&inner))}"
  | ty is Ty.Con { name, args, .. } and name == voltaic_lattice.TUPLE                                     =
    shown : Option (Vec String) = (args.iter!.map surface).collect!
    parts = shown?
    | parts.len! == 1 = Some $ format "({parts[0]},)"
    | _               = Some $ format "({(parts.join ", ")})"
  | ty is Ty.Con { name, args, .. } and name.chars!.all (c -> c.is_alphanumeric! or c == '_' or c == ':') =
    shown : Option (Vec String) = (args.iter!.map surface).collect!
    parts = shown?
    | parts.is_empty! = Some $ name.clone!
    | _               =
      words : Vec String = (parts.iter!.map (p -> argument p)).collect!
      Some $ format "{name} {(words.join " ")}"
  | _                                                                                                     = None

argument : &str -> String
argument text =
  | text.contains ' ' and not text.starts_with '(' = format "({text})"
  | _                                              = text.to_string!

test "a type is written the way Voltaic spells it"
  u64s = Ty.applied "Vec" (vec $ Ty.named "u64")
  assert_eq (surface $ &u64s) (Some $ "Vec u64".to_string!)
  nested = Ty.applied "Option" (vec $ u64s.clone!)
  assert_eq (surface $ &nested) (Some $ "Option (Vec u64)".to_string!)
  assert_eq (surface $ &Ty.applied "&" (vec $ Ty.named "str")) (Some $ "&str".to_string!)
  assert_eq (surface $ &Ty.applied voltaic_lattice.ARROW (vec (Ty.named "u8") (Ty.named "u8"))) None
```

`names_any` is true when a span names any of the given words, not counting a field
after a `.`. `line_end` is the end of the line an offset is on.

```voltaic
names_any : &[Token] -> Span -> &[String] -> bool
names_any toks span names = (0..toks.len!).any (i -> named_at toks span names i)

named_at : &[Token] -> Span -> &[String] -> usize -> bool
named_at toks span names i =
  tok       = &toks[i]
  after_dot = i > 0 and toks[i - 1].kind == TokenKind.Dot
  | not inside span tok or after_dot = false
  | _                                = (word_of tok).is_some_and (word -> names.contains (&word))

line_end : &str -> usize -> usize
line_end source from =
  rest = (source.get (from..source.len!)).unwrap_or ""
  from + (rest.find '\n').unwrap_or rest.len!
```

`bound` accepts a top-level `const`, which is pure, or a top-level function with no
parameters that is not `main` or a member; `judged` refuses one whose type is an arrow
and says whether its row allows only `fail` and `none`.

```voltaic
bound : &Item -> &Query -> Option (String, Span, bool)
bound item query =
  | item is Item.Const decl and decl.owner.is_none!                                                                                                                                     = Some (decl.name.text.clone!, decl.span, true)
  | item is Item.Fn decl and decl.owner.is_none! and not decl.member and decl.name.text != "main" and not decl.clauses.is_empty! and decl.clauses.iter!.all (c -> c.patterns.is_empty!) = judged decl query
  | _                                                                                                                                                                                   = None

judged : &FnDecl -> &Query -> Option (String, Span, bool)
judged decl query =
  inferred = query.report.definitions.iter!.find (d -> d.span == decl.span and d.owner.is_none!)
  | (inferred.judged (&query.outcome)).is_arrow! = None
  | _                                            =
    effects = inferred.row.effects!
    pure    = inferred.row.variables!.is_empty! and effects.iter!.all (e -> e.is_fallible!)
    Some (decl.name.text.clone!, decl.span, pure)
```

`named_of` names a top-level item, and `named` lists the file's named items with
their spans.

```voltaic
named_of : &Item -> Option String
named_of item =
  | item is Item.Fn decl and decl.owner.is_none! and not decl.member = Some $ decl.name.text.clone!
  | item is Item.Const decl                                          = Some $ decl.name.text.clone!
  | item is Item.Data decl                                           = Some $ decl.name.text.clone!
  | item is Item.Type decl                                           = Some $ decl.name.text.clone!
  | item is Item.Class decl                                          = Some $ decl.name.text.clone!
  | item is Item.Errors decl                                         = Some $ decl.name.text.clone!
  | item is Item.Module decl                                         = Some $ decl.name.text.clone!
  | item is Item.PatternSynonym decl                                 = Some $ decl.name.text.clone!
  | item is Item.UnitDecl decl                                       = Some $ decl.name.text.clone!
  | _                                                                = None

named : &Program -> Vec (String, Span)
named program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | named_of item is Some name = found.push (name, item.span!)
  found
```

`surrounding` gathers the text of the file's unnamed items, leaving out tests and
`main`, and says whether any holds `rust`, `unsafe` or an `extern` block.

```voltaic
surrounding : &Program -> &[Token] -> &str -> (String, bool)
surrounding program toks source =
  text    = String.new!
  escaped = false
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | (named_of item).is_some!                          = ()
    | item is Item.Test _                               = ()
    | item is Item.Fn decl and decl.name.text == "main" = ()
    | _                                                 =
      | item is Item.InlineRust _ or Item.Extern _ =
        escaped = true
      span = item.span!
      text.push_str ((source.get (span.0..span.1)).unwrap_or "")
      text.push '\n'
      | escapes toks span =
        escaped = true
  (text, escaped)
```

`imported` lists the words of every import that is not from `std`, `core` or `alloc`,
and `imports_its_crate` is true for an import from `crate`, `super` or `self`.

```voltaic
imported : &Program -> Vec String
imported program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl =
      words : Vec String = (((decl.path.split not_word).filter (w -> not w.is_empty!)).map str.to_string).collect!
      root = words.first!.cloned!.unwrap_or_default!
      | not (root == "std" or root == "core" or root == "alloc") =
        found.extend words
        | &decl.alias is Some alias = found.push alias.text.clone!
  found

imports_its_crate : &Item -> bool
imports_its_crate (Item.Import decl) = (decl.path.split not_word).next!.is_some_and (root -> root == "crate" or root == "super" or root == "self")
imports_its_crate _ = false

not_word : char -> bool
not_word c = not (c.is_alphanumeric! or c == '_')
```

The token tests: `inside` a span, `word_of` an identifier, the words `mentioned` in a
span, and whether a span `escapes` through `rust` or `unsafe`. `reaches_out` is true
when a span names an imported word, or starts a lowercase path that is not a primitive.

```voltaic
inside : Span -> &Token -> bool
inside span tok = span.0 <= tok.span.0 and tok.span.1 <= span.1

word_of : &Token -> Option String
word_of tok =
  | &tok.kind is TokenKind.Ident text = Some $ text.clone!
  | _                                 = None

mentioned : &[Token] -> Span -> Vec String
mentioned toks span = ((toks.iter!.filter (t -> inside span t)).filter_map word_of).collect!

escapes : &[Token] -> Span -> bool
escapes toks span = (toks.iter!.filter (t -> inside span t)).any escaping

escaping : &Token -> bool
escaping tok =
  | &tok.kind is TokenKind.RustBlock _ = true
  | &tok.kind is TokenKind.Kw keyword  = *keyword == Keyword.Rust or *keyword == Keyword.Unsafe
  | _                                  = false

reaches_out : &[Token] -> Span -> &[String] -> bool
reaches_out toks span foreign =
  within : Vec (&Token) = (toks.iter!.filter (t -> inside span t)).collect!
  (0..within.len!).any (i -> reaches_at within.as_slice! foreign i)

reaches_at : &[&Token] -> &[String] -> usize -> bool
reaches_at within foreign i =
  | word_of within[i] is Some word =
    qualifies = (within.get (i + 1)).is_some_and (next -> next.kind == TokenKind.ColonColon)
    qualified = i >= 1 and within[i - 1].kind == TokenKind.ColonColon
    lower     = word.chars!.next!.is_some_and char.is_lowercase
    foreign.contains (&word) or qualifies and not qualified and lower and not PRIMITIVES.contains (&word.as_str!)
  | _                              = false
```

`closure` follows a span through the top-level names it mentions, to every item it
reaches.

```voltaic
closure : &[(String, Span)] -> &[Token] -> Span -> Vec Span
closure defined toks start =
  reached = vec start
  pending = vec start
  loop
    Some span = pending.pop! else break
    words = (mentioned toks span).into_iter!
    loop
      Some word = words.next! else break
      each = defined.iter!
      loop
        Some def = each.next! else break
        | def.0 == word and not reached.contains (&def.1) =
          reached.push def.1
          pending.push def.1
  reached.sort!
  reached
```

`equation_end` is the end of the line where a binding's `name =` is written, where its
hint goes.

```voltaic
equation_end : &str -> &str -> Span -> usize
equation_end source name span =
  text = (source.get (span.0..span.1)).unwrap_or ""
  lines : Vec (&str) = (text.split_inclusive '\n').collect!
  | lines.iter!.position (line -> (line.trim_start!.strip_prefix name).is_some_and (after -> after.trim_start!.starts_with '=')) is Some at =
    before : usize = (lines[0..at].iter!.map (line -> line.len!)).sum!
    span.0 + before + lines[at].trim_end!.len!
  | _                                                                                                                                       =
    first = text.lines!.next!.unwrap_or ""
    span.0 + first.trim_end!.len!
```

`without_main` removes `main` from the document before it is loaded for evaluation,
and `lock_of` reads the nearest `Cargo.lock` above the document.

```voltaic
pub(crate) without_main : &str -> String
without_main source =
  | voltaic_parser.parse_source source is Ok program =
    spans : Vec Span = Vec.new!
    it = program.items.iter!
    loop
      Some item = it.next! else break
      | item is Item.Fn decl and decl.name.text == "main" and decl.owner.is_none! = spans.push decl.span
    kept = source.to_string!
    spans.sort!
    each = spans.into_iter!.rev!
    loop
      Some span = each.next! else break
      | span.1 <= kept.len! and span.0 <= span.1 = kept.replace_range (span.0..span.1) ""
    kept
  | _                                                = source.to_string!

pub(crate) lock_of : &Path -> String
lock_of document =
  | document.parent! is Some dir = lock_in dir
  | _                            = String.new!

lock_in : &Path -> String
lock_in dir =
  | (std.fs.read_to_string $ dir.join "Cargo.lock") is Ok text = text
  | dir.parent! is Some above                                  = lock_in above
  | _                                                          = String.new!
```
