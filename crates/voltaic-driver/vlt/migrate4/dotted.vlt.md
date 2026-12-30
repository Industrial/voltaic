# `::` respelled `.`

[#512](<../../../../docs/141 - Names, Records and Declarations.md#17-the-migrator-rewrite>)
writes every path with `.`: `std::fs::read_to_string p` becomes `std.fs.read_to_string p`,
`Vec::new!` becomes `Vec.new!`, `import std::fmt::{self, Write}` becomes
`import std.fmt.{self, Write}`, and a string hole's `{inner::hello}` becomes
`{inner.hello}`. Nothing else changes. A `rust` block, a macro's verbatim body and the
text of a string are Rust, or are not code at all, and keep their `::`.

`DOTTED` is the registry's entry, gated `Respelled`, which is `Identical` for a file that
builds alone, and reading nothing but tokens:
[`dotted`](../dotted.vlt.md) reads the new spelling back into the `Path` the old one
built, so a wrong reading anywhere shows up as a changed Rust line and the gate refuses
the file. One reading the gate cannot be left to is the collision doc 141 §1.6 names: a
head that is a value in scope and a module or type the file claims. The respelled file
would then not build at all, so `dotted_rewrite` asks the compiler first and refuses the
file by name, at the line of the first such head; the user renames the local and runs it
again.

`separators` finds every `::` token in a text's tokens, descending into string holes, and
`respelled` replaces each with `.`. The lexer reads a `rust` block or a macro body as one
token, which is what keeps their `::` out of the list. In a hole, a path glued to its
bracketed argument, `{String::from("inner")}`, would read as the retired method-call
syntax once respelled (`VLT0115`), so `glued_call` marks the bracket and `respelled` opens
a space before it: `{String.from ("inner")}`, the same call.

A head the respelled file cannot resolve, `VLT0503`, is a crate or module the 3.x reading
never had to find: rustc did. The file would not build where it sits, so the rewrite
refuses it as manual and names the head; a crate named in a `Cargo.toml` above the file,
or a module the file imports, resolves, and the rewrite then goes through; so does a crate
`voltaic migrate --crates` names, for a test crate whose manifest is stored as `crate.toml`.
A file that does not build alone, a fixture whose harness lends it a sibling or a sidecar,
is held to the same diagnostics on both sides instead of the same Rust, and the run lists it
for review (`unbuilt_note`, #799).

```voltaic
import voltaic_lexer.{StrPart, Token, TokenKind}

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate.migrate.transpile

pub DOTTED : Rewrite = Rewrite
  name: "dotted"
  ticket: 512
  reads: Reads.Syntax
  gate: GateShape.Respelled
  admits: &[]
  run: dotted_rewrite

dotted_rewrite : &Path -> &str -> Result Rewritten Refusal
dotted_rewrite path text =
  | voltaic_lexer.lex text is Ok tokens =
    mut found : Vec (usize, usize) = Vec.new!
    separators tokens.as_slice! false $ found
    | found.is_empty! = Ok (Rewritten text: text.to_string! renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
    | _               =
      next     = respelled text $ found.as_slice!
      problems = (transpile path next).err!.unwrap_or_default!
      clash    = problems.iter!.find (d -> d.code == voltaic_diag.DiagnosticCode.from voltaic_diag.Code.DottedHeadAmbiguous)
      unknown  = problems.iter!.find (d -> d.code == voltaic_diag.DiagnosticCode.from voltaic_diag.Code.UnknownDottedHead)
      | clash is Some found   = Err (Refusal
        line: Some $ line_of text found.span.0
        reason: format "VLT0502: {found.message}; rename the local and run the rewrite again")
      | unknown is Some found = Err (Refusal
        line: Some $ line_of text found.span.0
        reason: format "manual: {found.message}, so the respelled path would not build where this file sits: name the crate in a `Cargo.toml` above it, or `import` the module, and run the rewrite again")
      | _                     = Ok (Rewritten text: next renames: Vec.new! dropped: Vec.new! manual: (unbuilt_note path text))
  | _                                   = Err (Refusal line: None reason: "the file does not lex, so its paths cannot be found".to_string!)

separators : &[Token] -> bool -> &mut Vec (usize, usize) -> ()
separators tokens hole found =
  at = 0
  loop
    Some token = tokens.get at else break
    | token.kind == TokenKind.ColonColon         =
      found.push token.span
      | hole and glued_call tokens (at + 1) is Some opened = found.push (opened, opened)
    | &token.kind is TokenKind.Str { parts, .. } =
      holes = parts.iter!
      loop
        Some part = holes.next! else break
        | part is StrPart.Interp { tokens = inner, .. } = separators inner true found
      ()
    | _                                          = ()
    at += 1

glued_call : &[Token] -> usize -> Option usize
glued_call tokens at =
  name = tokens.get at
  next = tokens.get (at + 1)
  | &name.kind is TokenKind.Ident _ and next.kind == TokenKind.LParen and next.span.0 == name.span.1 = Some next.span.0
  | _                                                                                                = None

respelled : &str -> &[(usize, usize)] -> String
respelled text found =
  mut spans = found.to_vec!
  spans.sort_by_key (span -> std.cmp.Reverse span.0)
  spans.dedup!
  out = text.to_string!
  it = spans.into_iter!
  loop
    Some span = it.next! else break
    | span.0 == span.1                      = out.insert span.0 ' '
    | out.get (span.0..span.1) == Some "::" = out.replace_range (span.0..span.1) "."
  out

line_of : &str -> usize -> usize
line_of text at = (text[0..at.min text.len!].matches '\n').count! + 1

unbuilt_note : &Path -> &str -> Vec Refusal
unbuilt_note path text =
  | transpile path text is Err problems =
    first = (problems.first!.map (d -> d.code.text!)).unwrap_or_default!
    vec (Refusal
      line: None
      reason: format "review: the file does not build alone ({first} first), so its respelled paths were held to the same diagnostics rather than the same Rust: build it where its harness puts it")
  | _                                   = Vec.new!
```
