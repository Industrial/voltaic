# Statements and blocks

This file reads what goes inside a body: statements, blocks, control flow, conditions,
comprehension qualifiers and effect handlers. The first functions recognise spellings from
other languages or from earlier Voltaic, `let`, `match`, `if`, `while`, `for`, `until`,
`guard` and the old `case`, and refuse them with the current spelling in the help.

```voltaic
import voltaic_diag.Code
import voltaic_lexer.{Span, Trivia}

import crate.ParseError
import crate.expr.{ABOVE_AND_AND, parse_expr, starts_an_operand, word_ahead}
import crate.item.{local_test, starts_a_declaration, walk_item_for_tails}
import crate.operand.{assign_tail, opens_an_over, over_update, try_await}
import crate.pattern.pattern_test
import crate.token.{reserved_word, scan_run}

names_the_beginner_let : &Parser -> bool
names_the_beginner_let p =
  opens =
    | &p.peek!.kind is TokenKind.Ident text and text == "let" = true
    | _                                                       = false
  named =
    | p.peek_at 1 is Some tok and &tok.kind is TokenKind.Ident _ = true
    | _                                                          = false
  opens and named and (p.peek_at 2).is_some_and (t -> t.kind == TokenKind.Eq or t.kind == TokenKind.Colon)

names_the_beginner_match : &Parser -> bool
names_the_beginner_match p =
  opens =
    | &p.peek!.kind is TokenKind.Ident text and text == "match" = true
    | _                                                         = false
  opens and (p.peek_at 1).is_some_and (t -> not (t.kind == TokenKind.Eq or t.kind == TokenKind.Newline)) and (p.peek_at 2).is_some_and (t -> t.kind == TokenKind.Newline) and (p.peek_at 3).is_some_and (t -> t.kind == TokenKind.Indent)

names_the_retired_until : &Parser -> bool
names_the_retired_until p =
  | &p.peek!.kind is TokenKind.Ident text and text == "until" = true
  | _                                                         = false

names_the_retired_for : &Parser -> bool
names_the_retired_for p =
  opens =
    | &p.peek!.kind is TokenKind.Ident text and text == "for" = true
    | _                                                       = false
  named =
    | p.peek_at 1 is Some tok and &tok.kind is TokenKind.Ident _ = true
    | _                                                          = false
  opens and named and (p.peek_at 2).is_some_and (t -> t.kind == TokenKind.Ident "in".to_string!)

names_the_retired_while : &Parser -> bool
names_the_retired_while p =
  opens =
    | &p.peek!.kind is TokenKind.Ident text and text == "while" = true
    | _                                                         = false
  | not opens = false
  | _         =
    | p.peek_at 1 is Some tok =
      | &tok.kind is TokenKind.Eq or TokenKind.ColonEq or TokenKind.Colon or TokenKind.Newline = false
      | _                                                                                      = true
    | p.peek_at 1 is None     = false

pub(crate) names_the_retired_if : &Parser -> bool
names_the_retired_if p =
  opens =
    | &p.peek!.kind is TokenKind.Ident text and text == "if" = true
    | _                                                      = false
  | not opens = false
  | _         =
    | p.peek_at 1 is Some tok =
      | &tok.kind is TokenKind.Eq or TokenKind.ColonEq or TokenKind.Colon or TokenKind.Newline = false
      | _                                                                                      = true
    | p.peek_at 1 is None     = false

pub(crate) retired_if : &Parser -> ParseError
retired_if p = ParseError.with_help Code.RetiredSpelling "`if` is no longer a keyword".to_string! "write a ladder: `if c` is the row `| c =`, each `else if d` is a further row `| d =`, and `else` is the row `| _ =`, with the bodies indented under them as before. A ladder binds like any value (`x =` with the rows indented under it), and a blank line ends one. Row 99 wave 2 deleted the keyword: the ladder lowers to the same Rust `if`, and one construct is one spelling" p.peek_span!

names_the_retired_guard : &Parser -> bool
names_the_retired_guard p =
  opens =
    | &p.peek!.kind is TokenKind.Ident text and text == "guard" = true
    | _                                                         = false
  | not opens = false
  | _         =
    depth : i32 = 0
    i           = 1
    tested      = false
    'done
      loop
        Some tok = p.peek_at i else break
        | &tok.kind is TokenKind.Kw (Keyword.Is) and depth == 0                                   =
          tested = true
        | &tok.kind is TokenKind.Kw (Keyword.Else) and depth == 0                                 =
          break 'done tested
        | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace                 =
          depth += 1
        | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace                 =
          depth -= 1
        | &tok.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof =
          break 'done false
        | _                                                                                       = ()
        i += 1
      false
```

`arm_body` reads the body of an arm or row: an inline `return`, `break` or `continue`, or
an expression with an optional assignment. `bind_block` reads `do` with an indented body,
`do .method`, or the handler scope `do h` (below), and `block_expr` a plain indented block.

```voltaic
pub(crate) arm_body : &mut Parser -> Result Expr ParseError
arm_body p =
  start = p.peek_span!.0
  | (inline_exit p)? is Some exit =
    body = p.one_statement exit start
    Ok (Expr.Block label: None body: body span: (start, p.prev_span!.1))
  | _                             =
    value = parse_expr p 0
    ~assign_tail p value start

inline_exit : &mut Parser -> Result (Option Expr) ParseError
inline_exit p =
  start = p.peek_span!.0
  | p.check (&TokenKind.Kw Keyword.Return)                                            =
    p.advance!
    value =
      | p.at_statement_end! = None
      | _                   = Some $ Box.new $ parse_expr p 0
    Ok $ Some (Expr.Return value: value span: (start, p.prev_span!.1))
  | p.check (&TokenKind.Kw Keyword.Break) or p.check (&TokenKind.Kw Keyword.Continue) = ~control_flow p
  | _                                                                                 = Ok None

pub(crate) bind_block : &mut Parser -> usize -> Result Expr ParseError
bind_block p start =
  opens_a_block = (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Newline)
  | opens_a_block =
    p.advance!
    body = p.statement_block "expected an indented `do` body"
    Ok (Expr.Do body: body form: DoForm.Unresolved span: (start, p.prev_span!.1))
  | _             =
    names_a_method = (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Dot)
    | not names_a_method and opens_a_handled_do p = ~handler_scope p start
    | not names_a_method                          = Err $ reserved_word p
    | _                                           =
      p.advance!
      p.advance!
      method = p.ident "expected a method name after `do .`"
      body   = p.statement_block "expected an indented `do` body"
      Ok (Expr.BindBlock method: method body: body span: (start, p.prev_span!.1))

pub(crate) block_expr : &mut Parser -> Option String -> usize -> Result Expr ParseError
block_expr p label start =
  body = p.statement_block "expected an indented block"
  Ok (Expr.Block label: label body: body span: (start, p.prev_span!.1))
```

`settle_arm` collapses a block body holding one expression into the expression, moving its
trailing comment out, so the arm prints on one line.

```voltaic
pub(crate) settle_arm : Expr -> Option Trivia -> (Expr, Option Trivia)
settle_arm body trailing =
  | body is Expr.Block { label = None, body = block, span } and settles (&block) trailing =
    only    = block.stmts[0].clone!
    comment = only.trailing.or trailing
    | collapses $ &only.expr = (only.expr, comment)
    | _                      =
      bare = Stmt trailing: None ...only
      rebuilt = Block
        stmts: vec bare
        span: block.span
      (Expr.Block label: None body: rebuilt span: span, comment)
  | body is other                                                                         = (other, trailing)

settles : &Block -> &Option Trivia -> bool
settles block trailing =
  | block.stmts.as_slice! is [only] = only.leading.is_empty! and (trailing.is_none! or only.trailing.is_none!)
  | _                               = false

collapses : &Expr -> bool
collapses expr =
  | expr is Expr.Assign { .. } = true
  | expr is other              = not other.is_statement_form!

pub(crate) names_the_retired_case : &Parser -> bool
names_the_retired_case p = 'done
  opens =
    | &p.peek!.kind is TokenKind.Ident text and text == "case" = true
    | _                                                        = false
  | not opens = false
  | _         =
    i       = 1
    last_of = false
    loop
      | p.peek_at i is Some tok =
        | &tok.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof =
          break 'done ~last_of and i > 2
        | &tok.kind is TokenKind.Eq or TokenKind.ColonEq and i == 1                               =
          break 'done false
        | &tok.kind is TokenKind.Ident text                                                       =
          last_of = text == "of"
        | _                                                                                       =
          last_of = false
      | p.peek_at i is None     =
        break 'done ~last_of and i > 2
      i += 1

pub(crate) retired_case : &Parser -> ParseError
retired_case p = ParseError.with_help Code.RetiredSpelling "`case … of` is no longer a construct".to_string! "write a ladder of pattern rows: each arm `P -> body` is the row `| e is P = body`, a guard `P | g ->` is `| e is P and g =`, and `_ ->` is `| _ =`, with the bodies indented under them as before. Rows that all test one scrutinee are a `match`, so rustc still checks that they are exhaustive. Row 99 wave 2 deleted the keywords: one construct is one spelling" p.peek_span!
```

`check_callback_tails` walks every item for a `return` in a callback tail. `ladder_condition`
reads a row's condition, operands joined by `&&` or `and`, and `condition_operand` one operand, an
expression or a pattern test.

```voltaic
pub(crate) check_callback_tails : &Program -> Vec ParseError
check_callback_tails program =
  mut found = Vec.new!
  it = (&program.items).into_iter!
  loop
    Some item = it.next! else break
    walk_item_for_tails item found
  found

pub(crate) ladder_condition : &mut Parser -> Result Condition ParseError
ladder_condition p =
  | not holds_a_pattern_test p false (&TokenKind.Kw Keyword.Is) = Ok $ Condition.plain $ parse_expr p 0
  | _                                                           =
    operands = vec $ condition_operand p
    loop
      | not p.check (&TokenKind.AndAnd) and not word_ahead p "and" =
        break
      p.advance!
      operands.push (condition_operand p)
    | p.check (&TokenKind.OrOr) or p.check (&TokenKind.Kw Keyword.Or) = Err $ ParseError.r#with Code.ExpectedToken "a condition holding a pattern test joins with `and` only: Rust's let-chains do not admit `||`. Split the condition into rows, or bracket the `or`" p.peek_span!
    | _                                                               = Ok $ Condition operands: operands

pub(crate) condition_operand : &mut Parser -> Result ConditionOperand ParseError
condition_operand p =
  | not holds_a_pattern_test p true (&TokenKind.Kw Keyword.Is) = Ok $ ConditionOperand.Expr $ parse_expr p ABOVE_AND_AND
  | _                                                          =
    source = parse_expr p ABOVE_AND_AND
    | &source is Expr.Is { inner, pattern, .. } =
      at = pattern.span!
      p.r#errors.retain (e -> e.code != Code.PatternTestBinds or e.span != at)
      Ok (ConditionOperand.Pattern pattern: pattern.clone! source: (inner.as_ref!.clone!))
    | _                                         =
      (p.expect (&TokenKind.Kw Keyword.Is) "expected `is` before the pattern")?
      Ok (ConditionOperand.Pattern pattern: (pattern_test p) source: source)
```

`handler_scope` reads a handled block, binding its handler first
([doc 114](<../../../docs/114 - 116 - User-Declared Effects.md>)). It opens on `with h` and,
since #526, on `do h`, Voltaic 4's spelling ([doc 141 §7.3](<../../../docs/141 - Names, Records and Declarations.md#73-with-culled-q19>)):
`opens_a_handled_do` is a `do` followed on its line by an expression, outside brackets, and
then by an indented block, which neither do-notation (`do` then a line break) nor the named
bind (`do .method`) can be, and which was a parse error before, so the two spellings build
the same block. `control_flow` reads
the statements that start with a keyword: `loop`, `for`, `break`, `continue`, `return` and
labelled blocks, after refusing the retired spellings.

```voltaic
opens_a_handler : &Parser -> bool
opens_a_handler p = p.check (&TokenKind.Kw Keyword.With) and not (p.peek_at 2).is_some_and (t -> t.kind == TokenKind.Eq)

opens_a_handled_do : &Parser -> bool
opens_a_handled_do p = 'done
  | not (p.peek_at 1).is_some_and (t -> not (t.kind is TokenKind.Newline or TokenKind.Eq or TokenKind.Label _ or TokenKind.Eof)) = false
  | _                                                                                                                            =
    depth = 0
    i     = 1
    loop
      Some tok = p.peek_at i else break 'done false
      | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace = depth += 1
      | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace = depth -= 1
      | &tok.kind is TokenKind.Newline and depth == 0                           = break 'done ~(p.peek_at (i + 1)).is_some_and (t -> t.kind == TokenKind.Indent)
      | &tok.kind is TokenKind.Eof                                              = break 'done false
      | depth == 0 and tok.kind == TokenKind.Dedent                             = break 'done false
      | _                                                                       = ()
      i += 1

handler_scope : &mut Parser -> usize -> Result Expr ParseError
handler_scope p start =
  marker = p.peek_span!
  p.advance!
  value = parse_expr p 0
  bound = (start, p.prev_span!.1)
  body  = p.statement_block "expected an indented `with` body: the code its handler handles"
  end   = p.prev_span!.1
  binder = Stmt
    expr: Expr.Binding $ Box.new (Binding
      pattern: Pattern.Binding $ Ident text: voltaic_ast.HANDLER.to_string! span: marker
      ty: None
      value: value
      is_mut: false
      r#otherwise: None
      span: bound)
    span: bound
    leading: Vec.new!
    trailing: None
  stmts = vec binder
  stmts.extend body.stmts
  Ok $ Expr.Block label: None body: (Block stmts: stmts span: (start, end)) span: (start, end)

pub(crate) control_flow : &mut Parser -> Result (Option Expr) ParseError
control_flow p =
  start = p.peek_span!.0
  label =
    | &p.peek!.kind is TokenKind.Label text =
      owned = text.clone!
      p.advance!
      Some owned
    | _                                     = None
  | label.is_none! and opens_a_handler p            = (handler_scope p start).map Some
  | names_the_retired_guard p                       = Err $ ParseError.with_help Code.RetiredSpelling "`guard` is no longer a statement keyword".to_string! "write the pattern first, as a binding with an `else` tail: `guard e is Some v else …` is `Some v = e else …`. Row 99 wave 2 deleted the keyword: the tail lowers to the same let-else, and one spelling is one meaning" p.peek_span!
  | names_the_beginner_let p                        = Err $ ParseError.with_help Code.RetiredSpelling "`let` is not a keyword here".to_string! "a binding is written `n = 3`, with no `let`; a mutable one is `mut n = 3`, and a type goes after a colon, `n : i32 = 3`" p.peek_span!
  | names_the_beginner_match p                      = Err $ ParseError.with_help Code.RetiredSpelling "`match` is not a keyword here".to_string! "write the arms as pattern rows under a binding or a call, each `| x is Some n = body`, and `| _ = body` for the rest; rows that all test one scrutinee lower to a Rust `match`, so rustc still checks that they are exhaustive" p.peek_span!
  | names_the_retired_until p                       = Err $ ParseError.with_help Code.RetiredSpelling "`until` is no longer a loop keyword".to_string! "write a `loop` whose first statement leaves when the condition holds: `until c` is `loop`, then the row `| c = break`. Row 99 wave 2 deleted it: `until` lowered to exactly that and could not take a pattern test" p.peek_span!
  | names_the_retired_if p                          = Err $ retired_if p
  | names_the_retired_while p                       = Err $ ParseError.with_help Code.RetiredSpelling "`while` is no longer a loop keyword".to_string! "write a `loop` whose first statement leaves: `while c` is `loop`, then the row `| not (c) = break`, and `while e is p` is `loop`, then `p = e else break`. Row 99 wave 2 deleted the keyword: such a loop lowers to the same Rust `while` and `while let`, and one construct is one spelling" p.peek_span!
  | names_the_retired_for p                         = Err $ ParseError.with_help Code.RetiredSpelling "`for` is no longer a loop keyword".to_string! "write a `loop` over a cursor: `for x in e` is `mut it = e.into_iter ()`, then `loop` whose first statement is `Some x = it.next () else break`, with the body indented under it as before. Row 99 wave 2 deleted the keyword: such a loop lowers to the same Rust `for`, and one construct is one spelling" p.peek_span!
  | p.check (&TokenKind.Kw Keyword.Loop)            =
    p.advance!
    body = p.statement_block "expected an indented loop body"
    Ok $ Some (Expr.Loop body: body label: label span: (start, p.prev_span!.1))
  | label.is_some! and p.check (&TokenKind.Newline) = (block_expr p label start).map Some
  | _                                               =
    | label is Some named =
      message = format "expected `loop` or an indented block after the label `'{named}`"
      Err $ ParseError.r#with Code.ExpectedToken message p.peek_span!
    | _                   =
      | p.check (&TokenKind.Kw Keyword.Break)    =
        p.advance!
        break_label =
          | &p.peek!.kind is TokenKind.Label text =
            owned = text.clone!
            p.advance!
            Some owned
          | _                                     = None
        value =
          | p.at_statement_end! = None
          | _                   = Some $ Box.new $ parse_expr p 0
        Ok $ Some (Expr.Break label: break_label value: value span: (start, p.prev_span!.1))
      | p.check (&TokenKind.Kw Keyword.Continue) =
        p.advance!
        continue_label =
          | &p.peek!.kind is TokenKind.Label text =
            owned = text.clone!
            p.advance!
            Some owned
          | _                                     = None
        Ok $ Some (Expr.Continue label: continue_label span: (start, p.prev_span!.1))
      | p.check (&TokenKind.Or)                  = p.ladder!.map Some
      | _                                        = Ok None
```

`holds_a_pattern_test` looks ahead for `is` before the end of a condition: a line end, an
unbalanced closing bracket, or an unbracketed `else`, `->` or `=`. The `=` is what ends a
ladder row's, guard's or `match` row's condition, so a bare pattern-test body,
`| n > 1 = x is P`, is not mistaken for the condition's (#675). For one operand it also stops at
`&&`, `||`, `or`, and an `and` with an operand after it, which `joins_a_condition` recognises:
the words join conditions as the symbols do ([doc 139 §3.1](<../../../docs/139 - Voltaic 4 Tokens.md#31-the-40-spelling-and-the-grammar>)).

`modified_block` reads `async`, `unsafe` and `try` blocks, and `value_with_else` a value
followed by an `else` fallback.

```voltaic
pub(crate) holds_a_pattern_test : &Parser -> bool -> &TokenKind -> bool
holds_a_pattern_test p one_operand marker =
  depth : i32 = 0
  i           = 0
  'done
    loop
      Some tok = p.peek_at i else break
      | &tok.kind is kind and depth == 0 and kind == marker                                     =
        break 'done true
      | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace                 =
        depth += 1
      | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace                 =
        depth -= 1
        | depth < 0 =
          break 'done false
      | &tok.kind is TokenKind.AndAnd or TokenKind.OrOr and depth == 0 and one_operand          =
        break 'done false
      | depth == 0 and one_operand and joins_a_condition p i                                    =
        break 'done false
      | &tok.kind is TokenKind.Kw (Keyword.Else) and depth == 0                                 =
        break 'done false
      | &tok.kind is TokenKind.Arrow or TokenKind.Eq and depth == 0                             =
        break 'done false
      | &tok.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof =
        break 'done false
      | _                                                                                       = ()
      i += 1
    false

joins_a_condition : &Parser -> usize -> bool
joins_a_condition p at =
  | p.peek_at at is Some tok =
    | at > 0 and (p.peek_at (at - 1)).is_some_and (t -> t.kind == TokenKind.Dot) = false
    | &tok.kind is TokenKind.Kw (Keyword.Or)                                     = true
    | &tok.kind is TokenKind.Ident word and word == "and"                        = (p.peek_at (at + 1)).is_some_and (t -> starts_an_operand $ &t.kind)
    | _                                                                          = false
  | _                        = false

pub(crate) modified_block : &mut Parser -> Keyword -> usize -> Result Expr ParseError
modified_block p kw start =
  p.advance!
  is_move =
    | kw is Keyword.Async = p.eat_keyword Keyword.Move
    | _                   = false
  | is_move and not p.check (&TokenKind.Newline) = Err $ ParseError.expected "expected a line break and an indented body after `async move`" p.peek_span!
  | _                                            =
    word = kw.text!
    body = p.statement_block (&format "expected an indented `{word}` body")
    span = (start, p.prev_span!.1)
    | kw is Keyword.Async  = Ok (Expr.AsyncBlock body: body is_move: is_move span: span)
    | kw is Keyword.Unsafe = Ok (Expr.UnsafeBlock body: body span: span)
    | _                    = unreachable "only `async` and `unsafe` modify a block"

pub(crate) else_yields_a_value : &Parser -> bool
else_yields_a_value p =
  depth : i32 = 0
  i           = 0
  'done
    loop
      Some tok = p.peek_at i else break
      | &tok.kind is TokenKind.Kw (Keyword.Else) and depth == 0                               =
        break 'done ~(p.peek_at (i + 1)).is_some_and (next -> not leaves (&next.kind))
      | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace               =
        depth += 1
      | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace               =
        depth -= 1
        | depth < 0 =
          break 'done false
      | &tok.kind is TokenKind.Eof                                                            =
        break 'done false
      | &tok.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent and depth == 0 =
        break 'done false
      | _                                                                                     = ()
      i += 1
    false

leaves : &TokenKind -> bool
leaves (TokenKind.Newline or TokenKind.Label _ or TokenKind.Kw (Keyword.Return) or TokenKind.Kw (Keyword.Break) or TokenKind.Kw (Keyword.Continue)) = true
leaves _ = false

pub(crate) value_with_else : &mut Parser -> Result Expr ParseError
value_with_else p =
  outer = p.bare_else
  p.bare_else = false
  parsed = ~parse_expr p 0
  p.bare_else = outer
  parsed
```

`qualifiers` reads the clauses of a comprehension, draws `pattern <- source` and guards,
with `pattern_draw` reading one draw. `reaches_a_draw_arrow` and `reaches_a_fat_arrow` look
ahead on the current line, and `return_in_tail` checks one block.

```voltaic
draws_a_pattern : &Parser -> bool
draws_a_pattern p =
  depth : i32 = 0
  i           = 0
  'done
    loop
      Some tok = p.peek_at i else break
      | &tok.kind is TokenKind.Ident word and depth == 0 and word == "in"       =
        break 'done ~i > 0
      | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace =
        depth += 1
      | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace =
        depth -= 1
        | depth < 0 =
          break 'done false
      | &tok.kind is TokenKind.Comma and depth == 0                             =
        break 'done false
      | &tok.kind is TokenKind.Eof                                              =
        break 'done false
      | _                                                                       = ()
      i += 1
    false

pattern_draw : &mut Parser -> Result Qualifier ParseError
pattern_draw p =
  start = p.peek_span!.0
  held  = crate.pattern.pattern p
  | not matches_every_element (&held)               = Err $ ParseError.expected "a generator's pattern must match every element; draw a name and test it in a guard instead" (start, p.prev_span!.1)
  | p.peek!.kind != TokenKind.Ident "in".to_string! = Err $ ParseError.expected "expected `in` after the generator's pattern" p.peek_span!
  | _                                               =
    p.advance!
    source = parse_expr p 0
    Ok (Qualifier.Draw pattern: held source: source)

matches_every_element : &Pattern -> bool
matches_every_element (Pattern.Literal { .. } or Pattern.Range { .. } or Pattern.Or _ or Pattern.Binary { .. }) = false
matches_every_element (Pattern.Tuple { items, .. }) = items.iter!.all matches_every_element
matches_every_element (Pattern.Apply { args, .. }) = args.iter!.all matches_every_element
matches_every_element (Pattern.As { inner, .. }) = matches_every_element inner
matches_every_element _ = true

pub(crate) qualifiers : &mut Parser -> Result (Vec Qualifier) ParseError
qualifiers p =
  start     = p.peek_span!.0
  mut found = Vec.new!
  loop
    named =
      | p.peek!.kind is TokenKind.Ident _ = true
      | _                                 = false
    is_draw = named and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Ident "in".to_string!)
    | is_draw           =
      name = p.ident "expected a name before `in`"
      p.advance!
      source = parse_expr p 0
      found.push (Qualifier.Draw pattern: (Pattern.Binding name) source: source)
    | draws_a_pattern p = found.push (pattern_draw p)
    | _                 = found.push (Qualifier.Guard $ parse_expr p 0)
    p.skip_layout!
    | not p.check (&TokenKind.Comma) =
      break
    p.advance!
    p.skip_layout!
  | not found.iter!.any draws = Err $ ParseError.expected "a comprehension draws from at least one source, written `name in source`" (start, p.prev_span!.1)
  | _                         = Ok found

draws : &Qualifier -> bool
draws (Qualifier.Draw { .. }) = true
draws _ = false

pub(crate) reaches_a_draw_arrow : &Parser -> bool
reaches_a_draw_arrow p =
  depth : i32 = 0
  i           = 0
  'done
    loop
      Some tok = p.peek_at i else break
      | &tok.kind is TokenKind.DrawArrow and depth == 0                                         =
        break 'done true
      | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace                 =
        depth += 1
      | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace                 =
        depth -= 1
        | depth < 0 =
          break 'done false
      | &tok.kind is TokenKind.Eq and depth == 0                                                =
        break 'done false
      | &tok.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof =
        break 'done false
      | _                                                                                       = ()
      i += 1
    false

pub(crate) reaches_a_fat_arrow : &Parser -> Option Span
reaches_a_fat_arrow p =
  depth : i32 = 0
  i           = 0
  'done
    loop
      Some tok = p.peek_at i else break
      | &tok.kind is TokenKind.FatArrow and depth == 0                                          =
        break 'done Some tok.span
      | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace                 =
        depth += 1
      | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace                 =
        depth -= 1
        | depth < 0 =
          break 'done None
      | &tok.kind is TokenKind.Eq and depth == 0                                                =
        break 'done None
      | &tok.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof =
        break 'done None
      | _                                                                                       = ()
      i += 1
    None

pub(crate) return_in_tail : &Block -> Vec ParseError
return_in_tail block =
  mut found = Vec.new!
  scan_run (&block.stmts) false found
  found
```

`stmt` reads one statement: a local declaration, a binding, an `over` update, a control
statement or an expression with an optional assignment, with its comments.

```voltaic
pub(super) stmt : &mut Parser -> Result Stmt ParseError
stmt p =
  leading = p.peek_leading!
  start   = p.peek_span!.0
  (local_test p)?
  | starts_a_declaration p =
    declared = p.item!
    end      = p.prev_span!.1
    trailing =
      | p.check (&TokenKind.Newline) =
        taken = p.peek!.trailing.clone!
        p.advance!
        taken
      | _                            = None
    wrapped = Expr.Item
      item: Box.new declared
      span: (start, end)
    Ok (Stmt expr: wrapped span: (start, end) leading: Vec.new! trailing: trailing)
  | opens_an_over p        =
    found    = over_update p start
    end      = p.prev_span!.1
    trailing = p.newline_with_trailing "expected a line break after the statement"
    Ok (Stmt expr: found span: (start, end) leading: leading trailing: trailing)
  | _                      =
    flow = control_flow p
    | flow is Some found =
      end      = p.prev_span!.1
      trailing = p.newline_with_trailing "expected a line break after the statement"
      Ok (Stmt expr: found span: (start, end) leading: leading trailing: trailing)
    | _                  =
      expr =
        | p.check (&TokenKind.Kw Keyword.Return) =
          p.advance!
          value =
            | p.at_statement_end! = None
            | _                   = Some $ Box.new $ parse_expr p 0
          Expr.Return value: value span: (start, p.prev_span!.1)
        | p.try_draw!? is Some drawn             = drawn
        | (try_await p)? is Some awaited         = awaited
        | p.try_binding!? is Some bound          = Expr.Binding $ Box.new bound
        | _                                      =
          value = parse_expr p 0
          assign_tail p value start
      end      = p.prev_span!.1
      trailing = p.newline_with_trailing "expected a line break after the statement"
      Ok (Stmt expr: expr span: (start, end) leading: leading trailing: trailing)
```

`fold_cursor_loops` turns the cursor idiom, `mut it = xs.iter ()` followed by a `loop` whose
first line is `Some x = it.next () else break`, into a `for` loop when the cursor is used
nowhere else ([doc 65](<../../../docs/65 - 71 - Cursor Support.md>)). `cursor_loop` checks
one pair of statements, and the helpers below it check the shape.

The cursor may be written without `mut`, since 4.0 infers it
([doc 140 §4.4](<../../../docs/140 - 141 - What Is Implicit.md#44-the-migrator>)), and the
fold is the same `for` either way, which is what lets `migrate4/mut` delete a cursor's `mut`
under an identity gate. Without `mut` a cursor named in an enclosing block, or among the
function's parameters, may be an assignment to that name under #511's `=` rather than a new
binding, and the fold would drop the assignment, so `bound_outside` leaves such a loop
unfolded: it walks back from the binding to the line that heads the function, reading each
token at the shallowest depth seen so far, which is the enclosing blocks' and the head's.

```voltaic
pub(crate) fold_cursor_loops : Vec Stmt -> &Parser -> Vec Stmt
fold_cursor_loops stmts p =
  out = Vec.new!
  i   = 0
  loop
    | i >= stmts.len!                                                                                            =
      break
    | i + 1 < stmts.len! and cursor_loop (&stmts[i]) (&stmts[i + 1]) (stmts.split_at (i + 2)).1 p is Some folded =
      out.push folded
      i += 2
    | _                                                                                                          =
      out.push stmts[i].clone!
      i += 1
  out

cursor_loop : &Stmt -> &Stmt -> &[Stmt] -> &Parser -> Option Stmt
cursor_loop first second after p =
  | &first.expr is Expr.Binding held =
    | &held.pattern is Pattern.Binding cursor =
      | held.ty.is_some! or held.r#otherwise.is_some! or first.trailing.is_some! or not second.leading.is_empty! = None
      | _                                                                                                        =
        | &second.expr is Expr.Loop { body, label, span } =
          split = body.stmts.split_first!?
          head  = split.0
          | &head.expr is Expr.Binding step =
            | step.is_mut or step.ty.is_some! or head.trailing.is_some! or not step.r#otherwise.as_ref!.is_some_and lone_break or not steps (&step.value) (&cursor.text) = None
            | _                                                                                                                                                          =
              binder  = next_binder $ &step.pattern
              shadows = not held.is_mut and bound_outside p.tokens! (&cursor.text) first.span.0
              | p.mentions_within (&cursor.text) second.span != 1 or not unused_after after (&cursor.text) p or shadows = None
              | _                                                                                                       =
                mut rest = split.1.to_vec!
                | not head.leading.is_empty! and not rest.is_empty! =
                  mut moved = head.leading.clone!
                  moved.append (&mut rest[0].leading)
                  rest[0].leading = moved
                source = unwrap_into_iter $ &held.value
                whole  = (first.span.0, span.1)
                Some $ Stmt
                  expr: Expr.For
                    binder: binder
                    source: Box.new source.0
                    body: Block stmts: rest span: body.span
                    label: label.clone!
                    cursor: Some $ cursor.clone!
                    into_iter: source.1
                    span: whole
                  span: whole
                  leading: first.leading.clone!
                  trailing: second.trailing.clone!
          | _                               = None
        | _                                               = None
    | _                                       = None
  | _                                = None

lone_break : &Block -> bool
lone_break block =
  | block.stmts.as_slice! is [only] and only.leading.is_empty! and only.trailing.is_none! =
    | &only.expr is Expr.Break { label = None, value = None, .. } = true
    | _                                                           = false
  | _                                                                                     = false

steps : &Expr -> &str -> bool
steps value cursor =
  | value is Expr.Dot { recv, name, args, .. } and name.text == "next" and unit_arguments args =
    | recv.as_ref! is Expr.Ident named = named.text == cursor
    | _                                = false
  | _                                                                                          = false

unit_arguments : &[Expr] -> bool
unit_arguments args =
  | args.is_empty!             = true
  | args is [Expr.Unit { .. }] = true
  | _                          = false

next_binder : &Pattern -> Option Ident
next_binder pattern =
  | pattern is Pattern.Apply { path, args, .. } =
    | path == "Some" and args.as_slice! is [Pattern.Binding named] = Some $ named.clone!
    | path == "Some" and args.as_slice! is [Pattern.Wildcard at]   = Some $ Ident text: "_".to_string! span: (*at)
    | _                                                            = None
  | _                                           = None

unused_after : &[Stmt] -> &str -> &Parser -> bool
unused_after after cursor p =
  | after.last! is Some last = p.rebound_first cursor (after[0].span.0, last.span.1)
  | _                        = true

bound_outside : &[Token] -> &str -> usize -> bool
bound_outside toks name from =
  wanted = TokenKind.Ident $ name.to_string!
  | toks.iter!.position (t -> t.span.0 >= from and t.kind == wanted) is Some at =
    depths : Vec i64 = Vec.new!
    depth : i64      = 0
    walk = toks[0..at].iter!
    loop
      Some t = walk.next! else break
      depths.push depth
      | t.kind == TokenKind.Indent = depth += 1
      | t.kind == TokenKind.Dedent = depth -= 1
    floor   = depth
    on_head = false
    'done
      back = (0..at).rev!
      loop
        Some j = back.next! else break
        d     = depths[j]
        floor = floor.min d
        kind  = &toks[j].kind
        | *kind == wanted and d == floor and floor < depth                                                          =
          break 'done true
        | floor == 0 and *kind == TokenKind.Newline and on_head                                                     =
          break
        | floor == 0 and not (*kind == TokenKind.Newline or *kind == TokenKind.Indent or *kind == TokenKind.Dedent) =
          on_head = true
      false
  | _                                                                           = false

unwrap_into_iter : &Expr -> (Expr, bool)
unwrap_into_iter value =
  | value is Expr.Dot { recv, name, args, .. } and name.text == "into_iter" and unit_arguments args =
    | recv.as_ref! is Expr.Paren { inner, .. } = (inner.as_ref!.clone!, true)
    | _                                        = (recv.as_ref!.clone!, true)
  | _                                                                                               = (value.clone!, false)
```
