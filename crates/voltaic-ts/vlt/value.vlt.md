# Constant values

`literal` prints a constant's value as a JavaScript literal: numbers, strings, booleans,
characters as one-character strings, `()` and `None` as `null`, negation, and tuples and
lists as arrays. Anything else is refused, since evaluating it is Rust's job.

```voltaic
@!voltaic::propagate

import voltaic_ast::{Expr, UnaryOp}

pub literal : &Expr -> Result String String
literal expr =
  | expr is Expr::Num { text, .. }                                = ~number text
  | expr is Expr::StrLit { value = held, .. }                     = ~string held
  | expr is Expr::Bool { value = held, .. }                       = Ok $ held.to_string ()
  | expr is Expr::Char { value = held, .. }                       = Ok $ quoted $ &held.to_string ()
  | expr is Expr::Unit { .. }                                     = Ok $ String::from "null"
  | expr is Expr::Ident ident && ident.text == "None"             = Ok $ String::from "null"
  | expr is Expr::Paren { inner, .. }                             = ~literal inner
  | expr is Expr::Unary { op = UnaryOp::Neg, operand, .. }        =
    held = literal operand
    Ok $ format! \-> "-{held}"
  | expr is Expr::Tuple { items, .. } or Expr::List { items, .. } =
    parts = every items
    Ok $ format! \-> "[{(.join ", " parts)}]"
  | _                                                             = Err $ String::from "a constant whose value is not a literal is not printed"
```

`every` prints a list's items. `number` prints a decimal literal without its separators and
type suffix, and refuses another radix. `string` decodes a string literal's escapes,
refusing a raw string or an escape it does not know, and `quoted` writes the text back
with JavaScript's escapes.

```voltaic
every : &[Expr] -> Result (Vec String) String
every items =
  mut parts : Vec String = Vec::new ()
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    held = literal item
    parts.push held
  Ok parts

number : &str -> Result String String
number text =
  digits : String = (text.chars ().filter (\c -> *c != '_')).collect ()
  | digits.starts_with "0x" || digits.starts_with "0o" || digits.starts_with "0b" =
    return Err $ String::from "a constant written in a radix other than ten is not printed"
  suffixes = ["u8", "u16", "u32", "u64", "u128", "usize", "i8", "i16", "i32", "i64", "i128", "isize", "f32", "f64"]
  mut body = digits.as_str ()
  mut it = suffixes.into_iter ()
  loop
    Some suffix = it.next () else break
    | body.strip_suffix suffix is Some rest =
      body := rest
  | body.is_empty () || !body.chars ().all (\c -> c.is_ascii_digit () || c == '.' || c == 'e' || c == 'E' || c == '-' || c == '+') =
    return Err $ format! \-> "the number `{text}` is not printed"
  Ok $ body.to_string ()

string : &str -> Result String String
string text =
  Some inner = (text.strip_prefix '"').and_then (\rest -> rest.strip_suffix '"') else return Err $ String::from "a raw string is not printed"
  mut out = String::new ()
  mut it  = inner.chars ()
  loop
    Some c = it.next () else break
    | c != '\\' =
      out.push c
      continue
    Some escaped = it.next () else return Err $ String::from "a string ending in a backslash is not printed"
    | escaped is 'n'  = out.push '\n'
    | escaped is 't'  = out.push '\t'
    | escaped is 'r'  = out.push '\r'
    | escaped is '\\' = out.push '\\'
    | escaped is '"'  = out.push '"'
    | escaped is '\'' = out.push '\''
    | _               =
      return Err $ format! \-> "the escape `\\{escaped}` is not printed"
  Ok $ quoted $ &out

quoted : &str -> String
quoted text =
  mut out = String::from "\""
  mut it = text.chars ()
  loop
    Some c = it.next () else break
    | c is '"'        = out.push_str "\\\""
    | c is '\\'       = out.push_str "\\\\"
    | c is '\n'       = out.push_str "\\n"
    | c is '\t'       = out.push_str "\\t"
    | c is '\r'       = out.push_str "\\r"
    | c.is_control () =
      code = c as u32
      out.push_str (&format! \-> "\\u{code | 04x}")
    | _               = out.push c
  out.push '"'
  out

test "a number loses its separators and its suffix"
  assert_eq! \-> number "1_000u32" \-> Ok $ String::from "1000"

test "a string is re-quoted for TypeScript"
  assert_eq! \-> string "\"a\\\"b\\n\"" \-> Ok $ String::from "\"a\\\"b\\n\""
```
