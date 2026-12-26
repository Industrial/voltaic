# `given` becomes a bound clause

[#523](<../../../../docs/141 - Names, Records and Declarations.md#45-the-migrator-rewrite>)
retires the verbatim binder. Each entry of a signature's `given <…>` becomes one of three
spellings (doc 141 §4.1's table): a bound becomes a clause entry with the variable last,
`T: Into<String>` being `Into String t =>`; a lifetime bound goes in the signature's own
`where`, `'b: 'a`; and a bare lifetime, a bare type parameter and a `const N: usize` whose
name is in an array length are synthesized, so they are not written at all. The type
parameters are renamed to the lowercase variables synthesis reads.

The Rust differs only in where the bounds sit: `given` wrote them inline,
`fn f<T: Into<String>>`, and the clause writes a `where`. So the gate is `BoundsHoisted`,
which compares the two after moving every bound into the `where` clause
([doc 141 Q7](<../../../../docs/141 - Names, Records and Declarations.md#13-open-questions-each-with-a-recommendation>)).

**Manual**, refused by name: a body that names a type parameter (`U::from t`), which the
rename would not reach; a `const` parameter of another type or with no array length to
synthesize it from; and a bound whose type arguments hold another application. A `given` on
an `instance` is [`headers`](headers.vlt.md)'s.

`GIVEN` is the registry's entry and `given_rewrite` its run, a line at a time. `given_line`
rewrites one signature, `split_given` reads its list, `clause_entry` writes one bound, and
`body_names` looks for a parameter in the equations under the signature.

```voltaic
import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const GIVEN : Rewrite = Rewrite {
  name = "given",
  ticket = 523,
  reads = Reads::Syntax,
  gate = GateShape::BoundsHoisted,
  admits = &[],
  run = given_rewrite,
}

given_rewrite : &Path -> &str -> Result Rewritten Refusal
given_rewrite _path text =
  lines : Vec (&str) = (text.split '\n').collect ()
  mut out : Vec String = Vec::new ()
  mut at = 0
  loop
    | !(at < lines.len ()) =
      break
    out.push (given_line (lines.as_slice ()) at)?
    at += 1
  Ok (Rewritten {
    text = out.join "\n",
    renames = Vec::new (),
    dropped = Vec::new (),
  })

manual : usize -> String -> Refusal
manual at reason = Refusal {
  line = Some $ at + 1,
  reason = format! \-> "manual: {reason}",
}

given_line : &[&str] -> usize -> Result String Refusal
given_line lines at =
  line = lines[at]
  Some split = line.find " : given <" else return Ok $ line.to_string ()
  | line.trim_start ().starts_with "instance" || line.trim_start ().starts_with "--" =
    return Ok $ line.to_string ()
  open  = split + " : given ".len ()
  close = angle_close line open
  | close >= line.len () =
    return Err $ manual at $ String::from "this `given` list does not close on its line"
  head = &line[0..split]
  list = &line[open + 1..close]
  rest = line[close + 1..line.len ()].trim ()
  mut vars : Vec String = Vec::new ()
  mut clause : Vec String = Vec::new ()
  mut lifetimes : Vec String = Vec::new ()
  mut it = (split_given list).into_iter ()
  loop
    Some param = it.next () else break
    | param.starts_with '\'' =
      | param.contains ':' = lifetimes.push param
      continue

    | param.starts_with "const " =
      named = ((param["const ".len ()..param.len ()].split ':').next ().unwrap_or "").trim ().to_string ()
      | !param.ends_with "usize" || !rest.contains (&format! \-> "; {named}]") || !named.chars ().all (\c -> c.is_uppercase () || c.is_ascii_digit () || c == '_') =
        return Err $ manual at $ format! \-> "`{param}` has no array length to be synthesized from; keep it in a `rust` block"
      continue
    pair = param.split_once ':'
    name =
      | pair is Some (left, _) = left.trim ().to_string ()
      | _                      = param.trim ().to_string ()
    vars.push (name.clone ())
    | pair is Some (_, bounds) =
      mut each = bounds.split '+'
      loop
        Some bound = each.next () else break
        clause.push (clause_entry (bound.trim ()) (&name.to_lowercase ()) at)?
  | body_names lines at (vars.as_slice ()) is Some named =
    return Err $ manual at $ format! \-> "the body names the type parameter `{named}`, which the rename to a lowercase variable would not reach"
  mut spine = rest.to_string ()
  mut written : Vec String = Vec::new ()
  mut each = clause.iter ()
  loop
    Some entry = each.next () else break
    written.push (renamed entry $ vars.as_slice ())
  mut names = vars.iter ()
  loop
    Some name = names.next () else break
    spine := renamed_one (&spine) name $ &name.to_lowercase ()
  | !lifetimes.is_empty () && spine.contains " where " = spine := format! \-> "{spine}, {(lifetimes.join ", ")}"
  | !lifetimes.is_empty ()                             = spine := format! \-> "{spine} where {(lifetimes.join ", ")}"

  | written.is_empty () =
    return Ok $ format! \-> "{head} : {spine}"
  Ok $ format! \-> "{head} : {(written.join ", ")} => {spine}"

angle_close : &str -> usize -> usize
angle_close line open =
  chars : Vec char = line.chars ().collect ()
  mut depth : i32  = 0
  mut i            = open
  loop
    | !(i < chars.len ()) =
      return line.len ()
    c = chars[i]
    | c == '<'                                    =
      depth += 1
    | c == '>' && !(i > 0 && chars[i - 1] == '-') =
      depth -= 1
      | depth == 0 =
        return i
    | _                                           = ()
    i += 1

split_given : &str -> Vec String
split_given list =
  mut out : Vec String = Vec::new ()
  mut piece            = String::new ()
  mut depth : i32      = 0
  mut prev             = ' '
  mut it = list.chars ()
  loop
    Some c = it.next () else break
    | c == ',' && depth == 0 =
      out.push (piece.trim ().to_string ())
      piece := String::new ()
      prev := c
      continue

    | c == '<' || c == '(' || c == '['                =
      depth += 1
    | c == ')' || c == ']' || c == '>' && prev != '-' =
      depth -= 1
    | _                                               = ()
    piece.push c
    prev := c
  | !piece.trim ().is_empty () = out.push (piece.trim ().to_string ())
  out

clause_entry : &str -> &str -> usize -> Result String Refusal
clause_entry bound var at =
  | bound.starts_with "Fn(" || bound.starts_with "FnMut(" || bound.starts_with "FnOnce(" =
    Some open = bound.find '(' else return Ok $ format! \-> "{bound} {var}"
    family = &bound[0..open]
    close = paren_close bound open
    inside = &bound[open + 1..close]
    after = bound[close + 1..bound.len ()].trim ()
    result = (after.strip_prefix "->").map_or "()" (\r -> r.trim ())
    mut pieces : Vec String = split_given inside
    | pieces.is_empty () = pieces.push $ String::from "()"
    pieces.push (result.to_string ())
    return Ok $ format! \-> "{family} ({(pieces.join " -> ")}) {var}"
  Some open = bound.find '<' else return Ok $ format! \-> "{bound} {var}"
  name = &bound[0..open]
  inner = bound[open + 1..bound.len ()].trim_end_matches '>'
  mut args : Vec String = Vec::new ()
  mut it = (split_given inner).into_iter ()
  loop
    Some arg = it.next () else break
    | arg.contains '<'                     =
      return Err $ manual at $ format! \-> "`{bound}` has a type argument that is itself an application; write the entry by hand, bracketing it"
    | arg.contains ' ' || arg.contains '=' = args.push $ format! \-> "({arg})"
    | _                                    = args.push arg
  Ok $ format! \-> "{name} {(args.join " ")} {var}"

paren_close : &str -> usize -> usize
paren_close text open =
  chars : Vec char = text.chars ().collect ()
  mut depth : i32  = 0
  mut i            = open
  loop
    | !(i < chars.len ()) =
      return text.len ()

    | chars[i] == '(' =
      depth += 1
    | chars[i] == ')' =
      depth -= 1
      | depth == 0 =
        return i
    | _               = ()
    i += 1

renamed : &str -> &[String] -> String
renamed text vars =
  mut out = text.to_string ()
  mut it = vars.iter ()
  loop
    Some name = it.next () else break
    out := renamed_one (&out) name $ &name.to_lowercase ()
  out

renamed_one : &str -> &str -> &str -> String
renamed_one text from to =
  mut out    = String::new ()
  mut word   = String::new ()
  mut quoted = false
  mut it = text.chars ()
  loop
    Some c = it.next () else break
    | c.is_alphanumeric () || c == '_' =
      word.push c
      continue
    flush_into (&mut out) (&mut word) from to quoted
    quoted := c == '\''
    out.push c
  flush_into (&mut out) (&mut word) from to quoted
  out

flush_into : &mut String -> &mut String -> &str -> &str -> bool -> ()
flush_into out word from to quoted =
  | word.as_str () == from && !quoted = out.push_str to
  | _                                 = out.push_str (word.as_str ())
  word.clear ()
  ()

body_names : &[&str] -> usize -> &[String] -> Option String
body_names lines at vars =
  margin = lines[at].len () - lines[at].trim_start ().len ()
  mut i  = at + 1
  loop
    | !(i < lines.len ()) =
      return None
    line  = lines[i]
    named = ((lines[at].trim_start ().trim_start_matches "pub ").split ' ').next ().unwrap_or ""
    | !line.trim ().is_empty () && line.len () - line.trim_start ().len () <= margin && !line.trim_start ().starts_with named =
      return None
    mut it = vars.iter ()
    loop
      Some name = it.next () else break
      | renamed_one line name "__vlt_probe" != line =
        return Some $ name.clone ()
    i += 1
```
