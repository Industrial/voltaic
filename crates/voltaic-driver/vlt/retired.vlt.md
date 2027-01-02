# The spellings Voltaic 4 refuses

Voltaic 4 retired the 3.x spellings of the turn, and each is `VLT0118` with the 4.0
spelling in its help. The parser still reads every one of them, because `voltaic migrate`
reads 3.x and rewrites it
([doc 142 §2.4](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#24-one-run>),
[§9 OQ5](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#9-open-questions-each-with-a-recommendation>)),
so the refusal is this check after parsing. [`edition`](edition.vlt.md)'s `parse_at`
calls it, which is the entry point every build, check and sidecar of the driver reads a
file through, and the migrator, which parses with
`voltaic_parser.parse_source_accepting_self`, never does.

`retired` answers every retired spelling in a program and the text it was parsed from,
in source order. Two kinds of spelling are found two ways:

- the ones a token says alone are found in the lexer's tokens, string holes included,
  and nowhere inside a `rust` block or a macro's verbatim body, which are one token each:
  `::`, `:=`, `name! \->`, and the culled words `newtype`, `errors`,
  `with`, `continue`, `return`, `union`, `static`, `unsafe`, `extern` outside a
  signature's export marker, a written `move` on a closure, a written `async` or `const`
  marker after a signature's `:`, an `instance` header, a
  Rust-style `fn(…)` function type or `impl Fn(…)` and `dyn Fn(…)` closure type
  ([doc 139](<../../../docs/139 - Voltaic 4 Tokens.md>),
  [doc 141](<../../../docs/141 - Names, Records and Declarations.md>),
  [doc 140](<../../../docs/140 - 141 - What Is Implicit.md>)), and a `!=` glued to the
  name or bracket before it;
- the ones a token shares with a 4.0 spelling are found in the tree: `&&`, `||` and a
  prefix `!` against `and`, `or` and `not`; a lambda opened with `\`; `f ()` against
  `f!`; `.must` against `.must!`; and a record built with braces, `Point { x = 1 }`,
  against `Point x: 1`.

The culled words are lexed as names since #524–#527, so the scan reads them through
`voltaic_parser.contextual_keywords`, the same reading the parser makes: a word is refused
exactly where the parser takes it for the 3.x construct, and `union = 1`, `x.with` or
`fn = 2` are ordinary names.

Two retired spellings are not refused here yet, because the compiler's own source and its
corpora still write them where the migrator cannot rewrite them alone: a `mut` binding (#518)
and `given` in a signature (#523), with a closure type written Rust's way in a
bound, `F: FnOnce(A) -> B`, which `given`'s rewrite cannot yet respell. `return` (#526) is
refused since the compiler's crates stopped writing it, and a written `instance` header, with
the `given` list it may carry, since no crate, example or `voltaic lift` output writes one
(#523). The retired `@!voltaic::propagate`, and a
written `?` the compiler supplies itself, are refused after analysis, by
[`lint`](lint.vlt.md)'s `propagation_refusals` (#513).

```voltaic
import std.cell.RefCell

import voltaic_ast.{BinaryOp, Expr, Item, Program, Span, UnaryOp}
import voltaic_diag.Code
import voltaic_lexer.{Keyword, StrPart, Token, TokenKind}
import voltaic_parser.ParseError

import crate.visit.{Pass, rewrite_program}

pub retired : &Program -> &str -> Vec ParseError
retired program text =
  found : Vec ParseError = Vec.new!
  | voltaic_lexer.lex text is Ok tokens =
    worded = voltaic_parser.contextual_keywords $ &tokens
    token_refusals worded.as_slice! $ &mut found
  written_constants program.items.as_slice! text $ &mut found
  copy = program.clone!
  sites : RefCell (Vec Expr) = RefCell.new $ Vec.new!
  rewrite_program (&mut copy) (Pass.Retired $ &sites)
  it = sites.into_inner!.into_iter!
  loop
    Some e = it.next! else break
    | tree_refusal text (&e) is Some refusal = found.push refusal
  found.sort_by_key (e -> e.span)
  found.dedup!
  found

pub(crate) retired_site : &mut Expr -> &RefCell (Vec Expr) -> ()
retired_site e found =
  | e is Expr.Binary { op = BinaryOp.And, .. } or Expr.Binary { op = BinaryOp.Or, .. }   = found.borrow_mut!.push e.clone!
  | e is Expr.Unary { op = UnaryOp.Not, .. } or Expr.Lambda { .. } or Expr.Record { .. } = found.borrow_mut!.push e.clone!
  | e is Expr.Call { args, .. } and args.len! == 1                                       = found.borrow_mut!.push e.clone!
  | e is Expr.Dot { args, .. } and args.len! == 1                                        = found.borrow_mut!.push e.clone!
  | e is Expr.Field { name, .. } and name.text == "must"                                 = found.borrow_mut!.push e.clone!
  | _                                                                                    = ()

refusal : &str -> &str -> Span -> ParseError
refusal message help span = ParseError
  code: Code.RetiredSpelling
  message: message.to_string!
  span: span
  help: Some help.to_string!
```

`written_constants` refuses a written `const` on a module-scope value, at its keyword: the
value is a `const` without it, by the owner's ruling of 2027-01-02
([doc 140 §10.9](<../../../docs/140 - 141 - What Is Implicit.md#109-ruling-owner-2027-01-02>)).
An associated constant, `const CORNERS Square : u32 = 4`, names its type and keeps the
keyword, and a local `const` is a statement, not an item.

```voltaic
written_constants : &[Item] -> &str -> &mut Vec ParseError -> ()
written_constants items text found =
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Const c and c.owner.is_none! and not c.inferred and not c.is_static =
      | text.get (c.span.0..c.span.1) is Some written and written.find "const" is Some at =
        from = c.span.0 + at
        found.push (refusal "a written `const` on a module-scope value is retired: the value is a `const` without it" "delete it: `NAME : T = v` is a `const`, computed while rustc compiles, and `@lazy` over `NAME : T` and `NAME = v` computes it at its first use instead. `voltaic migrate` deletes it" (from, from + 5))
    | item is Item.Module m and &m.items is Some inner                                 = written_constants inner.as_slice! text found
    | _                                                                                = ()
```

`tree_refusal` reads the source of a node the walk kept. An operator's spelling is the
text between its operands, a prefix `!` and a lambda's `\` are the node's first
character, and `f ()` is a call whose one argument is `()` written after a space,
when the callee is a method, a bracketed expression, or a name or path ending in a
lowercase name: `Ok ()` passes the unit value to a constructor, which 4.0 writes the same
way. A bare name is refused too, because a bare `name!` is a call of a name the compiler
does not know to be a macro ([`macro_names`](macro_names.vlt.md)), so `counter!` is how a
function from a `rust` block or a dependency is called. A bare `.must` is the field
spelling of a call, and is refused for `.must!`. A record whose head is followed by `{`
is the braced construction, refused at its brace (`brace_of`); when the head is not a
constructor, `p { x = 99 }`, it is the retired value update, whose 4.0 spellings need the
type (`constructed`,
[doc 141 §2.6](<../../../docs/141 - Names, Records and Declarations.md#26-diagnostics>)).
A `!=` glued to the name or bracket before it, `a.len!=0`, is `VLT0173`: Voltaic 4 reads
`a.len!` in it, so it is written `a.len != 0` to compare or `a.len! == 0` to call
([doc 139 §6.5](<../../../docs/139 - Voltaic 4 Tokens.md#65-diagnostics>)).

```voltaic
tree_refusal : &str -> &Expr -> Option ParseError
tree_refusal text e =
  | e is Expr.Binary { op, lhs, rhs, .. }                                                                              =
    from    = lhs.span!.1
    to      = rhs.span!.0
    between = (text.get (from..to)).unwrap_or ""
    words =
      | *op == BinaryOp.And = ("&&", "`&&` is retired", "write `and`: `a and b` is `a && b`. `voltaic migrate` respells it")
      | _                   = ("||", "`||` is retired", "write `or`: `a or b` is `a || b`, and after `is` bracket the test, `(x is A) or y`. `voltaic migrate` respells it")
    (between.find words.0).map (at -> refusal words.1 words.2 (from + at, from + at + 2))
  | e is Expr.Unary { span, .. } and text.get (span.0..span.0 + 1) == Some "!"                                         = Some $ refusal "a prefix `!` is retired" "write `not`: `not done` is `!done`, and `not (a == b)` brackets a comparison. `voltaic migrate` respells it" (span.0, span.0 + 1)
  | e is Expr.Lambda { span, .. } and text.get (span.0..span.0 + 1) == Some "\\"                                       = Some $ refusal "the backslash is retired" "write the lambda without it: `x -> x * 2`, `a b -> a + b`, and `-> e` when it takes nothing. `voltaic migrate` respells it" (span.0, span.0 + 1)
  | e is Expr.Call { callee, args, .. } and called callee.as_ref! and spaced_unit text (callee.span!.1) args.as_slice! = Some $ refusal UNIT_MESSAGE UNIT_HELP args[0].span!
  | e is Expr.Dot { name, args, .. } and spaced_unit text name.span.1 args.as_slice!                                   = Some $ refusal UNIT_MESSAGE UNIT_HELP args[0].span!
  | e is Expr.Record { head, .. } and not constructed head.as_ref!                                                     = (brace_of text e).map (at -> refusal "`p {{ x = 99 }}` is retired: a record is built from its type" "write the type and spread the value, `Point x: 99 ...p`, or assign the field: `r = p` then `r.x = 99`" (at, at + 1))
  | e is Expr.Record { .. }                                                                                            = (brace_of text e).map (at -> refusal "a record built with braces is retired" "a record is built with labels in Voltaic 4: `Point x: 10 y: 20`, or `Point` with one `label: value` per line beneath it, and a spread `...base` last. `voltaic migrate --only record` respells it" (at, at + 1))
  | e is Expr.Field { name, .. } and name.text == "must" and text.get (name.span.1..name.span.1 + 1) != Some "!"       = Some $ refusal "a bare `.must` is retired" "write `.must!`: `.must` unwraps, which is a call with no arguments, as in `(port \"80\").must!`. `voltaic migrate --only bang_call` respells it" name.span
  | _                                                                                                                  = None

brace_of : &str -> &Expr -> Option usize
brace_of text e =
  | e is Expr.Record { head, span, .. } =
    from  = head.span!.1
    after = (text.get (from..span.1)).unwrap_or ""
    gap   = after.len! - after.trim_start!.len!
    | after.trim_start!.starts_with '{' = Some $ from + gap
    | _                                 = None
  | _                                   = None

constructed : &Expr -> bool
constructed head =
  | head is Expr.Ident one          = not lowercase (&one.text)
  | head is Expr.Field { name, .. } = not lowercase (&name.text)
  | head is Expr.Path { text, .. }  = not lowercase ((text.rsplit "::").next!.unwrap_or "")
  | head is Expr.SelfType { .. }    = true
  | _                               = false

spaced_unit : &str -> usize -> &[Expr] -> bool
spaced_unit text from args =
  | args is [Expr.Unit { span }] = span.0 > from and text.get (span.0..span.1) == Some "()" and (text.get (from..span.0)).is_some_and (gap -> not gap.is_empty! and gap.chars!.all (c -> c == ' '))
  | _                            = false

called : &Expr -> bool
called callee =
  | callee is Expr.Paren { .. }       = true
  | callee is Expr.Ident id           = lowercase $ &id.text
  | callee is Expr.Path { text, .. }  = lowercase $ (text.rsplit "::").next!.unwrap_or ""
  | callee is Expr.Field { name, .. } = lowercase $ &name.text
  | _                                 = false

lowercase : &str -> bool
lowercase name = name.chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_')

UNIT_MESSAGE : &str
UNIT_MESSAGE = "`()` as an empty argument list is retired"

UNIT_HELP : &str
UNIT_HELP = "write `f!` for a call with no arguments, as in `xs.iter!.sum!`; a unit argument is `f (())`, and a constructor's, `Ok ()`, is unchanged. `voltaic migrate --only bang_call` respells it"
```

`token_refusals` walks a token list, and the tokens of each string hole within it, and
`token_refusal` reads one token beside its neighbours.

```voltaic
token_refusals : &[Token] -> &mut Vec ParseError -> ()
token_refusals tokens found =
  at : usize = 0
  loop
    Some token = tokens.get at else break
    before =
      | at == 0 = None
      | _       = tokens.get (at - 1)
    after = tokens.get (at + 1)
    | token_refusal token before after is Some refused = found.push refused
    | &token.kind is TokenKind.Str { parts, .. }       =
      holes = parts.iter!
      loop
        Some part = holes.next! else break
        | part is StrPart.Interp { tokens = inner, .. } = token_refusals inner found
    at += 1

token_refusal : &Token -> Option (&Token) -> Option (&Token) -> Option ParseError
token_refusal token before after =
  member = before.is_some_and (b -> b.kind == TokenKind.Dot)
  glued  = after.is_some_and (n -> n.kind == TokenKind.LParen and n.span.0 == token.span.1)
  typed  = before.is_some_and (b -> b.kind == TokenKind.Kw Keyword.Impl or b.kind == TokenKind.Kw Keyword.Dyn)
  | token.kind == TokenKind.Ne and before.is_some_and (b -> b.span.1 == token.span.0 and b.kind is TokenKind.Ident _ or TokenKind.RParen) = Some (ParseError
    code: Code.GluedNotEqual
    message: "`!=` glued to a name".to_string!
    span: token.span
    help: Some "write `a.len != 0` to compare, or `a.len! == 0` to call `len`: a `!` glued to a name is a call in Voltaic 4".to_string!)
  | member                                                                                                                                = None
  | token.kind == TokenKind.ColonColon                                                                                                    = Some $ refusal "`::` is retired: Voltaic 4 writes a path with `.`" "write `std.fs.read_to_string` for `std::fs::read_to_string` and `import a.b.{{c}}` for `import a::b::{{c}}`; inside a `rust` block `::` is Rust and stays. `voltaic migrate` respells it" token.span
  | token.kind == TokenKind.ColonEq                                                                                                       = Some $ refusal "`:=` is retired" "write `x = v`: from an inner scope `=` changes the binding in scope, and at the same depth it binds a new one. `voltaic migrate` respells it" token.span
  | token.kind == TokenKind.Bang and after.is_some_and (n -> n.kind == TokenKind.Backslash)                                               = Some $ refusal "`name! \\->` is retired" "call a macro like a function: `assert_eq a b`, `print \"{{x}}\"`, `vec 1 2 3`, and `name!` when it takes nothing. `voltaic migrate` respells it" token.span
  | &token.kind is TokenKind.Ident name and glued and typed and name.as_str! is "Fn" or "FnMut" or "FnOnce"                               = Some $ refusal "`Fn(…) -> …` is retired: a closure's type is an arrow" "write `(a -> r)` for `impl Fn(a) -> r`, `impl FnMut (a -> r)` and `dyn (a -> r)`. `voltaic migrate` respells it" token.span
  | &token.kind is TokenKind.Kw word                                                                                                      = keyword_refusal (*word) token before glued
  | _                                                                                                                                     = None
```

`keyword_refusal` is the culled words. `instance` is refused where it opens a header, at
the start of a line or after `pub` (`contextual_keywords`), so `instance = 1` is a name.
`extern` stays in a signature, where it is the
export marker `pub f : extern "C" i32 -> i32`
([doc 141 §13 Q8](<../../../docs/141 - Names, Records and Declarations.md#13-open-questions-each-with-a-recommendation>));
`move` is refused on a closure, where inference writes it
([doc 140 §8](<../../../docs/140 - 141 - What Is Implicit.md#8-519--move-is-inferred>)),
but not after `async`, where `async move` is a block; and `fn` only glued to its bracket,
since `fn (a -> b)` is Voltaic 4's pointer. `async` and `const` are refused after a
signature's spaced `:`, where they are the written markers #520 and #521 infer
([§9](<../../../docs/140 - 141 - What Is Implicit.md#9-520--async-is-inferred-from-the-effect-row>),
[§10](<../../../docs/140 - 141 - What Is Implicit.md#10-521--const-is-inferred-for-pure-total-bindings>)).
An `async` that opens a block is the block modifier, which the owner kept on 2027-01-01,
and a `const` anywhere else is a constant item, local or associated, whose keyword is its
4.0 spelling.

```voltaic
keyword_refusal : Keyword -> &Token -> Option (&Token) -> bool -> Option ParseError
keyword_refusal word token before glued =
  signature = before.is_some_and (b -> b.kind == TokenKind.Colon)
  marker    = before.is_some_and (b -> b.kind == TokenKind.Colon and b.ws_before)
  hatch     = "write the construct as Rust in a `rust` block: an item in `rust \"\"\" … \"\"\"`, and `n = rust` then `unsafe {{ *p }}` indented below for an expression. `voltaic migrate` moves it"
  | word == Keyword.Newtype                                                                       = Some $ refusal "`newtype` is retired: a one-field type is a `data`" "write `@repr transparent` then `data Meters f64` for `newtype Meters = Meters f64`. `voltaic migrate` respells it" token.span
  | word == Keyword.Errors                                                                        = Some $ refusal "`errors` is retired: an error type is a `data`" "write `data ConfigError = Missing String \"missing key: {{0}}\"`, each variant ending in its message, and a conversion as `| Parse from std.num.ParseIntError \"…\"`. `voltaic migrate` respells it" token.span
  | word == Keyword.With                                                                          = Some $ refusal "`with` is retired" "a handler is `do h` with the block below it, and a callback bind `with v = o.map` is the lambda it stands for, `o.map (v -> …)`. `voltaic migrate` respells it" token.span
  | word == Keyword.Continue                                                                      = Some $ refusal "`continue` is removed in Voltaic 4" "put the rest of the loop body under the condition that lets it run, `| e is Some x =` and the rest indented below it; `voltaic migrate --only continue` does this, and a labelled block left by `break 'label` is the early exit that remains" token.span
  | word == Keyword.Return                                                                        = Some $ refusal "`return` is removed in Voltaic 4" "a function's value is its last expression: write an early exit as a ladder row whose value is the result, `| e is Some x =` with the rest of the body under it and `| _ = v` after it, and a value found in a loop as a search (`find`, `find_map`, `any`) or a fold (`try_fold`); `voltaic migrate --only return` rewrites the ones in tail position" token.span
  | word == Keyword.Instance                                                                      = Some $ refusal "the `instance` header is removed in Voltaic 4" "an instance is a class block without the word: `Display Square` anywhere in a file, or `Display` under `data Square`, with a constraint as `Display a => Display`; an inherent block is receiver equations, or `Self` under its type. A bounded inherent block, or one for a type with a lifetime, is written in a `rust` block. `voltaic migrate --only headers` respells it" token.span
  | word == Keyword.Union                                                                         = Some $ refusal "`union` is retired: Voltaic 4 writes it in a `rust` block" hatch token.span
  | word == Keyword.Static                                                                        = Some $ refusal "`static` is retired: Voltaic 4 writes it in a `rust` block" hatch token.span
  | word == Keyword.Unsafe                                                                        = Some $ refusal "`unsafe` is retired: Voltaic 4 writes it in a `rust` block" hatch token.span
  | word == Keyword.Extern and not signature                                                      = Some $ refusal "`extern` is retired: Voltaic 4 writes it in a `rust` block" hatch token.span
  | word == Keyword.Move and not (before.is_some_and (b -> b.kind == TokenKind.Kw Keyword.Async)) = Some $ refusal "`move` is inferred where a closure escapes; delete it" "a closure that must own its captures is emitted `move`; write `x@owned` at a capture Voltaic cannot see. `voltaic migrate` deletes it" token.span
  | word == Keyword.Fn and glued                                                                  = Some $ refusal "`fn(…)` is retired: a function type is an arrow" "write `(i32 -> i32)`, or `fn (i32 -> i32)` for a pointer where the default is `impl Fn`. `voltaic migrate` respells it" token.span
  | word == Keyword.Async and marker                                                              = Some $ refusal "a written `async` is retired: it is inferred from what the function awaits" "delete it, or write `@async` above the signature when the function awaits nothing. `voltaic migrate` rewrites it" token.span
  | word == Keyword.Const and marker                                                              = Some $ refusal "a written `const` on a function is retired: `const fn` is inferred" "delete it: a private function that is pure, total and over primitives is emitted `const fn`, and a published one never is, so write one that must be in a `rust` block. `voltaic migrate` deletes it where inference agrees" token.span
  | _                                                                                             = None
```
