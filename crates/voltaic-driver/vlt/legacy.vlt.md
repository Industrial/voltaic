# String holes from the previous generation

`legacy_interpolation` rewrites Voltaic 2's `#{x}` holes to `{x}` and escapes the
braces that were literal text before, for `voltaic migrate`. It works on characters
and not tokens, because the text it reads is in a spelling the current lexer does not
accept.

```voltaic
pub legacy_interpolation : &str -> String
legacy_interpolation source =
  chars : Vec char = source.chars!.collect!
  convert $ chars.as_slice!
```

The scanning helpers: where a line ends, where a comment or a plain run of text ends,
where a string, a character literal or a bracketed group closes.

```voltaic
at : &[char] -> usize -> char
at cs i =
  | i < cs.len! = cs[i]
  | _           = '\0'

is_ident : char -> bool
is_ident c = c.is_alphanumeric! or c == '_'

push_range : &mut String -> &[char] -> usize -> usize -> ()
push_range out cs start end =
  k = start
  loop
    | not (k < end) =
      break
    out.push cs[k]
    k += 1

line_end : &[char] -> usize -> usize
line_end cs from =
  j = from
  loop
    | not (j < cs.len!) or cs[j] == '\n' =
      break
    j += 1
  j

after_spaces : &[char] -> usize -> usize
after_spaces cs from = from + indent_from cs from

indent_from : &[char] -> usize -> usize
indent_from cs from =
  j = from
  loop
    | at cs j != ' ' =
      break
    j += 1
  j - from

line_start : &[char] -> usize -> usize
line_start cs from =
  j = from
  loop
    | j == 0 or cs[j - 1] == '\n' =
      break
    j -= 1
  j

skip_plain : &[char] -> usize -> usize
skip_plain cs from =
  j = from + 1
  loop
    | not (j < cs.len!) or cs[j] == '"' =
      break
    | cs[j] == '\\'                     =
      j += 1
    j += 1
  j

find_end : &[char] -> usize -> Option usize
find_end cs from = 'done
  j     = from + 2
  depth = 1
  loop
    | not (j < cs.len!) =
      break 'done None
    | cs[j] == '{'      =
      depth += 1
    | cs[j] == '}'      =
      depth -= 1
      | depth == 0 =
        break 'done Some j
    | cs[j] == '"'      =
      j = skip_plain cs j
    j += 1

split_spec : &[char] -> Option usize
split_spec cs = 'done
  depth = 0
  i     = 0
  loop
    | not (i < cs.len!) =
      break
    c = cs[i]
    | c == '"'                         =
      i = skip_plain cs i
    | c == '(' or c == '[' or c == '{' =
      depth += 1
    | c == ')' or c == ']' or c == '}' =
      depth -= 1
    | c == ':' and depth == 0          =
      | at cs (i + 1) != ':' =
        break 'done Some i
      i += 1
    i += 1
  None

char_literal_end : &[char] -> usize -> Option usize
char_literal_end cs from = 'done
  | at cs (from + 1) == '\\'                              =
    j = from + 2
    loop
      | j > from + 12 or not (j < cs.len!) =
        break
      | cs[j] == '\''                      =
        break 'done Some $ j + 1
      j += 1
    None
  | at cs (from + 2) == '\'' and at cs (from + 1) != '\'' = Some $ from + 3
  | _                                                     = None

quote_width : &[char] -> usize -> usize
quote_width cs from =
  | at cs (from + 1) == '"' and at cs (from + 2) == '"' = 3
  | _                                                   = 1

string_end : &[char] -> usize -> usize -> Option usize
string_end cs from width = 'done
  j = from + width
  loop
    | not (j < cs.len!) =
      break 'done None
    c = cs[j]
    | c == '\\'                                                                                            =
      j += 2
      ()
    | c == '#' and at cs (j + 1) == '{'                                                                    =
      | find_end cs j is Some e =
        j = e + 1
      | _                       =
        break 'done None
    | width == 1 and c == '\n'                                                                             =
      break 'done None
    | width == 1 and c == '"' or width == 3 and c == '"' and at cs (j + 1) == '"' and at cs (j + 2) == '"' =
      break 'done Some j
    | _                                                                                                    =
      j += 1

group_end : &[char] -> usize -> usize
group_end cs from = 'done
  j     = from
  depth = 0
  loop
    | not (j < cs.len!) =
      break
    c = cs[j]
    | c == '"'                         =
      j = skip_plain cs j
    | c == '\''                        =
      | char_literal_end cs j is Some e =
        j = e - 1
    | c == '(' or c == '[' or c == '{' =
      depth += 1
    | c == ')' or c == ']' or c == '}' =
      depth -= 1
      | depth == 0 =
        break 'done j + 1
    j += 1
  cs.len!

indented_end : &[char] -> usize -> usize
indented_end cs from =
  base = indent_from cs $ line_start cs from
  pos  = line_end cs from
  loop
    next = pos + 1
    | not (next < cs.len!) =
      break
    stop  = line_end cs next
    pad   = indent_from cs next
    blank = next + pad == stop
    | not blank and pad <= base =
      break
    pos = stop
  pos
```

`body_text` converts the inside of one string.

```voltaic
body_text : &[char] -> String
body_text body =
  out = String.new!
  i   = 0
  loop
    | not (i < body.len!) =
      break
    c = body[i]
    | c == '\\' and at body (i + 1) == '#' and at body (i + 2) == '{' =
      out.push '#'
      out.push '{'
      out.push '{'
      i += 3
    | c == '\\'                                                       =
      push_range out body i $ (i + 2).min body.len!
      i += 2
    | c == '#' and at body (i + 1) == '{'                             =
      | find_end body i is Some e =
        inner        = &body[i + 2..e]
        mut head_end = inner.len!
        | split_spec inner is Some s =
          head_end = s
        head = convert $ &inner[0..head_end]
        out.push '{'
        | head_end < inner.len! =
          spec : String = inner[head_end + 1..inner.len!].iter!.collect!
          out.push_str head.trim_end!
          out.push_str " | "
          out.push_str (&spec)
        | _                     = out.push_str (&head)
        out.push '}'
        i = e + 1
    | c == '{'                                                        =
      out.push '{'
      out.push '{'
      i += 1
    | c == '}'                                                        =
      out.push '}'
      out.push '}'
      i += 1
    | _                                                               =
      out.push c
      i += 1
  out
```

`convert` walks the whole source. Comments and raw strings are copied as they are, and
each ordinary string goes through `body_text`.

```voltaic
convert : &[char] -> String
convert cs =
  out = String.new!
  i   = 0
  loop
    | not (i < cs.len!) =
      break
    c = cs[i]
    | c == '-' and at cs (i + 1) == '-' and " \n-|!\t\0".contains (at cs $ i + 2)                                              =
      j = line_end cs i
      push_range out cs i j
      i = j
    | c == 'r' and (i == 0 or not is_ident cs[i - 1]) and (at cs (i + 1) == '"' or at cs (i + 1) == '#')                       =
      mut hashes = 0
      loop
        | at cs (i + 1 + hashes) != '#' =
          break
        hashes += 1
      | at cs (i + 1 + hashes) == '"' =
        mut j = i + 2 + hashes
        loop
          | not (j < cs.len!) or cs[j] == '"' and (0..hashes).all (h -> at cs (j + 1 + h) == '#') =
            break
          j += 1
        end = (j + 1 + hashes).min cs.len!
        push_range out cs i end
        i = end
      | _                             =
        out.push c
        i += 1
    | c == '!' and i > 0 and is_ident cs[i - 1] and "([{{".contains (at cs $ i + 1)                                            =
      j = group_end cs $ i + 1
      push_range out cs i j
      i = j
    | c == '!' and i > 0 and is_ident cs[i - 1] and at cs (i + 1) == ' ' and "([{{".contains (at cs $ after_spaces cs $ i + 1) =
      j = group_end cs $ after_spaces cs $ i + 1
      push_range out cs i j
      i = j
    | c == '!' and i > 0 and is_ident cs[i - 1] and at cs (i + 1) == '\n'                                                      =
      j = indented_end cs i
      push_range out cs i j
      i = j
    | c == '\''                                                                                                                =
      | char_literal_end cs i is Some e =
        push_range out cs i e
        i = e
      | _                               =
        out.push c
        i += 1
    | c == '"'                                                                                                                 =
      width = quote_width cs i
      | string_end cs i width is Some e =
        body  = &cs[i + width..e]
        mut j = i
        loop
          | not (j < i + width) =
            break
          out.push '"'
          j += 1
        out.push_str (&body_text body)
        mut j = e
        loop
          | not (j < e + width) =
            break
          out.push '"'
          j += 1
        i = e + width
      | _                               =
        mut stop = line_end cs i
        | width == 3 =
          stop = cs.len!
        push_range out cs i stop
        i = stop
    | _                                                                                                                        =
      out.push c
      i += 1
  out

test "an interpolation and its spec are respelled"
  assert_eq (legacy_interpolation "x = \"a #{{n:.2}} b\"") "x = \"a {{n | .2}} b\""

test "literal braces are doubled and an escaped marker survives"
  assert_eq (legacy_interpolation "\"{{ \\#{{ }}\"") "\"{{{{ #{{{{ }}}}\""

test "an unterminated string is left as written"
  assert_eq (legacy_interpolation "x = \"a {{ #{{n}}\ny = 1") "x = \"a {{ #{{n}}\ny = 1"

test "a raw string, a comment and a verbatim macro body are left alone"
  assert_eq (legacy_interpolation "r\"{{ #{{x}} }}\"\n-- #{{x}} {{\nformat!(\"{{}}\", a)\n") "r\"{{ #{{x}} }}\"\n-- #{{x}} {{\nformat!(\"{{}}\", a)\n"
```
