# Juxtaposed type application

Voltaic writes a type application by juxtaposition, `Map String u64`, where Rust writes
`Map<String, u64>`. This file converts between the two spellings of type text. A small
tokenizer splits the text into words and brackets, and `render` writes a run of tokens with
angle brackets, grouping each argument.

```voltaic
data Tok
  text   String
  spaced bool

is_keyword : &str -> bool
is_keyword word = word == "mut" or word == "dyn" or word == "impl" or word == "const" or word == "fn" or word == "unsafe" or word == "extern" or word == "for" or word == "where" or word == "as" or word == "async" or word == "move" or word == "fail" or word == "ref"

is_word_char : char -> bool
is_word_char c = c.is_alphanumeric! or c == '_' or c == '\'' or c == ':' or c == '#'

tokens : &str -> Vec Tok
tokens text =
  chars : Vec char = text.chars!.collect!
  out : Vec Tok = Vec.new!
  mut word = String.new!
  word_spaced = false
  pending = false
  i = 0
  loop
    | not (i < chars.len!) =
      break
    c = chars[i]
    | c == ' '       =
      | not word.is_empty! =
        out.push (Tok text: word.clone! spaced: word_spaced)
        word.clear!
      pending = true
    | is_word_char c =
      | word.is_empty! =
        word_spaced = pending
        pending     = false
      word.push c
    | _              =
      | not word.is_empty! =
        out.push (Tok text: word.clone! spaced: word_spaced)
        word.clear!
      out.push (Tok text: c.to_string! spaced: pending)
      pending = false
    i += 1
  | not word.is_empty! = out.push (Tok text: word spaced: word_spaced)
  out

is_open : &Tok -> bool
is_open t = t.text == "(" or t.text == "["

is_word : &Tok -> bool
is_word t =
  | t.text.chars!.next! is Some first = first.is_alphanumeric! or first == '_' or first == '\''
  | _                                 = false

is_head : &Tok -> bool
is_head t =
  | t.text.chars!.next! is Some first = (first.is_alphabetic! or first == '_') and not is_keyword (&t.text)
  | _                                 = false

starts_arg : &[Tok] -> usize -> usize -> bool
starts_arg toks k hi = k < hi and toks[k].spaced and (toks[k].text == "&" and k + 1 < hi or is_open (&toks[k]) or is_word (&toks[k]) and not is_keyword (&toks[k].text))

close_of : &[Tok] -> usize -> usize -> usize
close_of toks open hi =
  depth : i32 = 0
  i           = open
  'done
    loop
      | not (i < hi)                                                       =
        break
      | toks[i].text == "(" or toks[i].text == "[" or toks[i].text == "{{" =
        depth += 1
      | toks[i].text == ")" or toks[i].text == "]" or toks[i].text == "}}" =
        depth -= 1
        | depth == 0 =
          break 'done i
      | _                                                                  = ()
      i += 1
    hi

is_single : &[Tok] -> usize -> usize -> bool
is_single toks lo hi =
  | lo >= hi = false
  | _        =
    depth : i32 = 0
    i           = lo
    'done
      loop
        | not (i < hi) =
          break
        t = &toks[i]
        | t.text == "(" or t.text == "[" or t.text == "{{" or t.text == "<" =
          depth += 1
        | t.text == ")" or t.text == "]" or t.text == "}}"                  =
          depth -= 1
        | t.text == ">"                                                     =
          | not (i > lo and toks[i - 1].text == "-") =
            depth -= 1
        | t.text == "," and depth == 0                                      =
          break 'done false
        | _                                                                 = ()
        i += 1
      true

render : &[Tok] -> usize -> usize -> String
render toks lo hi =
  out = String.new!
  i   = lo
  loop
    | not (i < hi) =
      break
    t = &toks[i]
    | t.spaced and i > lo = out.push ' '

    | is_open t                                =
      close = close_of toks i hi
      | close >= hi =
        out.push_str (&t.text)
        i += 1
      | _           =
        out.push_str (&t.text)
        out.push_str (&render toks (i + 1) close)
        out.push_str (&toks[close].text)
        i = close + 1
    | is_head t and starts_arg toks (i + 1) hi =
      mut args : Vec String = Vec.new!
      mut k = i + 1
      loop
        | not starts_arg toks k hi =
          break
        | is_open $ &toks[k]       =
          close = close_of toks k hi
          | close >= hi =
            break
          inner = render toks (k + 1) close
          | toks[k].text == "(" and is_single toks (k + 1) close = args.push inner
          | _                                                    = args.push (format "{toks[k].text}{inner}{toks[close].text}")
          k = close + 1
        | toks[k].text == "&"      =
          mut shown = "&".to_string!
          mut at    = k + 1
          | at < hi and toks[at].text.starts_with '\'' =
            shown.push_str (&toks[at].text)
            shown.push ' '
            at += 1
          has_mut = at < hi and toks[at].text == "mut"
          | has_mut =
            shown.push_str "mut "
            at += 1
          past = at >= hi
          | past =
            break
          opens = is_open $ &toks[at]
          | opens and close_of toks at hi >= hi =
            break
          | opens                               =
            close = close_of toks at hi
            inner = render toks (at + 1) close
            shown.push_str (&format "{toks[at].text}{inner}{toks[close].text}")
            k = close + 1
          | _                                   =
            shown.push_str (&toks[at].text)
            k = at + 1
          args.push shown
        | _                        =
          args.push toks[k].text.clone!
          k += 1
      | args.is_empty! =
        out.push_str (&t.text)
        i += 1
      | _              =
        out.push_str (&format "{t.text}<{(args.join ", ")}>")
        i = k
    | _                                        =
      out.push_str (&t.text)
      i += 1
  out
```

`juxtapose` turns the Voltaic spelling into Rust's, and leaves text with no space alone.

```voltaic
pub(crate) juxtapose : &str -> String
juxtapose text =
  | not text.contains ' ' = text.to_string!
  | _                     =
    toks  = tokens text
    n     = toks.len!
    whole = render (&toks) 0 n
    | whole == text = whole
    | _             =
      wrapped        = toks[0].text == "(" and close_of (&toks) 0 n == n - 1 and is_single (&toks) 1 (n - 1)
      inner_first    = toks.get 1
      holds_a_prefix = inner_first.is_some_and (t -> t.text == "dyn" or t.text == "impl" or t.text == "for")
      | wrapped and not holds_a_prefix = render (&toks) 1 $ n - 1
      | _                              = whole

matching : &[char] -> usize -> usize
matching chars open =
  depth : i32 = 0
  i           = open
  'done
    loop
      | not (i < chars.len!) =
        break
      c = chars[i]
      | c == '(' or c == '[' or c == '{' or c == '<' =
        depth += 1
      | c == ')' or c == ']' or c == '}'             =
        depth -= 1
        | depth == 0 =
          break 'done i
      | c == '>'                                     =
        | not (i > open and chars[i - 1] == '-') =
          depth -= 1
          | depth == 0 =
            break 'done i
      | _                                            = ()
      i += 1
    chars.len!

split_args : &[char] -> usize -> usize -> Vec String
split_args chars lo hi =
  parts : Vec String = Vec.new!
  mut current = String.new!
  depth : i32 = 0
  i = lo
  loop
    | not (i < hi) =
      break
    c = chars[i]
    | c == ',' and depth == 0                                                               =
      parts.push (current.trim!.to_string!)
      current.clear!
    | c == '(' or c == '[' or c == '{' or c == '<'                                          =
      depth += 1
      current.push c
    | c == ')' or c == ']' or c == '}' or c == '>' and not (i > lo and chars[i - 1] == '-') =
      depth -= 1
      current.push c
    | _                                                                                     = current.push c
    i += 1
  parts.push (current.trim!.to_string!)
  parts

has_no_spelling : &str -> bool
has_no_spelling arg =
  | arg.chars!.next! is Some first = first == '\'' or first == '{' or first == '-' or first.is_ascii_digit! or arg.contains '='
  | _                              = true

wrapped : &str -> String
wrapped s =
  chars : Vec char = s.chars!.collect!
  | not chars.is_empty! and chars.iter!.all (c -> is_word_char $ *c) or (s.starts_with '(' or s.starts_with '[') and matching chars 0 + 1 == chars.len! = s.to_string!
  | _                                                                                                                                                   = format "({s})"

is_head_word : &str -> bool
is_head_word word =
  | word.chars!.next! is Some first = (first.is_alphabetic! or first == '_') and not word.ends_with ':' and not is_keyword word
  | _                               = false
```

`spelled` goes the other way, turning angle brackets into juxtaposition, and `juxtaposed`
returns that spelling only when converting it back gives the original, so the formatter
never changes what a type means.

```voltaic
pub(crate) spelled : &str -> String
spelled text =
  chars : Vec char = text.chars!.collect!
  out = String.new!
  i = 0
  loop
    | not (i < chars.len!) =
      break
    c = chars[i]
    | is_word_char c =
      mut j = i
      loop
        | not (j < chars.len! and is_word_char chars[j]) =
          break
        j += 1
      word : String = chars[i..j].iter!.collect!
      | j < chars.len! and chars[j] == '<' and is_head_word (&word) =
        close = matching chars j
        | close < chars.len! =
          args = split_args chars (j + 1) close
          inner : Vec String = (args.iter!.map (a -> spelled a)).collect!
          | args.iter!.any (a -> has_no_spelling a) = out.push_str (&format "{word}<{(inner.join ", ")}>")
          | _                                       =
            out.push_str (&word)
            it = inner.iter!
            loop
              Some a = it.next! else break
              out.push ' '
              out.push_str (&wrapped a)
          i = close + 1
        | _                  =
          out.push_str (&word)
          i = j
      | _                                                           =
        out.push_str (&word)
        i = j
    | _              =
      out.push c
      i += 1
  out

without_spaces : &str -> String
without_spaces text = (text.chars!.filter (c -> *c != ' ')).collect!

pub juxtaposed : &str -> String
juxtaposed text =
  | not text.contains '<' = text.to_string!
  | _                     =
    candidate = spelled text
    | without_spaces (&juxtapose candidate) == without_spaces text = candidate
    | _                                                            = text.to_string!

test "a juxtaposed application becomes angle brackets"
  assert_eq (juxtapose "Vec i32") "Vec<i32>"
  assert_eq (juxtapose "Map String u64") "Map<String, u64>"
  assert_eq (juxtapose "Result () String") "Result<(), String>"

test "parentheses nest an application"
  assert_eq (juxtapose "Vec (Vec i32)") "Vec<Vec<i32>>"
  assert_eq (juxtapose "Map String (Vec u8)") "Map<String, Vec<u8>>"
  assert_eq (juxtapose "Map String (i32, u8)") "Map<String, (i32, u8)>"

test "an application inside brackets or a tuple or a reference"
  assert_eq (juxtapose "Option<Vec i32>") "Option<Vec<i32>>"
  assert_eq (juxtapose "(Vec i32, u8)") "(Vec<i32>, u8)"
  assert_eq (juxtapose "&mut Vec i32") "&mut Vec<i32>"
  assert_eq (juxtapose "&'a Vec i32") "&'a Vec<i32>"
  assert_eq (juxtapose "(Vec i32)") "Vec<i32>"

test "an application binds tighter than an arrow"
  assert_eq (juxtapose "Vec i32 -> u8") "Vec<i32> -> u8"

test "rust spellings are untouched"
  assert_eq (juxtapose "Vec<i32>") "Vec<i32>"
  assert_eq (juxtapose "&'a str") "&'a str"
  assert_eq (juxtapose "impl Fn(char) -> bool") "impl Fn(char) -> bool"
  assert_eq (juxtapose "dyn Display + Send") "dyn Display + Send"
  assert_eq (juxtapose "(dyn Display)") "(dyn Display)"
  assert_eq (juxtapose "i32 ! fail String") "i32 ! fail String"

test "a reference is an ordinary argument of an application"
  assert_eq (juxtapose "Result u8 &str") "Result<u8, &str>"
  assert_eq (juxtapose "Result u8 &'a str") "Result<u8, &'a str>"
  assert_eq (juxtapose "Result u8 &mut str") "Result<u8, &mut str>"

test "an angle application is spelled by juxtaposition"
  assert_eq (juxtaposed "Vec<i32>") "Vec i32"
  assert_eq (juxtaposed "HashMap<String, Vec<u8>>") "HashMap String (Vec u8)"
  assert_eq (juxtaposed "Result<(), String>") "Result () String"
  assert_eq (juxtaposed "Option<&str>") "Option (&str)"
  assert_eq (juxtaposed "Vec<i32> -> Option<u8>") "Vec i32 -> Option u8"

test "forms with no juxtaposed spelling keep their angle brackets"
  assert_eq (juxtaposed "Foo<'a, T>") "Foo<'a, T>"
  assert_eq (juxtaposed "impl Iterator<Item = u8>") "impl Iterator<Item = u8>"
  assert_eq (juxtaposed "Buf<4>") "Buf<4>"
```
