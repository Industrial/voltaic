# Lexing

`lex` is the crate's entry point: it runs a `Lexer` over the whole source and returns the
tokens, ending in `Eof`, or the first error.

```voltaic
import crate.keyword.Keyword
import crate.scan.{is_ident_continue, is_ident_start, is_superscript, scan_byte, scan_comment, scan_cstring, scan_number, scan_operator, scan_quote, scan_raw_ident, scan_raw_string, scan_rust_block, scan_token_tree}
import crate.scan_rust.{attribute_text, scan_string, trim_comment}
import crate.{Span, Token, TokenKind, Trivia, TriviaKind}

pub lex : &str -> Result (Vec Token) LexError
lex src = ~(Lexer.new src).run!
```

`LexError` is a lexical failure: its diagnostic code, a message, the span and optional help.
`offset_by` shifts it when the error came from a fragment lexed on its own.

```voltaic
@derive Debug Clone PartialEq Eq
pub data LexError
  pub code    Code
  pub message String
  pub span    Span
  pub help    (Option String)

  pub(crate) offset_by : mut Self -> usize -> Self
  offset_by base =
    span = (span.0 + base, span.1 + base)
    it
```

`Lexer` holds the cursor, the tokens so far, the stack of indentation widths, the trivia
waiting to attach to the next token, the open brackets, a trailing comment for the current
line, and two flags: whether the cursor is at the start of a line, and whether that line
continues the previous one.

`run` measures the first line, calls `step` until the end, then `finish`. `step` scans one
thing: a newline, which either ends the line or, when the line ends on an operator or the
next line starts with `>>>`, `<<<` or a deeper `.method`, continues it; a comment or an
attribute, which becomes trivia; or a token, scanned by `scan_token`. After a `rust` keyword
or a macro's `!`, the indented body that follows is taken whole as one `RustBlock` or
`MacroBody` token. A `!` glued to a `.member` never opens a body: Rust has no method
macros, so `x.f!` is the no-argument call of
[doc 139 §6.1](<../../../docs/139 - Voltaic 4 Tokens.md#61-the-40-spelling-and-the-lexing-rule>),
and a bracket glued after it, `counts.borrow_mut![at]`, is an index. `after_a_member`
is that test.

`start_of_line` skips blank lines, which become blank-line trivia, and comment and attribute
lines, then compares the indentation with the stack in `sync_indent`: a deeper line pushes
an `Indent`, a shallower one pops a `Dedent` for each level it closes and must land on a
level that was open. Inside brackets a closing bracket at the start of a line changes no
level ([doc 59](<../../../docs/59 - 65 - Layout Inside Brackets.md>)). A tab in the
indentation is refused. `end_of_line` emits the `Newline` and hangs the line's trailing
comment on it. `finish` refuses a bracket left open, closes every level and emits `Eof`.

`push` is the one place a token is made: it attaches the pending trivia and records whether
the token opens a continuation line. `#[…]` is refused with a pointer to the `@` spelling
([doc 22](<../../../docs/22 - 18 - Attributes.md>)).

```voltaic
pub(crate) data Lexer
  cur           Cursor<'a>
  toks          (Vec Token)
  indents       (Vec usize)
  pending       (Vec Trivia)
  open_delims   (Vec (usize, usize))
  trailing      (Option Trivia)
  at_line_start bool
  continued     bool

  pub(crate) run : mut Self -> Result (Vec Token) LexError
  run =
    it.start_of_line!?
    loop
      | not not cur.is_eof! =
        break
      it.step!
    it.finish!?
    Ok toks

  step : Result () LexError
  step =
    ws = cur.eat_spaces! > 0

    | cur.is_eof!                                                                                                                = Ok ()
    | cur.peek! == Some '\n'                                                                                                     =
      trailing_continues = toks.last!.is_some_and (t -> t.kind.continues_line!)
      cur.bump!
      at_line_start = true
      | trailing_continues or it.next_line_continues! =
        continued = true
        cur.eat_spaces!
        Ok ()
      | _                                               =
        it.end_of_line!
        it.start_of_line!?
        Ok ()
    | cur.peek! == Some '\r'                                                                                                     =
      cur.bump!
      Ok ()
    | it.scan_dashes! or it.scan_hash! or it.at_line_start and cur.peek! == Some '@' and it.in_braces! and it.scan_at! = Ok ()
    | _                                                                                                                               =
      start = cur.pos!
      kind = it.scan_token!
      opens_a_rust_block = kind == TokenKind.Kw Keyword.Rust
      opens_a_macro_body = kind == TokenKind.Bang and not ws and toks.last!.is_some_and (t -> t.kind.is_ident! and t.span.1 == start) and not after_a_member (&toks)
      it.track_delims (&kind) start
      it.push kind (start, cur.pos!) ws

      | opens_a_macro_body = ~it.scan_macro_body!
      | _                  =
        | opens_a_rust_block =
          base       = *indents.last!.expect "the base level is never popped"
          body_start = cur.pos!
          | scan_rust_block (&mut cur) base is Some code = it.push (TokenKind.RustBlock code) (body_start, cur.pos!) true
          | scan_rust_block (&mut cur) base is None      = ()
        Ok ()

  scan_macro_body : Result () LexError
  scan_macro_body =
    mark   = cur.mark!
    spaced = cur.eat_spaces! > 0
    opener =
      | cur.peek! is Some '{' = Some '{'
      | cur.peek! is Some '(' = Some '('
      | cur.peek! is Some '[' = Some '['
      | _                          = None
    | opener is Some open =
      at = cur.pos!
      (scan_token_tree $ &mut cur)?
      end  = cur.pos!
      text = cur.slice (at, end)
      code = ((text.get (1..text.len! - 1)).unwrap_or "").to_string!
      it.push (TokenKind.MacroBody open: open code: code indented: false) (at, end) spaced
      Ok ()
    | _                   =
      cur.reset_to mark
      base       = *indents.last!.expect "the base level is never popped"
      body_start = cur.pos!
      | scan_rust_block (&mut cur) base is Some code = it.push (TokenKind.MacroBody open: '{' code: code indented: true) (body_start, cur.pos!) true
      | _                                                 = cur.reset_to body_start
      Ok ()

  scan_token : &mut Self -> Result TokenKind LexError
  scan_token =
    ch = cur.peek!.expect "step checked for eof"

    | ch == '"'                                    = ~scan_string $ &mut cur
    | ch == '\''                                   = ~scan_quote $ &mut cur
    | ch.is_ascii_digit!                           = ~scan_number $ &mut cur
    | ch == 'r' and cur.peek_at 1 == Some '#' =
      | (cur.peek_at 2).is_some_and is_ident_start = ~scan_raw_ident $ &mut cur
      | _                                               = ~scan_raw_string $ &mut cur
    | ch == 'r' and cur.peek_at 1 == Some '"' = ~scan_raw_string $ &mut cur
    | _                                            =
      byte_prefix =
        | cur.peek_at 1 is Some '"' or Some '\'' = true
        | _                                           = false
      'done
        | ch == 'b' and byte_prefix                    = ~scan_byte $ &mut cur
        | ch == 'c' and cur.peek_at 1 == Some '"' = ~scan_cstring $ &mut cur
        | is_ident_start ch                            =
          span = cur.eat_while is_ident_continue
          text = cur.slice span
          word =
            | Keyword.from_text text is Some kw = TokenKind.Kw kw
            | Keyword.from_text text is None    = TokenKind.Ident $ text.to_string!
          Ok word
        | is_superscript ch                            =
          span = cur.eat_while is_superscript
          Ok $ TokenKind.Superscript $ (cur.slice span).to_string!
        | ch == '·'                                    =
          cur.bump!
          Ok TokenKind.MiddleDot
        | _                                            =
          | (scan_operator $ &mut cur) is Some kind =
            break 'done Ok kind
          | (scan_operator $ &mut cur) is None      = ()

          start = cur.pos!
          cur.bump!
          Err (LexError
            code: Code.UnexpectedCharacter
            help: None
            message: format "unexpected character {ch | ?}"
            span: (start, cur.pos!))

  scan_hash : &mut Self -> Result bool LexError
  scan_hash =
    | cur.peek! != Some '#' = Ok false
    | _                          =
      start = cur.pos!

      | cur.starts_with "\#[" or cur.starts_with "\#![" =
        inner = cur.starts_with "\#!["
        opener =
          | inner = "\#!["
          | _     = "\#["
        cur.eat opener
        depth : i32 = 1
        'done
          loop
            | not (depth > 0) =
              break
            ch =
              | cur.bump! is Some c = c
              | cur.bump! is None   =
                break 'done Err (LexError
                  code: Code.UnterminatedAttribute
                  help: None
                  message: "unterminated attribute; expected `]`".to_string!
                  span: (start, cur.pos!))
            | ch is '[' =
              depth += 1
            | ch is ']' =
              depth -= 1
            | _         = ()
          Err (LexError
            code: Code.RetiredSpelling
            help: Some $ "write `@...` for `#[...]` and `@!...` for `#![...]`: `@derive Debug` is `#[derive(Debug)]`, and `voltaic migrate` respells it".to_string!
            message: "`#[...]` is no longer an attribute spelling".to_string!
            span: (start, cur.pos!))
      | _                                                         = Ok false

  in_braces : bool
  in_braces = open_delims.last!.is_some_and (d -> cur.slice (d.0, d.0 + 1) == "{{")

  scan_at : bool
  scan_at =
    start = cur.pos!
    width = cur.column!
    rest  = cur.rest!
    line  = rest.lines!.next!.unwrap_or ""
    inner = line.starts_with "@!"
    skip =
      | inner = 2
      | _     = 1
    body = (line.get (skip..line.len!)).unwrap_or ""
    | attribute_text body is Some text =
      following   = (rest.lines!.skip 1).find (l -> not l.trim!.is_empty! and not l.trim_start!.starts_with "--")
      next_indent = following.map (l -> l.len! - l.trim_start!.len!)
      | next_indent != Some width = false
      | _                         =
        cur.eat_while (c -> c != '\n' and c != '\r')
        marker =
          | inner = TriviaKind.InnerAttribute
          | _     = TriviaKind.Attribute
        pending.push (Trivia.comment marker text (start, cur.pos!))
        true
    | _                                = false

  scan_dashes : Result bool LexError
  scan_dashes =
    start = cur.pos!

    'done
      | cur.starts_with "{{-" =
        cur.eat "{{-"
        body_start  = cur.pos!
        depth : i32 = 1
        loop
          | not (depth > 0) =
            break

          | cur.starts_with "{{-" =
            cur.eat "{{-"
            depth += 1
            ()
          | cur.starts_with "-}}" =
            cur.eat "-}}"
            depth -= 1
            ()
          | cur.bump!.is_none!    =
            break 'done Err (LexError
              code: Code.UnterminatedFence
              help: Some $ "close it with `-}}`".to_string!
              message: "unterminated `{{- -}}` comment".to_string!
              span: (start, cur.pos!))
        end  = cur.pos! - 2
        text = (cur.slice (body_start, end)).trim!.to_string!
        pending.push (Trivia.comment TriviaKind.FencedComment text (start, cur.pos!))
        Ok true
      | _                          =
        found =
          | (scan_comment $ cur.rest!) is Some pair = pair
          | (scan_comment $ cur.rest!) is None      =
            break 'done Ok false
        kind   = found.0
        marker = found.1
        each = (0..marker).into_iter!
        loop
          Some _step = each.next! else break
          cur.bump!

        body = cur.eat_while (!= '\n')
        text    = trim_comment $ cur.slice body
        trivium = Trivia.comment kind text (start, cur.pos!)

        | not at_line_start and toks.last!.is_some_and (t -> not t.kind.is_structural!) =
          trailing = Some trivium
        | _                                                                                       = pending.push trivium
        Ok true

  track_delims : &TokenKind -> usize -> ()
  track_delims kind start = 'done
    | kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace = open_delims.push (start, indents.len!)
    | kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace =
      mark =
        | open_delims.pop! is Some opened = opened.1
        | open_delims.pop! is None        =
          break 'done ()
      loop
        | not (indents.len! > mark) =
          break
        indents.pop!
        it.push TokenKind.Dedent (start, start) false
    | _                                                                  = ()

  line_starts_with_with : bool
  line_starts_with_with =
    head = (toks.iter!.rev!.take_while (t -> not t.kind.is_structural!)).last!
    head.is_some_and (t -> t.kind == TokenKind.Kw Keyword.With or t.kind == TokenKind.Ident "with".to_string!)

  next_line_continues : &mut Self -> bool
  next_line_continues =
    leading : &[&str] = &[">>>", "<<<"]
    after_expression = toks.last!.is_some_and (t -> t.kind.ends_expression!) and not it.line_starts_with_with!
    top = *indents.last!.expect "indent stack is never empty"
    mark = cur.mark!
    width = cur.eat_spaces!

    loop
      | not (cur.starts_with "--" and not cur.starts_with "-- |") =
        break
      cur.eat_while (!= '\n')
      cur.bump!
      width = cur.eat_spaces!

    after_dot = cur.peek_at 1
    dot_link  = cur.peek! == Some '.' and after_dot.is_some_and (c -> c.is_alphabetic! or c == '_')
    continues = leading.iter!.any (op -> cur.starts_with op) or after_expression and width > top and dot_link
    cur.reset_to mark
    continues

  end_of_line =
    continued_local = toks.last!.is_some_and (t -> t.kind.continues_line!)
    | continued_local                                              = ()
    | toks.last!.is_some_and (t -> not t.kind.is_structural!) =
      at = (cur.pos!, cur.pos!)
      it.push TokenKind.Newline at false
      trailing_local = trailing.take!
      last           = toks.last_mut!.expect "a Newline was just pushed"
      last.trailing = trailing_local

  start_of_line : Result () LexError
  start_of_line = 'done
    loop
      line_start = cur.pos!
      width      = it.measure_indent!

      | cur.peek! == Some '@' and it.scan_at! =
        (it.sync_indent width line_start)?
        | cur.peek! == Some '\n' = cur.bump!
        ()
      | _                                            =
        | cur.peek! is None                             =
          break 'done Ok ()
        | cur.peek! is Some '\n'                        =
          cur.bump!
          it.push_blank line_start cur.pos!
          ()
        | cur.peek! is Some '\r'                        =
          cur.bump!
          ()
        | cur.peek! is Some '#' or Some '-' or Some '{' =
          before = cur.pos!
          | not it.scan_dashes! and not it.scan_hash! =
            break 'done ~it.sync_indent width line_start

          | toks.last!.is_some_and (t -> t.span.0 >= before) =
            break 'done ~it.sync_indent width line_start

          | cur.peek! == Some '\n' = cur.bump!
          ()
        | cur.peek! is Some _                           =
          break 'done ~it.sync_indent width line_start

  measure_indent : &mut Self -> Result usize LexError
  measure_indent =
    width : usize = 0
    'done
      loop
        | cur.peek! is Some ' '  =
          cur.bump!
          width += 1
        | cur.peek! is Some '\t' =
          start = cur.pos!
          cur.bump!
          break 'done Err (LexError
            code: Code.TabIndent
            help: Some $ "indent with spaces".to_string!
            message: "tab in indentation; Voltaic indents with spaces".to_string!
            span: (start, cur.pos!))
        | _                           =
          break 'done Ok width

  sync_indent : usize -> usize -> Result () LexError
  sync_indent width line_start =
    closes =
      | cur.peek! is Some ')' or Some ']' or Some '}' = true
      | _                                                  = false
    | not open_delims.is_empty! and closes = Ok ()
    | _                                         =
      top = *indents.last!.expect "indent stack is never empty"
      at  = (line_start + width, line_start + width)

      | width > top =
        indents.push width
        it.push TokenKind.Indent at false
        Ok ()
      | _           =
        loop
          | not (width < *indents.last!.expect "indent stack is never empty") =
            break
          indents.pop!
          it.push TokenKind.Dedent at false
        | width != *indents.last!.expect "indent stack is never empty" = Err (LexError
          code: Code.InconsistentDedent
          help: Some $ "match an enclosing indentation level".to_string!
          message: format "inconsistent dedent: {width} spaces matches no enclosing indentation level"
          span: at)
        | _                                                                 = Ok ()

  finish : Result () LexError
  finish = 'done
    | open_delims.first! is Some opened =
      pos = opened.0
      break 'done Err (LexError
        code: Code.UnbalancedDelimiter
        help: Some $ "add the closing delimiter".to_string!
        message: "unbalanced delimiter: this is never closed".to_string!
        span: (pos, pos + 1))
    | open_delims.first! is None        = ()
    it.end_of_line!
    end = cur.pos!
    loop
      | not (indents.len! > 1) =
        break
      indents.pop!
      it.push TokenKind.Dedent (end, end) false
    it.push TokenKind.Eof (end, end) false
    Ok ()

  push : TokenKind -> Span -> bool -> ()
  push kind span ws_before =
    | not kind.is_structural! =
      at_line_start = false
    leading =
      | kind.is_structural! = Vec.new!
      | _                   = std.mem.take $ &mut pending
    fresh_line =
      | kind.is_structural! = false
      | _                   = std.mem.take $ &mut continued
    toks.push (Token
      kind: kind
      span: span
      ws_before: ws_before
      fresh_line: fresh_line
      leading: leading
      trailing: None)

  push_blank : usize -> usize -> ()
  push_blank start end =
    | pending.last_mut! is Some t and t.kind == TriviaKind.BlankLines =
      t.span.1 = end
    | _                                                                    = pending.push (Trivia.blank (start, end))
```

`Lexer::new` starts with one indentation level at column zero.

```voltaic
pub(crate) Lexer.new : &'a str -> Self
Lexer.new src = Lexer
  cur: Cursor.new src
  toks: Vec.new!
  indents: vec 0
  pending: Vec.new!
  open_delims: Vec.new!
  trailing: None
  at_line_start: true
  continued: false
```

`after_a_member` asks whether the name just pushed was reached through a `.`, which is what
keeps `x.f!` a call: the token before the name is the `.`.

```voltaic
after_a_member : &[Token] -> bool
after_a_member toks =
  n = toks.len!
  n >= 2 and toks[n - 2].kind == TokenKind.Dot
```
