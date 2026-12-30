# Lints

`lint` returns the warnings for one file. They come from five places: calls of `unwrap`
and `expect`, suppressions written as comments where the attribute is now the
spelling, an argument that starts with a prefix operator right after a callee
([`prefix_argument`](prefix_argument.vlt.md)), string holes in the old spelling
([`hash_hole`](hash_hole.vlt.md)) and, when the file parsed, shadowed bindings, an inner `=`
that binds a misspelt new name (`VLT1008`), a retired `@!voltaic::propagate` and
Lattice's judgement ([`judge`](judge.vlt.md)). [doc 32, Unwrap Discouragement](<../../../docs/32 - 38 - Unwrap Discouragement.md>) is the design of the first.

```voltaic
import voltaic_diag.Span
import voltaic_lexer.{Trivia, TriviaKind}

pub lint : &Path -> &str -> Option (&Program) -> Vec Diagnostic
lint path source program =
  shown = path.display!.to_string!
  warning = code message span help -> Diagnostic
    code: code
    severity: Severity.Warning
    message: message
    span: span
    related: Vec.new!
    notes: Vec.new!
    help: Some help
    path: shown.clone!
    source: source.to_string!

  unwraps = (unwrap_call_sites source program).into_iter!.map (span -> warning (DiagnosticCode.from Code.UnwrapUsed) UNWRAP_MESSAGE.to_string! span "if a panic is intended here, say so on the line above: `\#[voltaic::allow(unwrap)]`".to_string!)

  pragmas = (comment_pragma_sites source).into_iter!.map (pair ->
    span      = pair.0
    named     = pair.1
    code_text = named.code!.text!
    help      = format "the comment still suppresses `{code_text}` for this milestone; the attribute is what plan 64 keeps"
    warning (DiagnosticCode.from Code.CommentAllowPragma) (comment_pragma_message named) span help)

  found : Vec Diagnostic = (unwraps.chain pragmas).collect!

  prefixes = (crate.prefix_argument.prefix_sites source program).into_iter!.map (site -> warning (DiagnosticCode.from Code.PrefixAfterCallee) (crate.prefix_argument.prefix_message (&site.1) (&site.2) (&site.3)) site.0 (crate.prefix_argument.prefix_help (&site.1) (&site.2) (&site.3)))
  found.extend prefixes

  hashes = (crate.hash_hole.hash_sites source).into_iter!.map (site -> warning (DiagnosticCode.from Code.LegacyInterpolation) (crate.hash_hole.hash_message $ &site.1) site.0 (crate.hash_hole.hash_help $ &site.1))
  found.extend hashes

  | program is Some tree =
    shadows = (shadow_sites tree).into_iter!.map (pair ->
      span = pair.0
      name = pair.1
      warning (DiagnosticCode.from Code.ShadowedBinding) (shadow_message $ &name) span SHADOW_HELP.to_string!)
    found.extend shadows
    typos = (crate.scope.typo_bindings tree).into_iter!.map (site -> warning (DiagnosticCode.from Code.TypoBinding) (typo_message source $ &site) site.0 (typo_help $ &site))
    found.extend typos
    found.extend (crate.judge.judge path source tree)
    doubted = (crate.discharge.ambiguous tree path source).into_iter!.map (span -> warning (DiagnosticCode.from Code.PropagationAmbiguous) crate.discharge.AMBIGUOUS_MESSAGE.to_string! span crate.discharge.AMBIGUOUS_HELP.to_string!)
    found.extend doubted
    retired = (propagate_attributes tree).into_iter!.map (span -> warning (DiagnosticCode.from Code.RetiredSpelling) PROPAGATE_MESSAGE.to_string! span PROPAGATE_HELP.to_string!)
    found.extend retired
    written = (supplied_questions tree path source).into_iter!.map (span -> warning (DiagnosticCode.from Code.RetiredSpelling) QUESTION_MESSAGE.to_string! span QUESTION_HELP.to_string!)
    found.extend written

  found.extend (crate.interface.interface_warnings path source program)
  found.sort_by_key (d -> d.span)
  found
```

`propagate_attributes` finds each `@!voltaic::propagate`, which says nothing once errors
propagate in every file, and the lint reports it as the retired spelling `VLT0118` with the
replacement in its help
([doc 140 §7.5](<../../../docs/140 - 141 - What Is Implicit.md#75-diagnostics>)). It is a
warning, not yet the refusal doc 140 plans, until #504 retires the g2 seed, which
propagated only under the attribute. `supplied_questions` finds each written `?` the
compiler now supplies itself, the ones [`propagation_edits`](discharge.vlt.md) would let
the migrator drop, and reports it as the same retired spelling (`question_at` keeps only an
offset that ends on the `?`). A file with an unsigned free function as written, before
`annotate` fills its signature in, is left alone: there
a written `?` is what infers the function's error union, so deleting it changes the Rust,
and `voltaic migrate --only propagate` refuses the same file. It is a warning for the same reason: the compiler's own source
and the corpora still write the `?` the migrator has not yet deleted.

```voltaic
pub(crate) PROPAGATE_MESSAGE : &str
PROPAGATE_MESSAGE = "propagation is the default; delete the attribute"

pub(crate) QUESTION_MESSAGE : &str
QUESTION_MESSAGE = "errors propagate by default: delete `?`"

pub(crate) QUESTION_HELP : &str
QUESTION_HELP = "this call's error is passed up with no mark, so the `?` says nothing; write `~` before the call to keep the value instead. `voltaic migrate --only propagate` deletes every such `?`"

pub(crate) PROPAGATE_HELP : &str
PROPAGATE_HELP = "from 4.0 a fallible call passes its error up in every file, so `@!voltaic::propagate` says nothing: `voltaic migrate --only propagate_default` deletes it, and `~` before a call keeps its `Result` as a value"

supplied_questions : &Program -> &Path -> &str -> Vec Span
supplied_questions program path source = 'done
  | voltaic_parser.parse_source_accepting_self source is Ok written and crate.discharge.unsigned_free (&written) = break 'done Vec.new!
  edits = crate.discharge.propagation_edits program path
  (edits.drops.into_iter!.filter_map (s -> question_at source s)).collect!

question_at : &str -> (usize, usize) -> Option Span
question_at source site =
  | site.1 > 0 and site.1 <= source.len! and source.get (site.1 - 1..site.1) == Some "?" = Some (site.1 - 1, site.1)
  | _                                                                                    = None

propagate_attributes : &Program -> Vec Span
propagate_attributes program =
  found : Vec Span = Vec.new!
  items = program.items.iter!
  loop
    Some item = items.next! else break
    it = (voltaic_ast.leading item).iter!
    loop
      Some t = it.next! else break
      | (t.kind == TriviaKind.Attribute or t.kind == TriviaKind.InnerAttribute) and t.text.trim! == "voltaic::propagate" = found.push t.span
  found
```

A lint is suppressed by an `@allow` attribute or, for now, by a comment.
`attribute_pragma` and `comment_pragma` read one piece of trivia each.

```voltaic
pub(crate) allow_pragma : &Trivia -> Lint -> bool
allow_pragma trivium lint = attribute_pragma trivium == Some lint or comment_pragma trivium == Some lint

pub(crate) attribute_pragma : &Trivia -> Option Lint
attribute_pragma trivium_attribute_pragma =
  | trivium_attribute_pragma.kind is TriviaKind.Attribute = Lint.from_allow_attribute $ trivium_attribute_pragma.text.trim!
  | _                                                     = None

@cfg test
trivium_attribute_pragma : TriviaKind -> &str -> Trivia
trivium_attribute_pragma kind text = Trivia kind: kind text: text.to_string! span: (0, 0)

test "the attribute suppresses"
  assert_eq (attribute_pragma $ &trivium_attribute_pragma TriviaKind.Attribute "voltaic::allow(unwrap)") (Some Lint.Unwrap)

test "each lint is suppressed by its own name"
  assert_eq (attribute_pragma $ &trivium_attribute_pragma TriviaKind.Attribute "voltaic::allow(shadow)") (Some Lint.Shadow)

test "an unknown lint name is not a pragma"
  assert_eq (attribute_pragma $ &trivium_attribute_pragma TriviaKind.Attribute "voltaic::allow(unwarp)") None

test "an unnamespaced allow is rustc's"
  assert_eq (attribute_pragma $ &trivium_attribute_pragma TriviaKind.Attribute "allow(unwrap)") None

test "whitespace inside the brackets is not normalised"
  assert_eq (attribute_pragma $ &trivium_attribute_pragma TriviaKind.Attribute "voltaic :: allow( unwrap )") None

test "an inner attribute does not suppress"
  assert_eq (attribute_pragma $ &trivium_attribute_pragma TriviaKind.InnerAttribute "voltaic::allow(unwrap)") None

pub(crate) binding_name : &Binding -> Option (&Ident)
binding_name binding =
  | &binding.pattern is Pattern.Binding ident                                                                                                                                                                                                                                                                                                                     = Some ident
  | &binding.pattern is Pattern.Literal { .. } or Pattern.Wildcard _ or Pattern.Range { .. } or Pattern.Apply { .. } or Pattern.Tuple { .. } or Pattern.Slice { .. } or Pattern.Record { .. } or Pattern.As { .. } or Pattern.Rest _ or Pattern.NamedRest { .. } or Pattern.RefBinding { .. } or Pattern.Or _ or Pattern.Receiver { .. } or Pattern.Binary { .. } = None

pub(crate) comment_pragma : &Trivia -> Option Lint
comment_pragma trivium_comment_pragma =
  | trivium_comment_pragma.kind is TriviaKind.LineComment = Lint.from_allow_comment $ trivium_comment_pragma.text.trim!
  | _                                                     = None

@cfg test
trivium_comment_pragma : TriviaKind -> &str -> Trivia
trivium_comment_pragma kind text = Trivia kind: kind text: text.to_string! span: (0, 0)

test "the pragma suppresses"
  assert_eq (comment_pragma $ &trivium_comment_pragma TriviaKind.LineComment "voltaic: allow unwrap") (Some Lint.Unwrap)

test "each lint is suppressed by its own name"
  assert_eq (comment_pragma $ &trivium_comment_pragma TriviaKind.LineComment "voltaic: allow shadow") (Some Lint.Shadow)

test "an unrelated comment does not suppress"
  assert_eq (comment_pragma $ &trivium_comment_pragma TriviaKind.LineComment "allow unwrap here, it cannot fail") None

test "a doc comment does not suppress"
  assert_eq (comment_pragma $ &trivium_comment_pragma TriviaKind.DocComment "voltaic: allow unwrap") None
```

`comment_pragma_sites` finds every comment suppression in a source by lexing it.

```voltaic
pub(crate) comment_pragma_message : Lint -> String
comment_pragma_message lint =
  comment   = lint.allow_comment!
  attribute = lint.allow_attribute!
  format "`-- {comment}` is deprecated — write `\#[{attribute}]` on the line above instead (plan 53 §1.3)"

test "the unwrap wording is plan 53's"
  assert_eq (comment_pragma_message Lint.Unwrap) "`-- voltaic: allow unwrap` is deprecated — write `\#[voltaic::allow(unwrap)]` on the line above instead (plan 53 §1.3)"

test "each lint gets its own spellings"
  text = comment_pragma_message Lint.Shadow
  assert $ text.contains "-- voltaic: allow shadow"
  assert $ text.contains "\#[voltaic::allow(shadow)]"

pub(crate) comment_pragma_sites : &str -> Vec (Span, Lint)
comment_pragma_sites source =
  | voltaic_lexer.lex source is Ok tokens =

    ((tokens.iter!.flat_map (t -> t.leading.iter!.chain t.trailing.as_ref!)).filter_map (trivium -> (comment_pragma trivium).map (lint -> (trivium.span, lint)))).collect!
  | _                                     = Vec.new!

pub(crate) line_of : &str -> usize -> usize
line_of source offset =
  end = offset.min source.len!
  (source[0..end].matches '\n').count! + 1
```

`ProgramWalk` is a visitor over items and statements, used by the lints that need the
tree. `PragmaWalk` collects the spans that a suppression covers.

```voltaic
pub(crate) data PragmaWalk
  pub(crate) lint  Lint
  pub(crate) found (Vec Span)

  ProgramWalk
    item : &mut Self -> &Item -> ()
    item item =
      | (voltaic_ast.leading item).iter!.any (t -> allow_pragma t lint) = found.push item.span!

    stmts : &mut Self -> &[Stmt] -> ()
    stmts stmts =
      each = stmts.into_iter!
      loop
        Some stmt = each.next! else break
        | stmt.leading.iter!.any (t -> allow_pragma t lint) = found.push stmt.span

pub(crate) class ProgramWalk
  item : &mut Self -> &Item -> ()
  stmts : &mut Self -> &[Stmt] -> ()

pub(crate) const SHADOW_HELP : &str = "to reassign instead, write `:=` and `mut` on the first binding; if the shadow is meant, say so on the line above: `#[voltaic::allow(shadow)]`"
```

`typo_message` and `typo_help` word `VLT1008`, the typo [#511](<../../../docs/140 - 141 - What Is Implicit.md#55-diagnostics>)
makes possible: once an inner `=` over an outer name assigns, a misspelt name binds a new
one instead, and nothing reads it. [`scope`](scope.vlt.md)'s `typo_bindings` finds each.

```voltaic
typo_message : &str -> &(Span, String, String, Span) -> String
typo_message source site =
  line = (source.get (0..site.3.0)).map_or 1 (before -> (before.matches '\n').count! + 1)
  format "`{site.1}` is a new binding and is never read; did you mean `{site.2}`, bound on line {line}?"

typo_help : &(Span, String, String, Span) -> String
typo_help site = format "in an inner scope `=` changes a name bound outside it and binds a new one otherwise (#511): to change `{site.2}`, spell it `{site.2}`; if `{site.1}` is meant, read it or name it `_{site.1}`"
```

`shadow_sites` reports a binding that reuses a name already bound in the same
function, through `ShadowWalk`.

```voltaic
pub(crate) shadow_message : &str -> String
shadow_message name = format "`{name}` is already bound in this block — a bare `=` binds a second name rather than reassigning the first (plan 54 §1.1)"

test "it names the shadowed binding"
  assert $ (shadow_message "cursor").starts_with "`cursor` is already bound"

pub(crate) shadow_sites : &Program -> Vec (Span, String)
shadow_sites program =
  walk = ShadowWalk found: Vec.new!
  walk_program program $ &mut walk

  ranges = suppressed_spans program Lint.Shadow
  (walk.found.into_iter!.filter (pair ->
    span = pair.0
    not ranges.iter!.any (r -> r.0 <= span.0 and span.1 <= r.1))).collect!

pub(crate) data ShadowWalk
  pub(crate) found (Vec (Span, String))

  item : &mut Self -> &Item -> ()
  item _item = ()

  stmts : &mut Self -> &[Stmt] -> ()
  stmts stmts =
    bound : Vec (&str) = Vec.new!
    each = stmts.into_iter!
    loop
      Some stmt = each.next! else break
      | &stmt.expr is Expr.Binding binding and binding_name binding is Some ident =

        suppressed = stmt.trailing.as_ref!.is_some_and (t -> allow_pragma t Lint.Shadow)

        | bound.contains (&ident.text.as_str!) and not suppressed = found.push (ident.span, ident.text.clone!)
        bound.push (&ident.text)
```

`unwrap_call_sites` finds the calls by token and drops those inside a suppressed span.

```voltaic
pub(crate) suppressed_spans : &Program -> Lint -> Vec Span
suppressed_spans program lint =
  walk = PragmaWalk lint: lint found: Vec.new!
  walk_program program $ &mut walk
  walk.found

pub(crate) unwrap_call_sites : &str -> Option (&Program) -> Vec Span
unwrap_call_sites source program =
  | voltaic_lexer.lex source is Ok tokens =

    suppressed : Vec usize = (((tokens.iter!.flat_map (t -> t.leading.iter!.chain t.trailing.as_ref!)).filter (trivium -> allow_pragma trivium Lint.Unwrap)).map (trivium -> line_of source trivium.span.0)).collect!

    ranges = (program.map (p -> suppressed_spans p Lint.Unwrap)).unwrap_or_default!

    (((((tokens.windows 2).filter (pair -> pair[0].kind == TokenKind.Dot)).filter_map (pair ->
      | &pair[1].kind is TokenKind.Ident name and (name == "unwrap" or name == "expect") = Some pair[1].span
      | _                                                                                = None)).filter (span -> not suppressed.contains (&line_of source span.0))).filter (span -> not ranges.iter!.any (r -> r.0 <= span.0 and span.1 <= r.1))).collect!
  | _                                     = Vec.new!

pub(crate) const UNWRAP_MESSAGE : &str = "`unwrap` and `expect` panic — the ergonomic path is `?`, `??` or `catch` (doc 03 §12.7)"
```

The traversal behind `ProgramWalk`.

```voltaic
pub(crate) walk_item : &Item -> &mut dyn ProgramWalk -> ()
walk_item item walk =
  walk.item item

  | item is Item.Fn decl                                                                                                                                                                          =
    it = (&decl.clauses).into_iter!
    loop
      Some clause = it.next! else break
      | &clause.body is ClauseBody.Plain block  = walk_stmts (&block.stmts) walk
      | &clause.body is ClauseBody.Guarded rows =
        it1 = rows.into_iter!
        loop
          Some row = it1.next! else break
          walk_stmts (&row.body.stmts) walk
      walk_stmts (&clause.wheres) walk
  | item is Item.Class decl                                                                                                                                                                       =
    it = (&decl.members).into_iter!
    loop
      Some member = it.next! else break
      walk_member member walk
  | item is Item.Instance decl                                                                                                                                                                    =
    it = (&decl.members).into_iter!
    loop
      Some member = it.next! else break
      walk_member member walk
  | item is Item.Test decl                                                                                                                                                                        = walk_stmts (&decl.body.stmts) walk
  | item is Item.Module decl                                                                                                                                                                      =
    it = decl.items.iter!.flatten!
    loop
      Some inner = it.next! else break
      walk_item inner walk
  | item is Item.Data _ or Item.Type _ or Item.Errors _ or Item.Import _ or Item.Const _ or Item.InlineRust _ or Item.Extern _ or Item.PatternSynonym _ or Item.OperatorDecl _ or Item.UnitDecl _ = ()

pub(crate) walk_member : &ClassMember -> &mut dyn ProgramWalk -> ()
walk_member member walk =
  | member is ClassMember.Method decl = walk_item (&Item.Fn decl.clone!) walk

pub(crate) walk_program : &Program -> &mut dyn ProgramWalk -> ()
walk_program program walk =
  it = (&program.items).into_iter!
  loop
    Some item = it.next! else break
    walk_item item walk

pub(crate) walk_stmts : &[Stmt] -> &mut dyn ProgramWalk -> ()
walk_stmts stmts walk =
  walk.stmts stmts

  it = stmts.into_iter!
  loop
    Some stmt = it.next! else break
    it1 = stmt.expr.statement_blocks!.into_iter!
    loop
      Some nested = it1.next! else break
      walk_stmts (&nested.stmts) walk
```
