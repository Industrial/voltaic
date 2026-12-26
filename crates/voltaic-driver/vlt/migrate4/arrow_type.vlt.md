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
including one written inside its own brackets, which the arrow then replaces.

```voltaic
import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const ARROW_TYPE : Rewrite = Rewrite {
  name = "arrow_type",
  ticket = 525,
  reads = Reads::Syntax,
  gate = GateShape::Identical,
  admits = &[],
  run = arrow_rewrite,
}

arrow_rewrite : &Path -> &str -> Result Rewritten Refusal
arrow_rewrite _path text =
  lines : Vec String = ((text.split '\n').map arrowed_line).collect ()
  Ok (Rewritten {
    text = lines.join "\n",
    renames = Vec::new (),
    dropped = Vec::new (),
  })

data Found
  start  usize
  end    usize
  family String
  args   (Vec String)
  ret    String

const FAMILIES : [&str; 7] = ["impl FnOnce(", "impl FnMut(", "impl Fn(", "dyn FnOnce(", "dyn FnMut(", "dyn Fn(", "fn("]

arrowed_line : &str -> String
arrowed_line line =
  | line.trim_start ().starts_with "--" =
    return line.to_string ()
  chars : Vec char = line.chars ().collect ()
  signed           = signature_like line
  mut out          = String::new ()
  mut i            = 0
  loop
    | !(i < chars.len ()) =
      break

    | chars[i] == '"'                                  =
      close = string_end (chars.as_slice ()) i
      out.extend (chars[i..close].iter ())
      i := close
      continue
    | rust_type_at (chars.as_slice ()) i is Some found =
      whole   = signed && in_spine (chars.as_slice ()) found.start found.end
      wrapped = out.ends_with '(' && chars.get found.end == Some (&')') && (in_spine (chars.as_slice ()) (found.start - 1) (found.end + 1) || !signed)
      | wrapped =
        _ = out.pop ()
      out.push_str (&arrow_of (&found) (whole || wrapped && signed))
      next =
        | wrapped = found.end + 1
        | _       = found.end
      i := next
      continue
    out.push chars[i]
    i += 1
  out

string_end : &[char] -> usize -> usize
string_end chars open =
  mut i = open + 1
  loop
    | !(i < chars.len ()) =
      return chars.len ()

    | chars[i] == '\\' =
      i += 2
      continue

    | chars[i] == '"' =
      return i + 1
    i += 1

signature_like : &str -> bool
signature_like line =
  trimmed = line.trim_start ()
  named   = (trimmed.strip_prefix "pub ").unwrap_or trimmed
  Some colon = named.find " : " else return false
  head = &named[0..colon]
  !head.is_empty () && head.chars ().all (\c -> c.is_alphanumeric () || c == '_') && head.chars ().next ().is_some_and (\c -> c.is_lowercase () || c == '_')

boundary : &[char] -> usize -> bool
boundary chars at = at == 0 || !(chars[at - 1].is_alphanumeric () || chars[at - 1] == '_')

rust_type_at : &[char] -> usize -> Option Found
rust_type_at chars at =
  | !boundary chars at =
    return None
  rest : String = chars[at..chars.len ()].iter ().collect ()
  family        = (FAMILIES.iter ().find (\f -> rest.starts_with (**f)))?
  open          = at + family.chars ().count () - 1
  close         = bracket_close chars open
  | close >= chars.len () =
    return None
  inside : String = chars[open + 1..close].iter ().collect ()
  args            = top_level_split (&inside) ','
  mut end         = close + 1
  mut ret         = String::from "()"
  after : String  = chars[end..chars.len ()].iter ().collect ()
  | after.starts_with " -> " =
    from             = end + 4
    stop             = result_end chars from
    written : String = chars[from..stop].iter ().collect ()
    ret := written.trim ().to_string ()
    end := stop
  Some (Found {
    start = at,
    end,
    family = family[0..family.len () - 1].to_string (),
    args,
    ret,
  })

bracket_close : &[char] -> usize -> usize
bracket_close chars open =
  mut depth : i32 = 0
  mut i           = open
  loop
    | !(i < chars.len ()) =
      return chars.len ()

    | chars[i] == '(' =
      depth += 1
    | chars[i] == ')' =
      depth -= 1
      | depth == 0 =
        return i
    | _               = ()
    i += 1

result_end : &[char] -> usize -> usize
result_end chars from =
  mut depth : i32 = 0
  mut i           = from
  loop
    | !(i < chars.len ()) =
      return chars.len ()
    c     = chars[i]
    arrow = c == '-' && chars.get (i + 1) == Some (&'>')
    | depth == 0 && (arrow || c == ')' || c == ']' || c == ',' || c == '=') =
      return trimmed_end chars from i

    | depth == 0 && c == ' ' && chars.get (i + 1) == Some (&'w') && boundary chars (i + 1) =
      return trimmed_end chars from i

    | c == '(' || c == '[' || c == '<'                                    =
      depth += 1
    | c == ')' || c == ']' || c == '>' && !(i > 0 && chars[i - 1] == '-') =
      depth -= 1
    | _                                                                   = ()
    i += 1

trimmed_end : &[char] -> usize -> usize -> usize
trimmed_end chars from at =
  mut end = at
  loop
    | end <= from || chars[end - 1] != ' ' =
      return end
    end -= 1

top_level_split : &str -> char -> Vec String
top_level_split text separator =
  mut out : Vec String = Vec::new ()
  mut piece            = String::new ()
  mut depth : i32      = 0
  mut it = text.chars ()
  loop
    Some c = it.next () else break
    | c == separator && depth == 0 =
      out.push (piece.trim ().to_string ())
      piece := String::new ()
      continue

    | c == '(' || c == '[' || c == '<' =
      depth += 1
    | c == ')' || c == ']' || c == '>' =
      depth -= 1
    | _                                = ()
    piece.push c
  | !piece.trim ().is_empty () = out.push (piece.trim ().to_string ())
  out

in_spine : &[char] -> usize -> usize -> bool
in_spine chars start end =
  before : String = chars[0..start].iter ().collect ()
  after : String  = chars[end..chars.len ()].iter ().collect ()
  opens           = before.trim_end ().ends_with " :" || before.trim_end ().ends_with "->"
  closes          = after.trim ().is_empty () || after.trim_start ().starts_with "->" || after.trim_start ().starts_with "where "
  opens && closes && depth_at chars start == 0

depth_at : &[char] -> usize -> i32
depth_at chars upto =
  mut depth : i32 = 0
  mut i           = 0
  loop
    | !(i < upto) =
      return depth
    c = chars[i]
    | c == '(' || c == '[' || c == '<'                                    =
      depth += 1
    | c == ')' || c == ']' || c == '>' && !(i > 0 && chars[i - 1] == '-') =
      depth -= 1
    | _                                                                   = ()
    i += 1

arrow_of : &Found -> bool -> String
arrow_of found whole =
  mut pieces : Vec String = found.args.clone ()
  | pieces.is_empty () = pieces.push $ String::from "()"
  pieces.push (found.ret.clone ())
  body = pieces.join " -> "
  | found.family == "impl Fn" && whole = format! \-> "({body})"
  | found.family == "impl Fn"          = format! \-> "impl Fn ({body})"
  | found.family == "fn" && whole      = format! \-> "fn ({body})"
  | found.family == "fn"               = format! \-> "({body})"
  | found.family == "dyn Fn"           = format! \-> "dyn ({body})"
  | _                                  = format! \-> "{found.family} ({body})"
```
