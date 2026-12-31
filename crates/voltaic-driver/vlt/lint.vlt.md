# Lints

`lint` returns the warnings for one file. They come from five places: calls of `unwrap`
and `expect`, suppressions written as comments where the attribute is now the
spelling, an argument that starts with a prefix operator right after a callee
([`prefix_argument`](prefix_argument.vlt.md)), string holes in the old spelling
([`hash_hole`](hash_hole.vlt.md)) and, when the file parsed, an inner `=`
that binds a misspelt new name (`VLT1008`) and Lattice's judgement
([`judge`](judge.vlt.md)). [doc 32, Unwrap Discouragement](<../../../docs/32 - 38 - Unwrap Discouragement.md>) is the design of the first.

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
    typos = (crate.scope.typo_bindings tree).into_iter!.map (site -> warning (DiagnosticCode.from Code.TypoBinding) (typo_message source $ &site) site.0 (typo_help $ &site))
    found.extend typos
    found.extend (crate.judge.judge path source tree)
    doubted = (crate.discharge.ambiguous tree path source).into_iter!.map (span -> warning (DiagnosticCode.from Code.PropagationAmbiguous) crate.discharge.AMBIGUOUS_MESSAGE.to_string! span crate.discharge.AMBIGUOUS_HELP.to_string!)
    found.extend doubted

  found.extend (crate.interface.interface_warnings path source program)
  found.sort_by_key (d -> d.span)
  found
```

`propagation_refusals` is the retired `@!voltaic::propagate`, which `propagate_attributes`
finds and which says nothing once errors propagate in every file, and each written `?`
the compiler supplies itself: Voltaic 4 refuses both rather than warns of them
([doc 140 §7.5](<../../../docs/140 - 141 - What Is Implicit.md#75-diagnostics>)). The
build, the check and the directory build refuse a file that holds one, after its
analysis; `voltaic migrate --only propagate_default` deletes the attribute and
`voltaic migrate --only propagate` the `?`. Under 3.x's reading, which the migrator holds
while it builds a 3.x file ([Lattice's `PropagationReading`](../../voltaic-lattice/vlt/prelude.vlt.md)),
both still mean what they meant, so nothing is refused there.

`supplied_questions` finds each written `?` the compiler supplies itself. The candidates are
the ones [`propagation_edits`](discharge.vlt.md) would let the migrator drop (`question_at`
keeps only an offset that ends on the `?`), and that list is wider than what the compiler
supplies: it holds a `?` whose call's value nothing reads, `(std.fs.create_dir_all dir)?`
on a line of its own, one on the source of an `is` test or a ladder's scrutinee,
`(postfix p e)? is Ok grown`, and one on an argument, `total.checked_mul each?`. Deleting
any of those changes the Rust, so each candidate is kept only when the compiler puts it
back: the source is surveyed again with every candidate deleted (`without`), and a
candidate is supplied when a call that survey marks starts inside it and ends where its
`?` stood, past any closing brackets, and is not a bare name, which the survey marks and
the compiler never propagates (`restored`). A file with an unsigned free function
as written, before `annotate` fills its signature in, is left alone: there a written `?`
is what infers the function's error union. The survey reads a fresh parse, where neither a
`$` application nor a `<-` bind is lowered yet, so a `?` the compiler supplies after
`(f a $ &b)` or on a bound operand is not refused yet (#513).

```voltaic
pub propagation_refusals : &Path -> &str -> &Program -> Vec Diagnostic
propagation_refusals path source program =
  shown = path.display!.to_string!
  refused = code message span help -> Diagnostic
    code: DiagnosticCode.from code
    severity: Severity.Error
    message: message
    span: span
    related: Vec.new!
    notes: Vec.new!
    help: Some help
    path: shown.clone!
    source: source.to_string!
  found : Vec Diagnostic = ((propagate_attributes program).into_iter!.map (span -> refused Code.RetiredSpelling PROPAGATE_MESSAGE.to_string! span PROPAGATE_HELP.to_string!)).collect!
  found.extend ((supplied_questions program path source).into_iter!.map (span -> refused Code.RetiredSpelling QUESTION_MESSAGE.to_string! span QUESTION_HELP.to_string!))
  found.sort_by_key (d -> d.span)
  | voltaic_lattice.legacy_reading! = Vec.new!
  | _                               = found
```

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
  tries : Vec (usize, usize) = (edits.drops.into_iter!.filter (s -> (question_at source $ *s).is_some!)).collect!
  sites : Vec Span = (tries.iter!.map (s -> (s.1 - 1, s.1))).collect!
  | sites.is_empty! = break 'done sites
  stripped = without source sites.as_slice!
  Ok again = voltaic_parser.parse_source_accepting_self (&stripped) else break 'done Vec.new!
  marks = (crate.discharge.propagation_edits (&again) path).marks
  moved = at -> at - (sites.iter!.filter (s -> s.0 < at)).count!
  kept  = tries.iter!.filter (s -> restored (&stripped) marks.as_slice! $ moved $ s.1 - 1)
  (kept.map (s -> (s.1 - 1, s.1))).collect!

without : &str -> &[Span] -> String
without source sites =
  out  = String.new!
  from = 0
  it = sites.iter!
  loop
    Some site = it.next! else break
    out.push_str (&source[from..site.0])
    from = site.1
  out.push_str (&source[from..source.len!])
  out

restored : &str -> &[(usize, usize)] -> usize -> bool
restored text marks at =
  from = operand_start text at
  marks.iter!.any (m -> m.0 >= from and m.0 < at and m.1 <= at and not (named text m) and (text.get (m.1..at)).is_some_and (gap -> gap.chars!.all (c -> c == ')')))

operand_start : &str -> usize -> usize
operand_start text at = 'done
  bytes = text.as_bytes!
  | at > 0 and bytes[at - 1] == b')' =
    depth : usize = 0
    i : usize     = at
    loop
      | i == 0 = break 'done 0
      i -= 1
      | bytes[i] == b')' = depth += 1
      | bytes[i] == b'(' =
        depth -= 1
        | depth == 0 = break 'done i
  i : usize = at
  loop
    | i == 0 or not (word_byte bytes[i - 1]) = break 'done i
    i -= 1

word_byte : u8 -> bool
word_byte b = b.is_ascii_alphanumeric! or b == b'_' or b == b'!' or b == b'.'

named : &str -> &(usize, usize) -> bool
named text m = (text.get (m.0..m.1)).is_some_and (word -> word.chars!.all (c -> c.is_alphanumeric! or c == '_'))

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
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =

    ((tokens.iter!.flat_map (t -> t.leading.iter!.chain t.trailing.as_ref!)).filter_map (trivium -> (comment_pragma trivium).map (lint -> (trivium.span, lint)))).collect!
  | _                                                                                                  = Vec.new!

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

`unwrap_call_sites` finds the calls by token and drops those inside a suppressed span.

```voltaic
pub(crate) suppressed_spans : &Program -> Lint -> Vec Span
suppressed_spans program lint =
  walk = PragmaWalk lint: lint found: Vec.new!
  walk_program program $ &mut walk
  walk.found

pub(crate) unwrap_call_sites : &str -> Option (&Program) -> Vec Span
unwrap_call_sites source program =
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =

    suppressed : Vec usize = (((tokens.iter!.flat_map (t -> t.leading.iter!.chain t.trailing.as_ref!)).filter (trivium -> allow_pragma trivium Lint.Unwrap)).map (trivium -> line_of source trivium.span.0)).collect!

    ranges = (program.map (p -> suppressed_spans p Lint.Unwrap)).unwrap_or_default!

    (((((tokens.windows 2).filter (pair -> pair[0].kind == TokenKind.Dot)).filter_map (pair ->
      | &pair[1].kind is TokenKind.Ident name and (name == "unwrap" or name == "expect") = Some pair[1].span
      | _                                                                                = None)).filter (span -> not suppressed.contains (&line_of source span.0))).filter (span -> not ranges.iter!.any (r -> r.0 <= span.0 and span.1 <= r.1))).collect!
  | _                                                                                                  = Vec.new!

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
