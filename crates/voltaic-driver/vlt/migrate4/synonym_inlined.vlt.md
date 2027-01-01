# A pattern synonym, written out where it is used

[#536](<../../../../docs/CONSTRUCT_CENSUS.md>) removes pattern synonyms. A use was replaced
by the synonym's pattern when the Rust was written, its formal parameters by the use's
arguments, so the rewrite makes the same substitution in the Voltaic text and deletes the
declaration
([`docs/DECLINED.md`](<../../../../docs/DECLINED.md>) records the removal). The gate is
[`operator`](operator_call.vlt.md)'s: the Rust line for line, but for the prose above a
declaration, which was its doc comment and is now a comment.

`SYNONYM_INLINED` is the registry's entry and `synonym_rewrite` its run. A use is a name
token equal to a synonym's, outside the declarations, followed by one argument per
parameter: a token, or a bracketed group. The pattern goes where the use stood, with each
parameter that is a name token replaced by its argument. A use the text already brackets,
`(Both l r)`, gives up its brackets to a pattern that is itself bracketed, and a pattern
of more than one atom is bracketed where the use was not, so the nesting is the
substitution's. The uses and the declarations' lines are
edited from the last to the first, so the spans before each still hold.

```voltaic
import std.path.Path

import voltaic_ast.{Item, Span}
import voltaic_lexer.{Token, TokenKind}

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub SYNONYM_INLINED : Rewrite = Rewrite
  name: "synonym"
  ticket: 536
  reads: Reads.Syntax
  gate: GateShape.NamedDifference crate.migrate4.operator_call.OPERATOR_DOC_KEPT
  admits: &[]
  run: synonym_rewrite

@derive Debug Clone
data Synonym
  name   String
  params (Vec String)
  body   String
  span   Span

synonym_rewrite : &Path -> &str -> Result Rewritten Refusal
synonym_rewrite _path text = 'done
  Ok parsed = voltaic_parser.parse_source_accepting_self text else break 'done Err (Refusal
    line: None
    reason: "the file does not parse, so its pattern synonyms cannot be found".to_string!)
  synonyms : Vec Synonym = (parsed.items.iter!.filter_map (item -> synonym_declared text item)).collect!
  | synonyms.is_empty! = Ok (Rewritten text: text.to_string! renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
  | _                  =
    Ok tokens = voltaic_lexer.lex text else break 'done Err (Refusal
      line: None
      reason: "the file does not lex, so its pattern synonyms cannot be found".to_string!)
    edits : Vec (usize, usize, String) = Vec.new!
    at = 0
    loop
      | at >= tokens.len!                                                    =
        break
      | synonym_use text tokens.as_slice! at synonyms.as_slice! is Some edit =
        | synonym_binary (&edit.2) and not synonym_alone text edit.0 =
          break 'done Err (Refusal
            line: Some $ (text[0..edit.0].matches '\n').count! + 1
            reason: "manual: a binary-pattern synonym is used inside another pattern or as a parameter, and `<<…>>` stands only as the whole pattern of an `is` test: match it in a row of its own by hand".to_string!)
        edits.push edit
      at += 1
    each = synonyms.iter!
    loop
      Some synonym = each.next! else break
      edits.push $ synonym_line text synonym.span
    edits.sort_by_key (edit -> edit.0)
    mut current = text.to_string!
    it = edits.iter!.rev!
    loop
      Some edit = it.next! else break
      current.replace_range (edit.0..edit.1) edit.2.as_str!
    Ok (Rewritten text: current renames: Vec.new! dropped: Vec.new! manual: Vec.new!)

synonym_declared : &str -> &Item -> Option Synonym
synonym_declared text item =
  | item is Item.PatternSynonym p =
    body = p.body.span!
    Some (Synonym
      name: p.name.text.clone!
      params: (p.params.iter!.map (n -> n.text.clone!)).collect!
      body: text[body.0..body.1].to_string!
      span: p.span)
  | _                             = None
```

`synonym_use` reads the use at one token, if it is one, as the span it replaces and the
pattern written there. `synonym_argument` is the end of one argument from a token: the
token itself, or through its closing bracket.

```voltaic
synonym_use : &str -> &[Token] -> usize -> &[Synonym] -> Option (usize, usize, String)
synonym_use text tokens at synonyms =
  | tokens[at].kind.clone! is TokenKind.Ident name =
    synonym = synonyms.iter!.find (s -> s.name == name)
    start   = tokens[at].span.0
    | synonyms.iter!.any (s -> s.span.0 <= start and start < s.span.1) = None
    | _                                                                =
      arguments : Vec String = Vec.new!
      next = at + 1
      end = tokens[at].span.1
      loop
        | arguments.len! == synonym.params.len! =
          break
        last = synonym_argument tokens next
        arguments.push text[tokens[next].span.0..tokens[last].span.1].to_string!
        end  = tokens[last].span.1
        next = last + 1
      pattern = synonym_substituted (&synonym.body) synonym.params.as_slice! arguments.as_slice!
      before  = text[0..start].trim_end!
      after   = text[end..text.len!].trim_start!
      | before.ends_with '(' and after.starts_with ')' and synonym_grouped pattern = Some (before.len! - 1, text.len! - after.len! + 1, pattern)
      | synonym_grouped pattern or not pattern.contains ' '                        = Some (start, end, pattern)
      | _                                                                          = Some (start, end, format "({pattern})")
  | _                                              = None

synonym_argument : &[Token] -> usize -> Option usize
synonym_argument tokens at = 'done
  first = tokens.get at
  | first.kind is TokenKind.Ident _ or TokenKind.Int _ or TokenKind.Float _ or TokenKind.Char _ or TokenKind.Str { .. } = Some at
  | not (first.kind is TokenKind.LParen or TokenKind.LBracket)                                                          = None
  | _                                                                                                                   =
    depth = 0
    i     = at
    loop
      t = tokens.get i
      | t.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace =
        depth += 1
      | t.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace =
        depth -= 1
        | depth == 0 =
          break 'done Some i
      | _                                                                    = ()
      i += 1
```

`synonym_substituted` replaces each parameter name in the pattern with its argument, and
`synonym_grouped` is a pattern that is one bracketed group. A binary pattern, `<<6:4, t:8,
..>>` (`synonym_binary`), counts as one: it stands alone, and bracketed it is `VLT0138`,
which is how the rewrite once wrote `examples/binary_pattern.vlt.md` at 3.1.0 into a file
that did not build. Since it may only be the whole pattern of an `is` test, a use anywhere
else is refused by name (`synonym_alone`).

```voltaic
synonym_substituted : &str -> &[String] -> &[String] -> String
synonym_substituted body params arguments =
  | voltaic_lexer.lex body is Ok tokens =
    out  = String.new!
    last = 0
    it = tokens.iter!
    loop
      Some t = it.next! else break
      | &t.kind is TokenKind.Ident name and params.iter!.position (p -> p == name) is Some index =
        out.push_str $ &body[last..t.span.0]
        out.push_str $ &arguments[index]
        last = t.span.1
      | _                                                                                        = ()
    out.push_str $ &body[last..body.len!]
    out
  | _                                   = body.to_string!

synonym_grouped : &str -> bool
synonym_grouped pattern = 'done
  | synonym_binary pattern                                   = true
  | not (pattern.starts_with '(' or pattern.starts_with '[') = false
  | _                                                        =
    depth = 0
    it = pattern.char_indices!
    loop
      Some pair = it.next! else break
      | pair.1 == '(' or pair.1 == '[' =
        depth += 1
      | pair.1 == ')' or pair.1 == ']' =
        depth -= 1
        | depth == 0 =
          break 'done pair.0 + 1 == pattern.len!
    false

synonym_binary : &str -> bool
synonym_binary pattern = pattern.starts_with "<<" and pattern.ends_with ">>"

synonym_alone : &str -> usize -> bool
synonym_alone text at =
  before = text[0..at].trim_end!
  before.ends_with " is" or before.ends_with "\tis"
```

`synonym_line` empties a declaration's line and keeps it, for the reason
[`operator`](operator_call.vlt.md) gives.

```voltaic
synonym_line : &str -> Span -> (usize, usize, String)
synonym_line text span =
  start = (text[0..span.0].rfind '\n').map_or 0 (at -> at + 1)
  end   = (text[span.1..text.len!].find '\n').map_or text.len! (at -> span.1 + at)
  (start, end, String.new!)
```
