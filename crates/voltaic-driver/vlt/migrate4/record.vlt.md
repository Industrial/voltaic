# Building a record with labels

[#515](<../../../../docs/141 - Names, Records and Declarations.md#25-the-migrator-rewrite>)
spells a construction like a labelled call: `Point { x = 10, y = 20 }` becomes
`Point x: 10 y: 20`, and a construction too long for one line, or with a value that is
not one operand, puts one field per line beneath the constructor. A shorthand `x` becomes
`x: x`, and the spread `...base` stays last. Both spellings are the same `Expr::Record`,
so the Rust is unchanged and the gate is `Identical`
([doc 142 §3.1](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#31-the-default-pass>)).

`RECORD` is the entry the registry takes, and `record_rewrite` its run, which sees Voltaic text
only and refuses a file that does not parse. The value-only update `p { x = 99 }` is the
one construction it cannot write: its 4.0 spellings need the type, `Point x: 99 ...p`, or
two statements, so it refuses the file with both in the reason, as the design's manual
case. `construction_site` is the hook [`visit`](../visit.vlt.md) calls at every
expression; it keeps each construction, inner ones first.

`relabelled_all` writes every outermost braced construction. The block form is read by
an equation's body but not by a member's in a `data` block, which reads one line, so when
the file's Rust changes under the laid-out spelling, `record_rewrite` writes each construction
on one line instead, which `relabel_same` checks by building both. When the original does
not build, as a diagnostics fixture does not, there is nothing to compare, and the laid-out
spelling is kept when it parses; the page's gate then refuses the file, so that text only
reaches a hand edit. The page's gate still judges the result.

```voltaic
import std.cell.RefCell

import voltaic_ast.{Expr, FieldInit, Span}
import voltaic_lexer.{Trivia, TriviaKind}

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate.visit.{Pass, rewrite_program}

pub RECORD : Rewrite = Rewrite
  name: "record"
  ticket: 515
  reads: Reads.Syntax
  gate: GateShape.Identical
  admits: &[]
  run: record_rewrite

pub(crate) construction_site : &mut Expr -> &RefCell (Vec Expr) -> ()
construction_site e found =
  | e is Expr.Record { .. } = found.borrow_mut!.push e.clone!

record_rewrite : &Path -> &str -> Result Rewritten Refusal
record_rewrite path text = 'done
  Ok parsed = voltaic_parser.parse_source_accepting_self text else break 'done Err (Refusal
    line: None
    reason: "the file does not parse, so its constructions cannot be found".to_string!)
  program = parsed
  found : RefCell (Vec Expr) = RefCell.new $ Vec.new!
  rewrite_program (&mut program) (Pass.Constructions $ &found)
  braced : Vec Expr = (found.into_inner!.into_iter!.filter (e -> is_braced text e)).collect!
  it = braced.iter!
  loop
    Some e = it.next! else break
    | value_update e is Some at =
      break 'done Err (Refusal
        line: Some $ relabel_line_of text at
        reason: "manual: `p {{ x = 99 }}` updates a value whose type the source does not name; write `Point x: 99 ...p`, or `r = p` and then `r.x = 99`".to_string!)
  laid = relabelled_all text braced.as_slice! false
  | laid == text or relabel_same path text laid = Ok (Rewritten text: laid renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
  | _                                           = Ok (Rewritten
    text: relabelled_all text braced.as_slice! true
    renames: Vec.new!
    dropped: Vec.new!
    manual: Vec.new!)

relabelled_all : &str -> &[Expr] -> bool -> String
relabelled_all text braced compact =
  edits : Vec (Span, String) = Vec.new!
  it = braced.iter!
  loop
    Some e = it.next! else break
    span = e.span!
    | braced.iter!.any (other -> relabel_encloses other.span! span) = ()
    | relabelled text e braced compact is Some done                 = edits.push done
  relabel_applied text edits

relabel_same : &Path -> &str -> &str -> bool
relabel_same path before after =
  | crate.migrate.transpile path before is Ok was and crate.migrate.transpile path after is Ok now = was == now
  | (crate.migrate.transpile path before).is_err!                                                  = (voltaic_parser.parse_source_accepting_self after).is_ok!
  | _                                                                                              = false
```

`is_braced` tells the 3.x construction from one already written with labels: the text
after its head opens a brace. `value_update` is the span of a construction whose head is
not a constructor. `relabel_encloses` is strict containment, so only the outermost braced
construction of a nest is rewritten, and it rewrites the ones inside it.

```voltaic
is_braced : &str -> &Expr -> bool
is_braced text e =
  | e is Expr.Record { head, span, .. } =
    after = text.get (head.span!.1..span.1)
    after.is_some_and (rest -> rest.trim_start!.starts_with '{')
  | _                                   = false

value_update : &Expr -> Option usize
value_update e =
  | e is Expr.Record { head, base, span, .. } and base.is_none! and not constructs head.as_ref! = Some span.0
  | _                                                                                           = None

constructs : &Expr -> bool
constructs e =
  named =
    | e is Expr.Ident one                                                 = one.text.clone!
    | e is Expr.Field { recv, name, .. } and relabel_is_path recv.as_ref! = name.text.clone!
    | e is Expr.Path { text, .. }                                         = ((text.rsplit "::").next!.unwrap_or "").to_string!
    | e is Expr.SelfType { .. }                                           = "Self".to_string!
    | _                                                                   = String.new!
  named.chars!.next!.is_some_and char.is_uppercase

relabel_is_path : &Expr -> bool
relabel_is_path (Expr.Ident _) = true
relabel_is_path (Expr.Path { .. }) = true
relabel_is_path (Expr.Field { recv, .. }) = relabel_is_path $ recv.as_ref!
relabel_is_path _ = false

relabel_encloses : Span -> Span -> bool
relabel_encloses outer inner = outer != inner and outer.0 <= inner.0 and inner.1 <= outer.1
```

`relabelled` writes one outermost construction where it stands. Alone on the rest of a
line after `=`, or as a whole line, it may take the block form beneath its head;
anywhere else it is one line, bracketed unless the text around it already brackets it or
is a place a whole expression stands: after `=`, `(`, `[`, `,`, `$`, `->`, `return` or a
binary operator, and before the end of the line, `)`, `]`, `,` or a binary operator, `and`
and `or` included, since `words` has already respelled `&&` and `||`. A
construction holding a comment, or one whose shape the labelled form cannot hold on its
line, is left braced, which still builds: the window reads both spellings. A borrow glued
in front, `&Circle { … }`, goes inside the brackets with it, `(&Circle radius: 2)`, so the
Rust keeps its `&`. `borrow_before` reads that prefix, and `bare_at` is the test for
brackets. `commented` is the comment test, which lexes the construction, so a `--` inside a
string, `"--watch"`, is not one; a construction the lexer cannot read alone is kept too.

```voltaic
relabelled : &str -> &Expr -> &[Expr] -> bool -> Option (Span, String)
relabelled text e all compact =
  span  = e.span!
  whole = text.get (span.0..span.1)
  | commented whole = None
  | _               =
    borrow = borrow_before $ &text[0..span.0]
    from   = span.0 - borrow.len!
    opened = (text[0..from].rfind '\n').map_or 0 (at -> at + 1)
    before = text.get (opened..from)
    ahead  = (text[span.1..text.len!].split '\n').next!.unwrap_or ""
    lead   = before.trim!
    rest   = ahead.trim!
    indent = before.len! - before.trim_start!.len!
    | borrow.is_empty! and rest.is_empty! and (lead.is_empty! or relabel_binds lead or lead == "return") = (~laid_out text e all compact indent $ before.len!).map (done -> (span, done))
    | _                                                                                                  =
      line         = relabel_one_line text e all
      one          = format "{borrow}{line}"
      bare         = bare_at text from span.1
      taken : Span = (from, span.1)
      | bare = Some (taken, one)
      | _    = Some (taken, format "({one})")

commented : &str -> bool
commented whole =
  | voltaic_lexer.lex whole is Ok tokens = tokens.iter!.any (t -> t.leading.iter!.any remark or t.trailing.as_ref!.is_some_and remark)
  | _                                    = true

remark : &Trivia -> bool
remark t = t.kind == TriviaKind.LineComment or t.kind == TriviaKind.DocComment or t.kind == TriviaKind.FencedComment

bare_at : &str -> usize -> usize -> bool
bare_at text from to =
  opened = (text[0..from].rfind '\n').map_or 0 (at -> at + 1)
  lead   = text[opened..from].trim!
  rest   = ((text[to..text.len!].split '\n').next!.unwrap_or "").trim!
  lead.ends_with '(' and rest.starts_with ')' or opens_a_whole lead and closes_a_whole rest

borrow_before : &str -> &'static str
borrow_before before =
  | before.ends_with "&mut " = "&mut "
  | before.ends_with '&'     = "&"
  | _                        = ""

relabel_binds : &str -> bool
relabel_binds lead = lead.ends_with '=' and not (lead.ends_with "==" or lead.ends_with "!=" or lead.ends_with "<=" or lead.ends_with ">=")

opens_a_whole : &str -> bool
opens_a_whole lead = lead.is_empty! or relabel_binds lead or lead.ends_with '(' or lead.ends_with '$' or lead.ends_with '[' or lead.ends_with ',' or lead.ends_with "->" or lead == "return" or lead.ends_with " return" or OPERATORS.iter!.any (op -> lead == *op or lead.ends_with (&format " {op}"))

closes_a_whole : &str -> bool
closes_a_whole rest = rest.is_empty! or rest.starts_with ')' or rest.starts_with ']' or rest.starts_with ',' or rest.starts_with "--" or OPERATORS.iter!.any (op -> rest == *op or rest.starts_with (&format "{op} "))

OPERATORS : &[&str] = &["==", "!=", "<", ">", "<=", ">=", "&&", "||", "and", "or", "+", "-", "*", "/", "%"]
```

`laid_out` picks the form: one line when every value is one operand and the line stays
within a hundred columns, the block form otherwise. `compact` asks for one line wherever
one line can hold the construction. `relabel_one_line` writes
`Head label: value …`, bracketing a value that is not an operand, so it reads as one; a
construction with no fields and no spread is its head alone, as the braced one already
emits. `relabel_block` writes the head and then one field per line, two columns deeper, a value
that is itself a construction opening a block of its own beneath its label, and any
further lines of a value moved by the same amount its first line moved. A value the 3.x
text began on its own line, a ladder under `a =`, stays on its own line, two columns under
its label (`on_own_line`), since `a: | n > 1 = 1` is not a value the parser reads.

```voltaic
laid_out : &str -> &Expr -> &[Expr] -> bool -> usize -> usize -> Option String
laid_out text e all compact indent column =
  one  = ~relabel_one_line text e all
  flat = one.as_ref!.is_some_and (line -> not line.contains '\n')
  fits = one.as_ref!.is_some_and (line -> column + line.len! <= 100)
  | flat and (compact or fits and relabel_operands e) = one
  | _                                                 = relabel_block text e all compact indent

relabel_one_line : &str -> &Expr -> &[Expr] -> Option String
relabel_one_line text e all = 'done
  Expr.Record {
    head,
    fields,
    base,
    ..
  } = e else break 'done None
  mut out = text[head.span!.0..head.span!.1].to_string!
  it = fields.iter!
  loop
    Some field = it.next! else break
    | redundant field =
      break 'done None
    shown = field_text text field all
    | shown.contains '\n' =
      break 'done None
    out.push_str (&format " {field.name.text}: {(operand_text field shown)}")
  | base.as_deref! is Some spread =
    shown = relabel_spliced text spread.span! all
    | shown.contains '\n' =
      break 'done None
    out.push_str (&format " ...{(relabel_bracketed spread shown)}")
  Some out

relabel_block : &str -> &Expr -> &[Expr] -> bool -> usize -> Option String
relabel_block text e all compact indent = 'done
  Expr.Record {
    head,
    fields,
    base,
    ..
  } = e else break 'done None
  inner   = indent + 2
  pad     = " ".repeat inner
  mut out = text[head.span!.0..head.span!.1].to_string!
  it = fields.iter!
  loop
    Some field = it.next! else break
    | redundant field =
      break 'done None
    label = format "{field.name.text}: "
    below = field.value.as_ref!.is_some_and (held -> on_own_line text (held.span!.0))
    value =
      | below and &field.value is Some held                              = ~moved text held.span! all $ inner + 2
      | &field.value is Some inner_record and braced_in inner_record all = ~laid_out text inner_record all compact inner $ inner + label.len!
      | &field.value is Some held                                        = ~moved text held.span! all inner
      | _                                                                = Some $ field.name.text.clone!
    shown = value?
    | below = out.push_str (&format "\n{pad}{field.name.text}:\n{pad}  {shown}")
    | _     = out.push_str (&format "\n{pad}{label}{shown}")
  | base.as_deref! is Some spread =
    shown = moved text spread.span! all inner
    out.push_str (&format "\n{pad}...{shown}")
  Some out
```

`field_text` is a field's value on one line: the shorthand's name, a construction inside
it written on one line, or the value's own text with any construction inside it rewritten.
`redundant` is a field written `x = x`: the labelled `x: x` is the shorthand and emits
Rust's `x`, where the braced one emitted `x: x`, so such a construction stays braced.
`relabel_operands` holds when every value and the spread is one operand, and `operand_text`
and `relabel_bracketed` bracket the ones that are not. `relabel_operand` is the operand test, the same
set the parser reads as one value on a line.

```voltaic
field_text : &str -> &FieldInit -> &[Expr] -> Option String
field_text text field all =
  | &field.value is Some held and braced_in held all = relabel_one_line text held all
  | &field.value is Some held                        = relabel_spliced text held.span! all
  | _                                                = Some $ field.name.text.clone!

redundant : &FieldInit -> bool
redundant field =
  | &field.value is Some (Expr.Ident named) = named.text == field.name.text
  | _                                       = false

relabel_operands : &Expr -> bool
relabel_operands e = 'done
  Expr.Record {
    fields,
    base,
    ..
  } = e else break 'done false
  fields.iter!.all (field -> field.value.as_ref!.is_none_or (held -> relabel_operand held or held is Expr.Record { .. } and relabel_operands held)) and base.as_deref!.is_none_or relabel_operand

operand_text : &FieldInit -> String -> String
operand_text field shown =
  | &field.value is Some held = relabel_bracketed held shown
  | _                         = shown

relabel_bracketed : &Expr -> String -> String
relabel_bracketed e shown =
  | relabel_operand e = shown
  | _                 = format "({shown})"

relabel_operand : &Expr -> bool
relabel_operand e =
  | e is Expr.Ident _ or Expr.Num { .. } or Expr.StrLit { .. } or Expr.StrInterp { .. } or Expr.Bool { .. } or Expr.Char { .. } or Expr.Path { .. } or Expr.Paren { .. } or Expr.Tuple { .. } or Expr.List { .. } or Expr.Unit { .. } or Expr.SelfField { .. } = true
  | e is Expr.Field { recv, .. } or Expr.Index { recv, .. }                                                                                                                                                                                                    = relabel_operand $ recv.as_ref!
  | e is Expr.Try { inner, .. }                                                                                                                                                                                                                                = relabel_operand $ inner.as_ref!
  | _                                                                                                                                                                                                                                                          = false
```

`relabel_spliced` is the text of a span with every braced construction inside it written on one
line, bracketed by the same test as an outermost one, or `None` when one cannot be. `moved`
is the same text with its lines after the first shifted so its first line may sit at
`inner`. `braced_in` finds an expression among the braced constructions, and `relabel_applied`
writes the edits latest first, so no edit moves another. `relabel_line_of` numbers an offset's
line from one.

```voltaic
relabel_spliced : &str -> Span -> &[Expr] -> Option String
relabel_spliced text span all =
  edits : Vec (Span, String) = Vec.new!
  it = all.iter!
  loop
    Some e = it.next! else break
    at = e.span!
    | not relabel_encloses span at or all.iter!.any (other -> relabel_encloses span other.span! and relabel_encloses other.span! at) = ()
    | _                                                                                                                              =
      line  = relabel_one_line text e all
      near  = borrow_before $ &text[span.0..at.0]
      from  = at.0 - near.len!
      shown = format "{near}{line}"
      written =
        | bare_at text from at.1 = shown
        | _                      = format "({shown})"
      edits.push ((from - span.0, at.1 - span.0), written)
  Some $ relabel_applied (text.get (span.0..span.1)) edits

moved : &str -> Span -> &[Expr] -> usize -> Option String
moved text span all inner = 'done
  shown   = relabel_spliced text span all
  opened  = (text[0..span.0].rfind '\n').map_or 0 (at -> at + 1)
  line    = text.get (opened..span.0)
  was     = line.len! - line.trim_start!.len!
  mut out = Vec.new!
  it = (shown.split '\n').enumerate!
  loop
    Some pair = it.next! else break
    | pair.0 == 0  =
      out.push pair.1.to_string!
      ()
    | inner >= was =
      pad = " ".repeat (inner - was)
      out.push (format "{pad}{pair.1}")
      ()
    | _            =
      cut = was - inner
      | not (pair.1.get (0..cut)).is_some_and (lead -> lead.trim!.is_empty!) =
        break 'done None
      out.push pair.1[cut..pair.1.len!].to_string!
  Some $ out.join "\n"

on_own_line : &str -> usize -> bool
on_own_line text at =
  opened = (text[0..at].rfind '\n').map_or 0 (found -> found + 1)
  opened > 0 and text[opened..at].trim!.is_empty!

braced_in : &Expr -> &[Expr] -> bool
braced_in e all = all.iter!.any (other -> other.span! == e.span!)

relabel_applied : &str -> Vec (Span, String) -> String
relabel_applied text edits =
  sorted = edits
  sorted.sort_by_key (edit -> std.cmp.Reverse edit.0.0)
  out = text.to_string!
  it = sorted.into_iter!
  loop
    Some edit = it.next! else break
    out.replace_range (edit.0.0..edit.0.1) edit.1.as_str!
  out

relabel_line_of : &str -> usize -> usize
relabel_line_of text at = (text.get (0..at)).map_or 1 (before -> (before.matches '\n').count! + 1)
```
