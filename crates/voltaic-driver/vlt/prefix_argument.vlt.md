# `f -x` is a subtraction

`f -x` and `f *x` parse as binary expressions, because a prefix operator needs
parentheses to be an argument. When `f` is a function that wants an argument, that is
almost never what was meant. `prefix_sites` finds the pattern by token: an identifier,
then `-` or `*` with a space before and none after, then the start of an operand. It
reports only when the identifier is a declared function, a declared member after a
dot, or one of the standard methods in `TAKES_ONE`. [`lint`](lint.vlt.md) turns each
site into a warning with `prefix_message` and `prefix_help`.

```voltaic
import voltaic_diag.Span
import voltaic_lexer.TokenKind

pub(crate) const TAKES_ONE : &[&str] = &["push", "push_str", "max", "min", "pow", "powi", "powf", "contains", "extend", "insert", "remove", "get", "join", "starts_with", "ends_with", "split", "abs_diff", "clamp", "append", "retain", "truncate", "resize", "swap", "wrapping_add", "wrapping_sub", "wrapping_mul", "saturating_add", "saturating_sub", "checked_add", "checked_sub", "checked_mul"]

pub(crate) prefix_message : &str -> &str -> &str -> String
prefix_message callee op operand = format "`{callee} {op}{operand}` is the binary `{callee} {op} {operand}`, and `{callee}` still wants an argument"

pub(crate) prefix_help : &str -> &str -> &str -> String
prefix_help callee op operand = format "did you mean `({op}{operand})`? Write `{callee} ({op}{operand})` to pass it as the argument, or `{callee} {op} {operand}` with a space on both sides if the subtraction or product is meant"

pub(crate) prefix_sites : &str -> Option (&Program) -> Vec (Span, String, String, String)
prefix_sites source program =
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    functions = declared_functions program
    members   = declared_members program
    found     = Vec.new!
    at        = 0
    loop
      at += 1
      | at + 1 >= tokens.len! =
        break
      callee = &tokens[at - 1]
      op     = &tokens[at]
      next   = &tokens[at + 1]
      | &callee.kind is TokenKind.Ident name =
        | not (op.kind == TokenKind.Star or op.kind == TokenKind.Minus) or not op.ws_before or next.ws_before or not (starts_operand $ &next.kind) = ()
        | _                                                                                                                                        =
          after_dot = at >= 2 and tokens[at - 2].kind == TokenKind.Dot
          wants =
            | after_dot = TAKES_ONE.contains (&name.as_str!) or members.contains name
            | _         = functions.contains name
          | not wants = ()
          | _         =
            text =
              | op.kind == TokenKind.Star = "*"
              | _                         = "-"
            operand = source[next.span.0..next.span.1].to_string!
            from =
              | after_dot and at >= 3 and tokens[at - 3].kind is TokenKind.Ident _ = tokens[at - 3].span.0
              | _                                                                  = callee.span.0
            shown = source[from..callee.span.1].to_string!
            found.push (op.span, shown, text.to_string!, operand)
    found
  | _                                                                                                  = Vec.new!
```

The names the program declares, for the test above.

```voltaic
starts_operand : &TokenKind -> bool
starts_operand (TokenKind.Ident _ or TokenKind.Int _ or TokenKind.Float _ or TokenKind.LParen) = true
starts_operand _ = false

declared_functions : Option (&Program) -> Vec String
declared_functions (Some tree) = (tree.items.iter!.filter_map (item -> match_function item false)).collect!
declared_functions _           = Vec.new!

declared_members : Option (&Program) -> Vec String
declared_members (Some tree) = (tree.items.iter!.filter_map (item -> match_function item true)).collect!
declared_members _           = Vec.new!

match_function : &Item -> bool -> Option String
match_function item member =
  | item is Item.Fn f =
    | member != f.owner.is_some! = None
    | _                          =
      wanted =
        | member = 2
        | _      = 1
      | f.sig.params.len! < wanted = None
      | _                          = Some $ f.name.text.clone!
  | _                 = None
```
