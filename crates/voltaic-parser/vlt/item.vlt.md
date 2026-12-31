# Declarations

This file reads the declarations that are not functions, `data` or classes. `alias_target`
reads the right side of an operator declaration, a function path, where a glued `.` is
Rust's `::` (`infix 4 <=> = u32.max`, #512).

```voltaic
import voltaic_lexer.{Span, TokenKind, Trivia}

import crate.ParseError
import crate.block.return_in_tail
import crate.expr.{digit_precedence, parse_expr, parse_spine}
import crate.pattern.pattern_test
import crate.signature.{capture_type, field_arrow, signature_only}
import crate.token.{flush_word, token_text, unbrace}
import crate.type_class.{angle_group, walk_member_for_tails}

pub(crate) alias_target : &mut Parser -> &Ident -> Result String ParseError
alias_target p spelling =
  mut text = String.new!
  loop
    kind = &p.peek!.kind
    at_end =
      | kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof = true
      | _                                                                                  = false
    | at_end =
      break

    | p.peek!.ws_before and not text.is_empty! = text.push ' '
    spelled =
      | kind is TokenKind.Dot and not p.peek!.ws_before = "::".to_string!
      | _                                               = token_text kind
    text.push_str (&spelled)
    p.advance!
  trimmed = text.as_str!.trim!
  | trimmed.is_empty! = Err $ ParseError.with_help Code.OperatorShape "expected a function for this operator to stand for" "a declaration is an **alias**: `infixl 6 <+> = Set::union` makes `a <+> b` emit `Set::union(a, b)`. It declares no function of its own, because no Rust function can be named `<+>`" spelling.span
  | _                 = Ok $ trimmed.to_string!
```

`const_decl` reads a `const` or `static`, `declares_an_operator` recognises an operator
declaration, and `extern_block` reads an `extern` block of foreign signatures.

`own_type_class_block` refuses a top-level class block, a line that starts, at its left
margin, with a capitalised name or a path, holds no `:` or `=`, and has an indented block
under it, whose last capitalised name is a type this file declares, with `VLT0148`: the
block belongs under the type's `data`, which is its one home
([doc 141 §4.6](<../../../docs/141 - Names, Records and Declarations.md#46-diagnostics>)).
`foreign_class_block` recognises the same header when its type is **not** declared here:
a type of another file or crate, a foreign type, or a type constructor (`Monad (Result e)`).
A block for a type this file declares is that same instance when its class is a `* -> *`
class of this file, `Monad Parser` under `class Monad m` (`constructor_block`): the type
fills the class's constructor parameter, which a block under `data Parser` cannot say, so
the top level is its one home (#779). `kinded_arity` reads that from the class's
declaration, which `arity_after` scans: its parameters, when a member applies one of them to an
argument (`m a`).
That block is `instance` with the word deleted, and the parser reads it as one
([doc 141 §4.1](<../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>), #530).
`class_block_header` is the scan both share: it gives the header's last capitalised name and
where it stands, for a header of at least two words.

`value_decl` reads #521's module-scope value, `NAME : T = v` on one line with no keyword
([doc 140 §10.1](<../../../docs/140 - 141 - What Is Implicit.md#101-the-40-spelling-q15>)):
it is a `const` marked `inferred`, which the driver may refuse with `VLT0150` where
rustc could not compute it. `binds_a_value` recognises one: a name, a `:`, and an `=` on
the same line outside any bracket, which no signature has. In 3.x the line was a parse
error, so reading it changes no program that parsed.

```voltaic
pub(crate) const_decl : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result ConstDecl ParseError
const_decl p leading start visibility =
  is_static = p.check (&TokenKind.Kw Keyword.Static)
  p.advance!
  name = p.ident "expected a name after `const`"
  owner =
    | not is_static and p.check_type_name! = Some $ p.ident "expected the type the constant belongs to"
    | _                                    = None
  (p.expect (&TokenKind.Colon) "expected `:` and a type — doc 03 §13.4 requires one on a module-scope binding")?
  ty = field_arrow $ capture_type p "expected the binding's type" TypeStop.Greedy
  (p.expect (&TokenKind.Eq) "expected `=` and a value — a module-scope binding must be initialised")?
  value = parse_expr p 0
  Ok (ConstDecl
    name: name
    owner: owner
    ty: ty
    value: value
    is_static: is_static
    inferred: false
    visibility: visibility
    span: (start, p.prev_span!.1)
    leading: leading)

pub(crate) value_decl : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result ConstDecl ParseError
value_decl p leading start visibility =
  name = p.ident "expected the value's name"
  (p.expect (&TokenKind.Colon) "expected `:` and a type")?
  ty = field_arrow $ capture_type p "expected the value's type" TypeStop.Greedy
  (p.expect (&TokenKind.Eq) "expected `=` and a value")?
  value = parse_expr p 0
  Ok (ConstDecl
    name: name
    owner: None
    ty: ty
    value: value
    is_static: false
    inferred: true
    visibility: visibility
    span: (start, p.prev_span!.1)
    leading: leading)

pub(crate) binds_a_value : &Parser -> bool
binds_a_value p =
  | not starts_a_signature p = false
  | _                        =
    depth : i32 = 0
    n           = 2
    'done
      loop
        Some t = p.peek_at n else break 'done false
        | ends_the_line $ &t.kind               =
          break 'done false
        | opens $ &t.kind                       =
          depth += 1
        | closes $ &t.kind                      =
          depth -= 1
        | t.kind == TokenKind.Eq and depth <= 0 =
          break 'done true
        n += 1

pub(crate) own_type_class_block : &Parser -> Option ParseError
own_type_class_block p =
  found = class_block_header p
  | not p.declares_data (&found.0) or constructor_block p = None
  | _                                                     =
    message = format "the block for `{found.0}` belongs under `data {found.0}`, which this file declares"
    Some $ ParseError.with_help Code.OwnTypeClassBlock message "a class block for a type the file declares is written indented under its `data`, the class as the block's header and no `instance`: one home per instance. A top-level class block is for a type declared in another file or crate, a foreign type, or a type constructor (#530)" found.1

pub(crate) foreign_class_block : &Parser -> bool
foreign_class_block p =
  | class_block_header p is Some found = not (p.declares_data (&found.0)) or constructor_block p
  | _                                  = false

constructor_block : &Parser -> bool
constructor_block p =
  line : Vec (&Token) = ((p.tokens!.iter!.skip p.position!).take_while (t -> not ends_the_line (&t.kind))).collect!
  words : Vec String  = (line.iter!.filter_map (t -> word_of t)).collect!
  words.len! == line.len! and words.len! >= 2 and kinded_arity p.tokens! (&words[0]) == Some (words.len! - 1)

kinded_arity : &[Token] -> &str -> Option usize
kinded_arity toks name = (toks.iter!.position (t -> t.kind == TokenKind.Kw Keyword.Class and class_named toks t.span.0 name)).and_then (at -> arity_after toks at)

arity_after : &[Token] -> usize -> Option usize
arity_after toks at =
  rest = &toks[at + 1..toks.len!]
  header : Vec (&Token) = (rest.iter!.take_while (t -> not ends_the_line (&t.kind))).collect!
  after = (header.iter!.rposition (t -> t.kind == TokenKind.FatArrow)).map_or 0 (k -> k + 1)
  head : Vec String = (header[after..header.len!].iter!.filter_map (t -> word_of t)).collect!
  body = &rest[header.len!..rest.len!]
  | head.is_empty! or not (body.iter!.take 2).any (t -> t.kind == TokenKind.Indent) = None
  | _                                                                               =
    params = &head[1..head.len!]
    members : Vec (&Token) = (((body.iter!.skip_while (t -> t.kind != TokenKind.Indent)).skip 1).take_while (t -> t.kind != TokenKind.Dedent)).collect!
    applied = (members.windows 2).any (pair -> (word_of pair[0]).is_some_and (w -> params.contains (&w)) and pair[1].kind is TokenKind.Ident _ or TokenKind.LParen)
    | applied = Some params.len!
    | _       = None

word_of : &Token -> Option String
word_of t =
  | &t.kind is TokenKind.Ident text = Some text.clone!
  | _                               = None

class_named : &[Token] -> usize -> &str -> bool
class_named toks from name =
  line : Vec (&Token) = ((toks.iter!.skip_while (t -> t.span.0 <= from)).take_while (t -> not ends_the_line (&t.kind))).collect!
  after = (line.iter!.rposition (t -> t.kind == TokenKind.FatArrow)).map_or 0 (k -> k + 1)
  (line.get after).is_some_and (t -> t.kind == TokenKind.Ident name.to_string!)

class_block_header : &Parser -> Option (String, Span)
class_block_header p = 'done
  | not p.starts_a_line! or p.owner_path!.is_some! = None
  | _                                              =
    | &p.peek!.kind is TokenKind.Ident first =
      a_path = (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Dot or t.kind == TokenKind.ColonColon)
      | not a_path and (capitalised $ &p.peek!.kind).is_none! = None
      | _                                                     =
        last = first.clone!
        span = p.peek!.span
        n    = 1
        loop
          t = p.peek_at n
          | t.kind == TokenKind.Indent or t.kind == TokenKind.Newline and (p.peek_at $ n + 1).is_some_and (next -> next.kind == TokenKind.Indent) =
            break

          | ends_the_line (&t.kind) or not_a_header (&t.kind) =
            break 'done None

          | capitalised (&t.kind) is Some name =
            last = name
            span = t.span
          n += 1
        | n < 2 = None
        | _     = Some (last, span)
    | _                                      = None

not_a_header : &TokenKind -> bool
not_a_header (TokenKind.Colon or TokenKind.Eq) = true
not_a_header _ = false

capitalised : &TokenKind -> Option String
capitalised kind =
  | kind is TokenKind.Ident text =
    | text.chars!.next!.is_some_and char.is_uppercase = Some $ text.clone!
    | _                                               = None
  | _                            = None

starts_a_signature : &Parser -> bool
starts_a_signature p =
  | &p.peek!.kind is TokenKind.Ident _ = (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Colon)
  | _                                  = false

ends_the_line : &TokenKind -> bool
ends_the_line (TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof) = true
ends_the_line _ = false

opens : &TokenKind -> bool
opens (TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace or TokenKind.Lt) = true
opens _ = false

closes : &TokenKind -> bool
closes (TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace or TokenKind.Gt) = true
closes _ = false

pub(crate) declares_an_operator : &Parser -> bool
declares_an_operator p =
  word_is_fixity =
    | &p.peek!.kind is TokenKind.Ident text = (Fixity.from_keyword $ text.as_str!).is_some!
    | _                                     = false
  | not word_is_fixity = false
  | _                  =
    level_is_an_int = (p.peek_at 1).is_some_and (t ->
      | &t.kind is TokenKind.Int _ = true
      | _                          = false)
    names_an_operator = (p.peek_at 2).is_some_and (t ->
      | &t.kind is TokenKind.UserOp _ = true
      | _                             = false)
    level_is_an_int and names_an_operator

pub(crate) extern_block : &mut Parser -> Vec Trivia -> usize -> Result ExternBlock ParseError
extern_block p leading start =
  (p.expect (&TokenKind.Kw Keyword.Extern) "expected `extern`")?
  'done
    abi =
      | &p.peek!.kind is TokenKind.Str { raw, .. } = unbrace raw
      | _                                          =
        break 'done Err $ ParseError.expected "expected an ABI string after `extern`, as in `extern \"C\"`" p.peek_span!
    p.advance!
    (p.newline_with_trailing "expected a line break after the ABI")?
    mut decls = Vec.new!
    (p.expect (&TokenKind.Indent) "expected indented `extern` declarations")?
    loop
      p.skip_separators!
      | p.check (&TokenKind.Dedent) or p.at_eof! =
        break
      decl_leading = p.peek_leading!
      decl_start   = p.peek_span!.0
      name         = p.ident "expected a foreign function's name"
      (p.expect (&TokenKind.Colon) "expected `:` after the foreign function's name")?
      spine = parse_spine p
      span  = (decl_start, p.prev_span!.1)
      decls.push (ForeignFn name: name sig: (signature_only (&spine) span) span: span leading: decl_leading)
      p.newline_with_trailing "expected a line break after the declaration"
    (p.expect (&TokenKind.Dedent) "expected the `extern` block to end")?
    Ok (ExternBlock abi: abi decls: decls span: (start, p.prev_span!.1) leading: leading)
```

`import_decl` and `import_path` read an `import`, with braces and `as`. An import is
always a path, so its `.` is Rust's `::` and `.*` its glob
([#512](<../../../docs/141 - Names, Records and Declarations.md#11-the-40-spelling>)):
`import std.fmt.{self, Write}` is `use std::fmt::{self, Write};`. `local_test`
refuses a `test` inside a body, and `module_decl` reads a `module`.

```voltaic
pub(crate) import_decl : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result ImportDecl ParseError
import_decl p leading start visibility =
  (p.expect (&TokenKind.Kw Keyword.Import) "expected `import`")?
  path = import_path p
  alias =
    | p.check (&TokenKind.Kw Keyword.As) =
      p.advance!
      Some $ p.ident "expected a name after `as`"
    | _                                  = None
  Ok (ImportDecl
    path: path
    alias: alias
    visibility: visibility
    span: (start, p.prev_span!.1)
    leading: leading)

pub(crate) import_path : &mut Parser -> Result String ParseError
import_path p =
  start       = p.peek_span!
  depth : i32 = 0
  text        = String.new!
  'done
    loop
      kind = &p.peek!.kind
      ends =
        | kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof or TokenKind.Kw (Keyword.As) = true
        | _                                                                                                               = false
      | depth == 0 and ends =
        break

      | kind is TokenKind.LBrace =
        depth += 1
      | kind is TokenKind.RBrace =
        depth -= 1
      | _                        = ()

      | kind == &TokenKind.Colon =
        break 'done Err $ ParseError.with_help Code.ExpectedName "`:` is not a path separator" "an import path is separated by `::` — `import std::iter::once`. A single `:` reaches the generated `use` verbatim and is not Rust" p.peek_span!
      renames =
        | kind is TokenKind.Kw (Keyword.As) = true
        | _                                 = false
      | renames =
        text.push_str " as "
        p.advance!
        ()
      | _       =
        spelled =
          | kind is TokenKind.Dot     = "::".to_string!
          | kind is TokenKind.DotStar = "::*".to_string!
          | _                         = token_text kind
        text.push_str (&spelled)
        separates =
          | kind is TokenKind.Comma = true
          | _                       = false
        | separates = text.push ' '
        p.advance!
    | text.is_empty! = Err $ ParseError.r#with Code.ExpectedName "expected a module path after `import`" start
    | _              = Ok text

pub(crate) local_test : &mut Parser -> Result () ParseError
local_test p =
  | not p.check (&TokenKind.Kw Keyword.Test) = Ok ()
  | _                                        =
    keyword  = p.peek_span!
    _dropped = ~test_decl p Vec.new! keyword.0
    Err $ ParseError.with_help Code.LocalTest "a `test` declaration belongs at module scope, and this one is inside a body" "move it out to the left margin: rustc does not collect a nested `#[test]` — it warns `cannot test inner items` and the test silently never runs (plan 55 §1.5)" keyword

pub(crate) module_decl : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result ModuleDecl ParseError
module_decl p leading start visibility =
  (p.expect (&TokenKind.Kw Keyword.Module) "expected `module`")?
  name     = p.ident "expected the module's name"
  has_body = p.check (&TokenKind.Newline) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Indent)
  | not has_body = Ok (ModuleDecl
    name: name
    items: None
    visibility: visibility
    span: (start, p.prev_span!.1)
    leading: leading)
  | _            =
    p.advance!
    p.advance!
    items = p.items_until_dedent!
    Ok (ModuleDecl
      name: name
      items: Some items
      visibility: visibility
      span: (start, p.prev_span!.1)
      leading: leading)
```

`operator_decl` reads `infixl 6 <+> = Set::union`, a single-digit precedence and one of
the declarable spellings
([doc 84](<../../../docs/84 - 90 - Operator Declaration.md>)), and `pattern_synonym` a
named pattern.

```voltaic
pub(crate) operator_decl : &mut Parser -> Vec Trivia -> usize -> Result OperatorDecl ParseError
operator_decl p leading start =
  word = p.ident "expected `infix`, `infixl` or `infixr`"
  | (Fixity.from_keyword $ word.text.as_str!) is Some fixity =
    at_level = p.peek_span!
    | &p.peek!.kind is TokenKind.Int digits =
      | (digit_precedence $ digits.as_str!) is Some level =
        p.advance!
        at_spelling = p.peek_span!
        | &p.peek!.kind is TokenKind.UserOp text =
          spelling = Ident text: text.clone! span: at_spelling
          p.advance!
          (p.expect (&TokenKind.Eq) "expected `=` after the operator's spelling")?
          target = alias_target p $ &spelling
          p.fixities.insert spelling.text.clone! (fixity, level, target.clone!)
          (p.newline_with_trailing "expected a line break after the operator declaration")?
          Ok (OperatorDecl
            spelling: spelling
            fixity: fixity
            precedence: level
            target: target
            span: (start, p.prev_span!.1)
            leading: leading)
        | _                                      = Err $ ParseError.with_help Code.OperatorShape "expected an assignable operator after the precedence" "the admissible spellings are closed: `<+>`, `<->`, `<*>`, `</>`, `<%>`, `<|>`, `<&>`, `<^>`, `<=>`, `<~>`, `<$>`, `<?>`. `ASSIGNABLE_OPERATORS` records why" at_spelling
      | _                                                 = Err $ ParseError.with_help Code.OperatorPrecedence "a declared precedence must be a single digit, 0 to 9" "the scale is Haskell's, and `Fixity::powers` maps it onto the binding powers between `|>` and `+`. Every user operator binds looser than arithmetic, which is what keeps a familiar expression meaning what it looks like. No suffix and no separator — `infixl 6`, not `infixl 6u8`" at_level
    | _                                     = Err $ ParseError.with_help Code.OperatorShape "expected a precedence after the fixity keyword" "the scale is Haskell's 0 to 9 — `infixl 6 <+> = Set::union`" at_level
  | _                                                        = Err $ ParseError.r#with Code.OperatorShape "expected `infix`, `infixl` or `infixr`" word.span

pub(crate) pattern_synonym : &mut Parser -> Vec Trivia -> usize -> Result PatternSynonym ParseError
pattern_synonym p leading start =
  p.advance!
  name       = p.ident "expected a name for the pattern synonym"
  mut params = Vec.new!
  loop
    Some param = p.try_ident! else break
    params.push param
  (p.expect (&TokenKind.Eq) "expected `=` after the pattern synonym's name")?
  body = pattern_test p
  (p.newline_with_trailing "expected a line break after the pattern synonym")?
  declared : Vec String = (params.iter!.map (i -> i.text.clone!)).collect!
  'done
    it = body.binders!.into_iter!
    loop
      Some bound = it.next! else break
      | not declared.contains (&bound) =
        message = format "`{bound}` is not a parameter of this pattern synonym, so it would introduce a name the use site never wrote"
        break 'done Err $ ParseError.with_help Code.PatternSynonymShape message "a synonym's body may bind only its own parameters — `pattern Both a b = (Some a, Some b)` declares `a` and `b` and binds exactly those. A name from nowhere is what `docs/DECLINED.md` refuses `RecordWildCards` for" name.span
    Ok (PatternSynonym
      name: name
      params: params
      body: body
      span: (start, p.prev_span!.1)
      leading: leading)
```

`retired_spelling` refuses a name that was a keyword in an earlier spelling, and
`rewritten` replaces a whole word in type text. `starts_a_declaration` decides whether a
statement is a local declaration.

```voltaic
pub(crate) retired_spelling : &Ident -> Option ParseError
retired_spelling name = 'done
  replacement =
    | name.text.as_str! is "assert"        = "`assert! \\-> cond`, or `assert! \\-> a == b` for a comparison"
    | name.text.as_str! is "panic"         = "`panic! \\-> \"message\"`"
    | name.text.as_str! is "todo"          = "`todo!`"
    | name.text.as_str! is "unimplemented" = "`unimplemented!`"
    | name.text.as_str! is "unreachable"   = "`unreachable!`"
    | _                                    =
      break 'done None
  message = format "`{name.text}` is not a construct any more — macros are callable, so write {replacement}"
  Some $ ParseError.with_help Code.RetiredSpelling message "`!` marks a macro's name and `\\->` opens each argument, so no bracket is needed: `println! \\-> \"#{{total}} rows\"`" name.span

pub(crate) rewritten : &str -> &str -> &str -> String
rewritten text var subject =
  out  = String.with_capacity $ text.len!
  word = String.new!
  it = text.chars!
  loop
    Some ch = it.next! else break
    | ch.is_alphanumeric! or ch == '_' =
      word.push ch
      ()
    | _                                =
      flush_word out (&mut word) var subject
      out.push ch
  flush_word out (&mut word) var subject
  out

pub(crate) starts_a_declaration : &Parser -> bool
starts_a_declaration p =
  | p.peek!.kind is TokenKind.Kw (Keyword.Data or Keyword.Newtype or Keyword.Union or Keyword.Type or Keyword.Class or Keyword.Instance or Keyword.Errors or Keyword.Import or Keyword.Const or Keyword.Static) = true
  | _                                                                                                                                                                                                           = false
```

`test_decl` reads a `test` block and `type_alias` a `type`. `visibility` reads `pub`,
`pub(crate)`, `pub(super)` and `pub(in path)`, refusing the retired `export`.

```voltaic
pub(crate) test_decl : &mut Parser -> Vec Trivia -> usize -> Result TestDecl ParseError
test_decl p leading start =
  (p.expect (&TokenKind.Kw Keyword.Test) "expected `test`")?
  'done
    description =
      | &p.peek!.kind is TokenKind.Str { raw, .. } = unbrace raw
      | _                                          =
        break 'done Err $ ParseError.expected "expected the test's description, as a string literal" p.peek_span!
    p.advance!
    (p.newline_with_trailing "expected a line break after the description")?
    body = p.indented_block Code.EmptyBody "expected an indented test body"
    Ok (TestDecl description: description body: body span: (start, p.prev_span!.1) leading: leading)

pub(crate) type_alias : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result TypeAlias ParseError
type_alias p leading start visibility =
  (p.expect (&TokenKind.Kw Keyword.Type) "expected `type`")?
  name = p.ident "expected a name after `type`"
  'done
    generics =
      | p.check (&TokenKind.Lt) =
        opened = p.peek_span!
        Some text = angle_group p else break 'done Err $ ParseError.expected "this associated type's generic parameters are not closed" opened
        Some text
      | _                       = synonym_params p
    owner =
      | p.check_type_name! and not generics.as_ref!.is_some_and (g -> not g.starts_with '<') = Some $ p.ident "expected the type the associated type belongs to"
      | _                                                                                    = None
    | generics.as_ref!.is_some_and (g -> g.starts_with '<') and owner.is_none! = Err $ ParseError.expected "a type alias with generic parameters names the type it belongs to, as in `type Pair<T> Square = (T, T)`" p.peek_span!
    | _                                                                        =
      (p.expect (&TokenKind.Eq) "expected `=` after the alias's name")?
      ty = field_arrow $ capture_type p "expected a type" TypeStop.Greedy
      Ok (TypeAlias
        name: name
        generics: generics
        owner: owner
        ty: ty
        visibility: visibility
        span: (start, p.prev_span!.1)
        leading: leading)

synonym_params : &mut Parser -> Option String
synonym_params p =
  found : Vec String = Vec.new!
  loop
    TokenKind.Ident word = &p.peek!.kind else break
    | not word.chars!.next!.is_some_and char.is_lowercase =
      break
    held = word.clone!
    found.push held
    p.advance!
  | found.is_empty! = None
  | _               = Some $ found.join " "

pub(crate) retired_export : &Parser -> ParseError
retired_export p = ParseError.with_help Code.RetiredSpelling "`export` is no longer a keyword".to_string! "write `pub`: `export x` is `pub x`, and `export(crate)`, `export(super)` and `export(in path)` are `pub(crate)`, `pub(super)` and `pub(in path)`. `voltaic migrate` respells them. Row 99 wave 6 renamed the keyword (Industrial/voltaic#348): one visibility is one spelling" p.peek_span!

pub(crate) visibility : &mut Parser -> Result Visibility ParseError
visibility p =
  | p.peek!.kind == TokenKind.Ident "export".to_string! and (p.peek_at 1).is_some_and (t -> t.kind != TokenKind.Eq and t.kind != TokenKind.ColonEq and t.kind != TokenKind.Colon) =
    err = retired_export p
    p.advance!
    | p.check (&TokenKind.LParen) =
      loop
        | p.check (&TokenKind.RParen) or p.at_eof! =
          break
        p.advance!
      p.advance!
    Err err
  | not p.check (&TokenKind.Kw Keyword.Pub)                                                                                                                                       = Ok Visibility.Private
  | _                                                                                                                                                                             =
    p.advance!
    | not p.check (&TokenKind.LParen) = Ok Visibility.Public
    | _                               =
      p.advance!
      'done
        scope =
          | p.peek!.kind == TokenKind.Ident "in".to_string! =
            p.advance!
            mut path = String.new!
            loop
              | not (not p.check (&TokenKind.RParen) and not p.at_eof!) =
                break
              path.push_str (&token_text (&p.peek!.kind))
              p.advance!
            | path.is_empty! =
              break 'done Err $ ParseError.expected "expected a module path after `in`" p.peek_span!
            Visibility.In path
          | _                                               =
            word = token_text $ &p.peek!.kind
            p.advance!
            | word.as_str! is "crate" = Visibility.Crate
            | word.as_str! is "super" = Visibility.Super
            | _                       =
              break 'done Err $ ParseError.expected "expected `crate`, `super` or `in` inside `pub(…)`" p.prev_span!
        (p.expect (&TokenKind.RParen) "expected `)` to close `pub(…)`")?
        Ok scope
```

`walk_item_for_tails` finds `return` in callback tails throughout an item.

```voltaic
pub(crate) walk_item_for_tails : &Item -> &mut Vec ParseError -> ()
walk_item_for_tails item problems =
  | item is Item.Fn decl                                                                                                                                                                          =
    it = (&decl.clauses).into_iter!
    loop
      Some clause = it.next! else break
      | clause.body.plain! is Some block = problems.extend (return_in_tail block)

      | not clause.wheres.is_empty! = problems.extend (return_in_tail $ &Block stmts: clause.wheres.clone! span: clause.span)
  | item is Item.Class decl                                                                                                                                                                       =
    it = (&decl.members).into_iter!
    loop
      Some member = it.next! else break
      walk_member_for_tails member problems
  | item is Item.Instance decl                                                                                                                                                                    =
    it = (&decl.members).into_iter!
    loop
      Some member = it.next! else break
      walk_member_for_tails member problems
  | item is Item.Test decl                                                                                                                                                                        = problems.extend (return_in_tail $ &decl.body)
  | item is Item.Module decl                                                                                                                                                                      =
    it = decl.items.iter!.flatten!
    loop
      Some inner = it.next! else break
      walk_item_for_tails inner problems
  | item is Item.Data _ or Item.Type _ or Item.Errors _ or Item.Import _ or Item.Const _ or Item.InlineRust _ or Item.Extern _ or Item.PatternSynonym _ or Item.OperatorDecl _ or Item.UnitDecl _ = ()
```
