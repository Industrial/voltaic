# Function types as arrows

[#525](<../../../../docs/141 - Names, Records and Declarations.md#65-the-migrator-rewrite>)
writes a function type as a parenthesised arrow, and its position decides the Rust type
(doc 141 §6.1's table), so the rewrite is that table read backwards. A Rust-style
function type in a signature's parameter or result, a whole element of its spine, is the
position's default when it is `impl Fn`, so `impl Fn(a) -> r` becomes `(a -> r)`, and it
takes the contextual pointer marker when it is `fn`, so `fn(a, b) -> r` becomes
`fn (a -> b -> r)`. Anywhere else the default is the pointer, so `fn(a) -> r` becomes
`(a -> r)`. A named trait keeps its name, `impl FnMut (a -> r)`, and a trait object keeps
`dyn`, `dyn (a -> r)` or `dyn FnOnce (a -> r)`. A multi-argument function is curried in the
arrow and uncurried in the Rust, as signatures already are. The rewrite is syntactic and
nothing in it is manual; the gate is `Identical`.

`ARROW_TYPE` is the registry's entry and `arrow_rewrite` its run, a line at a time.
`arrowed_line` finds each Rust function type in a line, `rust_type_at` measures one (its
family, its arguments and its result, which runs to the next arrow or closing bracket of
the spine), and `in_spine` decides whether it is a whole element of a signature's spine,
including one written inside its own brackets, which the arrow then replaces. Outside a
spine the brackets go only when the arrow brings its own: `Box (dyn Fn() -> v)` keeps them, since `dyn (() -> v)` is not one
argument. A line inside a string or a `rust` block that spans lines (`verbatim_spans`, read
off the lexer's tokens) is Rust or text, and is left as it is.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub ARROW_TYPE : Rewrite = Rewrite
  name: "arrow_type"
  ticket: 525
  reads: Reads.Syntax
  gate: GateShape.Identical
  admits: &[]
  run: arrow_rewrite

arrow_rewrite : &Path -> &str -> Result Rewritten Refusal
arrow_rewrite _path text =
  verbatim = verbatim_spans text
  lines : Vec String = Vec.new!
  start = 0
  it = text.split '\n'
  loop
    Some line = it.next! else break
    inside = verbatim.iter!.any (span -> span.0 < start and start < span.1)
    | inside = lines.push line.to_string!
    | _      = lines.push (arrowed_line line)
    start += line.len! + 1
  Ok (Rewritten text: (lines.join "\n") renames: Vec.new! dropped: Vec.new! manual: Vec.new!)

verbatim_spans : &str -> Vec (usize, usize)
verbatim_spans text =
  | voltaic_lexer.lex text is Ok tokens =
    found = Vec.new!
    it = tokens.iter!
    loop
      Some token = it.next! else break
      text_kind = token.kind is voltaic_lexer.TokenKind.Str { .. } or voltaic_lexer.TokenKind.RawStr { .. } or voltaic_lexer.TokenKind.RustBlock _ or voltaic_lexer.TokenKind.MacroBody { .. }
      | text_kind and (text.get (token.span.0..token.span.1)).is_some_and (s -> s.contains '\n') = found.push token.span
    found
  | _                                   = Vec.new!

data Found
  start  usize
  end    usize
  family String
  args   (Vec String)
  ret    String

FAMILIES : [&str; 7] = ["impl FnOnce(", "impl FnMut(", "impl Fn(", "dyn FnOnce(", "dyn FnMut(", "dyn Fn(", "fn("]

arrowed_line : &str -> String
arrowed_line line =
  | line.trim_start!.starts_with "--" = line.to_string!
  | _                                 =
    chars : Vec char = line.chars!.collect!
    signed = signature_like line
    out = String.new!
    i = 0
    loop
      | not (i < chars.len!) =
        break

      | chars[i] == '"'                              =
        close = string_end chars.as_slice! i
        out.extend chars[i..close].iter!
        i = close
        ()
      | rust_type_at chars.as_slice! i is Some found =
        whole   = signed and in_spine chars.as_slice! found.start found.end
        spined  = signed and found.start > 0 and found.end < chars.len! and in_spine chars.as_slice! (found.start - 1) (found.end + 1)
        bracket = out.ends_with '(' and chars.get found.end == Some (&')') and (spined or not signed)
        arrow   = arrow_of (&found) $ whole or bracket and signed
        wrapped = bracket and (spined or arrow.starts_with '(')
        | wrapped =
          _ = out.pop!
        out.push_str (&arrow)
        next =
          | wrapped = found.end + 1
          | _       = found.end
        i = next
        ()
      | _                                            =
        out.push chars[i]
        i += 1
    out

string_end : &[char] -> usize -> usize
string_end chars open = 'done
  i = open + 1
  loop
    | not (i < chars.len!) =
      break 'done chars.len!

    | chars[i] == '\\' =
      i += 2
      ()
    | _                =
      | chars[i] == '"' =
        break 'done i + 1
      i += 1

signature_like : &str -> bool
signature_like line =
  trimmed = line.trim_start!
  named   = (trimmed.strip_prefix "pub ").unwrap_or trimmed
  | named.find " : " is Some colon =
    head = &named[0..colon]
    not head.is_empty! and head.chars!.all (c -> c.is_alphanumeric! or c == '_') and head.chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_')
  | _                              = false

boundary : &[char] -> usize -> bool
boundary chars at = at == 0 or not (chars[at - 1].is_alphanumeric! or chars[at - 1] == '_')

rust_type_at : &[char] -> usize -> Option Found
rust_type_at chars at =
  | not boundary chars at = None
  | _                     =
    rest : String = chars[at..chars.len!].iter!.collect!
    family        = FAMILIES.iter!.find (f -> rest.starts_with (**f))
    open          = at + family.chars!.count! - 1
    close         = bracket_close chars open
    | close >= chars.len! = None
    | _                   =
      inside : String = chars[open + 1..close].iter!.collect!
      args            = top_level_split inside ','
      end             = close + 1
      ret             = String.from "()"
      after : String  = chars[end..chars.len!].iter!.collect!
      | after.starts_with " -> " =
        from = end + 4
        stop = result_end chars from
        written : String = chars[from..stop].iter!.collect!
        ret = written.trim!.to_string!
        end = stop
      Some (Found start: at end: end family: family[0..family.len! - 1].to_string! args: args ret: ret)

bracket_close : &[char] -> usize -> usize
bracket_close chars open = 'done
  depth : i32 = 0
  i           = open
  loop
    | not (i < chars.len!) =
      break 'done chars.len!

    | chars[i] == '(' =
      depth += 1
    | chars[i] == ')' =
      depth -= 1
      | depth == 0 =
        break 'done i
    | _               = ()
    i += 1

result_end : &[char] -> usize -> usize
result_end chars from = 'done
  depth : i32 = 0
  i           = from
  loop
    | not (i < chars.len!) =
      break 'done chars.len!
    c     = chars[i]
    arrow = c == '-' and chars.get (i + 1) == Some (&'>')
    | depth == 0 and (arrow or c == ')' or c == ']' or c == ',' or c == '=') =
      break 'done trimmed_end chars from i

    | depth == 0 and c == ' ' and chars.get (i + 1) == Some (&'w') and boundary chars (i + 1) =
      break 'done trimmed_end chars from i

    | c == '(' or c == '[' or c == '<'                                         =
      depth += 1
    | c == ')' or c == ']' or c == '>' and not (i > 0 and chars[i - 1] == '-') =
      depth -= 1
    | _                                                                        = ()
    i += 1

trimmed_end : &[char] -> usize -> usize -> usize
trimmed_end chars from at = 'done
  end = at
  loop
    | end <= from or chars[end - 1] != ' ' =
      break 'done end
    end -= 1

top_level_split : &str -> char -> Vec String
top_level_split text separator =
  out : Vec String = Vec.new!
  piece            = String.new!
  depth : i32      = 0
  it = text.chars!
  loop
    Some c = it.next! else break
    | c == separator and depth == 0 =
      out.push (piece.trim!.to_string!)
      piece = String.new!
      ()
    | _                             =
      | c == '(' or c == '[' or c == '<' =
        depth += 1
      | c == ')' or c == ']' or c == '>' =
        depth -= 1
      | _                                = ()
      piece.push c
  | not piece.trim!.is_empty! = out.push (piece.trim!.to_string!)
  out

in_spine : &[char] -> usize -> usize -> bool
in_spine chars start end =
  before : String = chars[0..start].iter!.collect!
  after : String  = chars[end..chars.len!].iter!.collect!
  opens           = before.trim_end!.ends_with " :" or before.trim_end!.ends_with "->"
  closes          = after.trim!.is_empty! or after.trim_start!.starts_with "->" or after.trim_start!.starts_with "where "
  opens and closes and depth_at chars start == 0

depth_at : &[char] -> usize -> i32
depth_at chars upto = 'done
  depth : i32 = 0
  i           = 0
  loop
    | not (i < upto) =
      break 'done depth
    c = chars[i]
    | c == '(' or c == '[' or c == '<'                                         =
      depth += 1
    | c == ')' or c == ']' or c == '>' and not (i > 0 and chars[i - 1] == '-') =
      depth -= 1
    | _                                                                        = ()
    i += 1

arrow_of : &Found -> bool -> String
arrow_of found whole =
  pieces : Vec String = found.args.clone!
  | pieces.is_empty! = pieces.push $ String.from "()"
  pieces.push found.ret.clone!
  body = pieces.join " -> "
  | found.family == "impl Fn" and whole = format "({body})"
  | found.family == "impl Fn"           = format "impl Fn ({body})"
  | found.family == "fn" and whole      = format "fn ({body})"
  | found.family == "fn"                = format "({body})"
  | found.family == "dyn Fn"            = format "dyn ({body})"
  | _                                   = format "{found.family} ({body})"
```
