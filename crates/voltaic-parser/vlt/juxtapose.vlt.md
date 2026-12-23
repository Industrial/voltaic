# Juxtaposed type application

Voltaic writes a type application by juxtaposition, `Map String u64`, where Rust writes
`Map<String, u64>`. This file converts between the two spellings of type text. A small
tokenizer splits the text into words and brackets, and `render` writes a run of tokens with
angle brackets, grouping each argument.

```voltaic
@!voltaic::propagate

data Tok
  text   String
  spaced bool

is_keyword : &str -> bool
is_keyword word = word == "mut" || word == "dyn" || word == "impl" || word == "const" || word == "fn" || word == "unsafe" || word == "extern" || word == "for" || word == "where" || word == "as" || word == "async" || word == "move" || word == "fail" || word == "ref"

is_word_char : char -> bool
is_word_char c = c.is_alphanumeric () || c == '_' || c == '\'' || c == ':' || c == '#'

tokens : &str -> Vec Tok
tokens text =
  chars : Vec char  = text.chars ().collect ()
  mut out : Vec Tok = Vec::new ()
  mut word          = String::new ()
  mut word_spaced   = false
  mut pending       = false
  mut i             = 0
  loop
    | !(i < chars.len ()) =
      break
    c = chars[i]
    | c == ' '       =
      | !word.is_empty () =
        out.push (Tok {
          text = word.clone (),
          spaced = word_spaced,
        })
        word.clear ()
      pending := true
    | is_word_char c =
      | word.is_empty () =
        word_spaced := pending
        pending := false
      word.push c
    | _              =
      | !word.is_empty () =
        out.push (Tok {
          text = word.clone (),
          spaced = word_spaced,
        })
        word.clear ()
      out.push (Tok {
        text = c.to_string (),
        spaced = pending,
      })
      pending := false
    i += 1
  | !word.is_empty () = out.push (Tok {
    text = word,
    spaced = word_spaced,
  })
  out

is_open : &Tok -> bool
is_open t = t.text == "(" || t.text == "["

is_word : &Tok -> bool
is_word t =
  Some first = t.text.chars ().next () else return false
  first.is_alphanumeric () || first == '_' || first == '\''

is_head : &Tok -> bool
is_head t =
  Some first = t.text.chars ().next () else return false
  (first.is_alphabetic () || first == '_') && !is_keyword (&t.text)

starts_arg : &[Tok] -> usize -> usize -> bool
starts_arg toks k hi = k < hi && toks[k].spaced && (toks[k].text == "&" && k + 1 < hi || is_open (&toks[k]) || is_word (&toks[k]) && !is_keyword (&toks[k].text))

close_of : &[Tok] -> usize -> usize -> usize
close_of toks open hi =
  mut depth : i32 = 0
  mut i           = open
  loop
    | !(i < hi)                                                          =
      break
    | toks[i].text == "(" || toks[i].text == "[" || toks[i].text == "{{" =
      depth += 1
    | toks[i].text == ")" || toks[i].text == "]" || toks[i].text == "}}" =
      depth -= 1
      | depth == 0 =
        return i
    | _                                                                  = ()
    i += 1
  hi

is_single : &[Tok] -> usize -> usize -> bool
is_single toks lo hi =
  | lo >= hi =
    return false
  mut depth : i32 = 0
  mut i           = lo
  loop
    | !(i < hi) =
      break
    t = &toks[i]
    | t.text == "(" || t.text == "[" || t.text == "{{" || t.text == "<" =
      depth += 1
    | t.text == ")" || t.text == "]" || t.text == "}}"                  =
      depth -= 1
    | t.text == ">"                                                     =
      | !(i > lo && toks[i - 1].text == "-") =
        depth -= 1
    | t.text == "," && depth == 0                                       =
      return false
    | _                                                                 = ()
    i += 1
  true

render : &[Tok] -> usize -> usize -> String
render toks lo hi =
  mut out = String::new ()
  mut i   = lo
  loop
    | !(i < hi) =
      break
    t = &toks[i]
    | t.spaced && i > lo = out.push ' '

    | is_open t                               =
      close = close_of toks i hi
      | close >= hi =
        out.push_str (&t.text)
        i += 1
        continue
      out.push_str (&t.text)
      out.push_str (&render toks (i + 1) close)
      out.push_str (&toks[close].text)
      i := close + 1
    | is_head t && starts_arg toks (i + 1) hi =
      mut args : Vec String = Vec::new ()
      mut k = i + 1
      loop
        | !starts_arg toks k hi =
          break
        | is_open $ &toks[k]    =
          close = close_of toks k hi
          | close >= hi =
            break
          inner = render toks (k + 1) close
          | toks[k].text == "(" && is_single toks (k + 1) close = args.push inner
          | _                                                   = args.push (format! \-> "{toks[k].text}{inner}{toks[close].text}")
          k := close + 1
        | toks[k].text == "&"   =
          mut shown = "&".to_string ()
          mut at    = k + 1
          | at < hi && toks[at].text.starts_with '\'' =
            shown.push_str (&toks[at].text)
            shown.push ' '
            at += 1
          has_mut = at < hi && toks[at].text == "mut"
          | has_mut =
            shown.push_str "mut "
            at += 1
          past = at >= hi
          | past =
            break
          opens = is_open $ &toks[at]
          | opens && close_of toks at hi >= hi =
            break
          | opens                              =
            close = close_of toks at hi
            inner = render toks (at + 1) close
            shown.push_str (&format! \-> "{toks[at].text}{inner}{toks[close].text}")
            k := close + 1
          | _                                  =
            shown.push_str (&toks[at].text)
            k := at + 1
          args.push shown
        | _                     =
          args.push (toks[k].text.clone ())
          k += 1
      | args.is_empty () =
        out.push_str (&t.text)
        i += 1
        continue
      out.push_str (&format! \-> "{t.text}<{(args.join ", ")}>")
      i := k
    | _                                       =
      out.push_str (&t.text)
      i += 1
  out
```

`juxtapose` turns the Voltaic spelling into Rust's, and leaves text with no space alone.

```voltaic
pub(crate) juxtapose : &str -> String
juxtapose text =
  | !text.contains ' ' =
    return text.to_string ()
  toks  = tokens text
  n     = toks.len ()
  whole = render (&toks) 0 n
  | whole == text =
    return whole
  wrapped        = toks[0].text == "(" && close_of (&toks) 0 n == n - 1 && is_single (&toks) 1 (n - 1)
  inner_first    = toks.get 1
  holds_a_prefix = inner_first.is_some_and (\t -> t.text == "dyn" || t.text == "impl" || t.text == "for")
  | wrapped && !holds_a_prefix =
    return render (&toks) 1 $ n - 1
  whole

matching : &[char] -> usize -> usize
matching chars open =
  mut depth : i32 = 0
  mut i           = open
  loop
    | !(i < chars.len ()) =
      break
    c = chars[i]
    | c == '(' || c == '[' || c == '{' || c == '<' =
      depth += 1
    | c == ')' || c == ']' || c == '}'             =
      depth -= 1
      | depth == 0 =
        return i
    | c == '>'                                     =
      | !(i > open && chars[i - 1] == '-') =
        depth -= 1
        | depth == 0 =
          return i
    | _                                            = ()
    i += 1
  chars.len ()

split_args : &[char] -> usize -> usize -> Vec String
split_args chars lo hi =
  mut parts : Vec String = Vec::new ()
  mut current = String::new ()
  mut depth : i32 = 0
  mut i = lo
  loop
    | !(i < hi) =
      break
    c = chars[i]
    | c == ',' && depth == 0                                                           =
      parts.push (current.trim ().to_string ())
      current.clear ()
    | c == '(' || c == '[' || c == '{' || c == '<'                                     =
      depth += 1
      current.push c
    | c == ')' || c == ']' || c == '}' || c == '>' && !(i > lo && chars[i - 1] == '-') =
      depth -= 1
      current.push c
    | _                                                                                = current.push c
    i += 1
  parts.push (current.trim ().to_string ())
  parts

has_no_spelling : &str -> bool
has_no_spelling arg =
  Some first = arg.chars ().next () else return true
  first == '\'' || first == '{' || first == '-' || first.is_ascii_digit () || arg.contains '='

wrapped : &str -> String
wrapped s =
  chars : Vec char = s.chars ().collect ()
  | !chars.is_empty () && chars.iter ().all (\c -> is_word_char $ *c) || (s.starts_with '(' || s.starts_with '[') && matching (&chars) 0 + 1 == chars.len () =
    return s.to_string ()
  format! \-> "({s})"

is_head_word : &str -> bool
is_head_word word =
  Some first = word.chars ().next () else return false
  (first.is_alphabetic () || first == '_') && !word.ends_with ':' && !is_keyword word
```

`spelled` goes the other way, turning angle brackets into juxtaposition, and `juxtaposed`
returns that spelling only when converting it back gives the original, so the formatter
never changes what a type means.

```voltaic
pub(crate) spelled : &str -> String
spelled text =
  chars : Vec char = text.chars ().collect ()
  mut out          = String::new ()
  mut i            = 0
  loop
    | !(i < chars.len ()) =
      break
    c = chars[i]
    | is_word_char c =
      mut j = i
      loop
        | !(j < chars.len () && is_word_char chars[j]) =
          break
        j += 1
      word : String = chars[i..j].iter ().collect ()
      | j < chars.len () && chars[j] == '<' && is_head_word (&word) =
        close = matching (&chars) j
        | close < chars.len () =
          args = split_args (&chars) (j + 1) close
          inner : Vec String = (args.iter ().map (\a -> spelled a)).collect ()
          | args.iter ().any (\a -> has_no_spelling a) = out.push_str (&format! \-> "{word}<{(inner.join ", ")}>")
          | _                                          =
            out.push_str (&word)
            mut it = inner.iter ()
            loop
              Some a = it.next () else break
              out.push ' '
              out.push_str (&wrapped a)
          i := close + 1
          continue
      out.push_str (&word)
      i := j
    | _              =
      out.push c
      i += 1
  out

without_spaces : &str -> String
without_spaces text = (text.chars ().filter (\c -> *c != ' ')).collect ()

pub juxtaposed : &str -> String
juxtaposed text =
  | !text.contains '<' =
    return text.to_string ()
  candidate = spelled text
  | without_spaces (&juxtapose (&candidate)) == without_spaces text =
    return candidate
  text.to_string ()

test "a juxtaposed application becomes angle brackets"
  assert_eq! \-> juxtapose "Vec i32" \-> "Vec<i32>"
  assert_eq! \-> juxtapose "Map String u64" \-> "Map<String, u64>"
  assert_eq! \-> juxtapose "Result () String" \-> "Result<(), String>"

test "parentheses nest an application"
  assert_eq! \-> juxtapose "Vec (Vec i32)" \-> "Vec<Vec<i32>>"
  assert_eq! \-> juxtapose "Map String (Vec u8)" \-> "Map<String, Vec<u8>>"
  assert_eq! \-> juxtapose "Map String (i32, u8)" \-> "Map<String, (i32, u8)>"

test "an application inside brackets or a tuple or a reference"
  assert_eq! \-> juxtapose "Option<Vec i32>" \-> "Option<Vec<i32>>"
  assert_eq! \-> juxtapose "(Vec i32, u8)" \-> "(Vec<i32>, u8)"
  assert_eq! \-> juxtapose "&mut Vec i32" \-> "&mut Vec<i32>"
  assert_eq! \-> juxtapose "&'a Vec i32" \-> "&'a Vec<i32>"
  assert_eq! \-> juxtapose "(Vec i32)" \-> "Vec<i32>"

test "an application binds tighter than an arrow"
  assert_eq! \-> juxtapose "Vec i32 -> u8" \-> "Vec<i32> -> u8"

test "rust spellings are untouched"
  assert_eq! \-> juxtapose "Vec<i32>" \-> "Vec<i32>"
  assert_eq! \-> juxtapose "&'a str" \-> "&'a str"
  assert_eq! \-> juxtapose "impl Fn(char) -> bool" \-> "impl Fn(char) -> bool"
  assert_eq! \-> juxtapose "dyn Display + Send" \-> "dyn Display + Send"
  assert_eq! \-> juxtapose "(dyn Display)" \-> "(dyn Display)"
  assert_eq! \-> juxtapose "i32 ! fail String" \-> "i32 ! fail String"

test "a reference is an ordinary argument of an application"
  assert_eq! \-> juxtapose "Result u8 &str" \-> "Result<u8, &str>"
  assert_eq! \-> juxtapose "Result u8 &'a str" \-> "Result<u8, &'a str>"
  assert_eq! \-> juxtapose "Result u8 &mut str" \-> "Result<u8, &mut str>"

test "an angle application is spelled by juxtaposition"
  assert_eq! \-> juxtaposed "Vec<i32>" \-> "Vec i32"
  assert_eq! \-> juxtaposed "HashMap<String, Vec<u8>>" \-> "HashMap String (Vec u8)"
  assert_eq! \-> juxtaposed "Result<(), String>" \-> "Result () String"
  assert_eq! \-> juxtaposed "Option<&str>" \-> "Option (&str)"
  assert_eq! \-> juxtaposed "Vec<i32> -> Option<u8>" \-> "Vec i32 -> Option u8"

test "forms with no juxtaposed spelling keep their angle brackets"
  assert_eq! \-> juxtaposed "Foo<'a, T>" \-> "Foo<'a, T>"
  assert_eq! \-> juxtaposed "impl Iterator<Item = u8>" \-> "impl Iterator<Item = u8>"
  assert_eq! \-> juxtaposed "Buf<4>" \-> "Buf<4>"
```
