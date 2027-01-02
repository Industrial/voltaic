# `given` becomes a bound clause

[#523](<../../../../docs/141 - Names, Records and Declarations.md#45-the-migrator-rewrite>)
retires the verbatim binder. Each entry of a signature's `given <…>` becomes one of three
spellings (doc 141 §4.1's table): a bound becomes a clause entry with the variable last,
`T: Into<String>` being `Into String t =>`; a lifetime bound goes in the signature's own
`where`, `'b: 'a`, and so does one on a type parameter, `F: Send + 'static` being
`Send f =>` with `where f: 'static`, since a clause entry is a trait; and a bare lifetime,
a bare type parameter and a `const N: usize` whose
name is in an array length are synthesized, so they are not written at all. The type
parameters are renamed to the lowercase variables synthesis reads.

The Rust differs only in where the bounds sit: `given` wrote them inline,
`fn f<T: Into<String>>`, and the clause writes a `where`. So the gate is `BoundsHoisted`,
which compares the two after moving every bound into the `where` clause
([doc 141 Q7](<../../../../docs/141 - Names, Records and Declarations.md#13-open-questions-each-with-a-recommendation>)).
Synthesis also orders the parameters as the spine meets them, where `given` wrote its own
order: `given <B, F: FnOnce(A) -> Effect<B, E>> Self -> F -> Effect B E` synthesizes
`<F, B>`. Only a call that names the parameters, `f::<X, Y>`, can see that order, so the
gate forgives it for a private function no call in the file names that way
([`bounds_hoisted`](../hoisted.vlt.md)), and holds a published one to its order.

**Manual**, refused by name: a body that names a type parameter (`U::from t`), which the
rename would not reach; a `const` parameter of another type or with no array length to
synthesize it from; and a bound whose type arguments hold another application. A `given` on
an `instance` is [`headers`](headers.vlt.md)'s.

`GIVEN` is the registry's entry and `given_rewrite` its run, a line at a time. `given_line`
rewrites one signature, `split_given` reads its list, `clause_entry` writes one bound, and
`body_names` looks for a parameter in the equations under the signature. A line is a
signature only when what stands before its ` : given <` is a name (`named_head`): this
page's own `given_line` searches for the words in a string literal, and until #505 the
rewrite refused the page for it.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub GIVEN : Rewrite = Rewrite
  name: "given"
  ticket: 523
  reads: Reads.Syntax
  gate: GateShape.BoundsHoisted
  admits: &[]
  run: given_rewrite

given_rewrite : &Path -> &str -> Result Rewritten Refusal
given_rewrite _path text =
  lines : Vec (&str) = (text.split '\n').collect!
  out : Vec String = Vec.new!
  at = 0
  loop
    | not (at < lines.len!) =
      break
    out.push (given_line lines.as_slice! at)
    at += 1
  Ok (Rewritten text: (out.join "\n") renames: Vec.new! dropped: Vec.new! manual: Vec.new!)

manual : usize -> String -> Refusal
manual at reason = Refusal
  line: Some $ at + 1
  reason: format "manual: {reason}"

given_line : &[&str] -> usize -> Result String Refusal
given_line lines at = 'done
  line = lines[at]
  | line.find " : given <" is Some split and named_head (&line[0..split]) =
    | line.trim_start!.starts_with "instance" or line.trim_start!.starts_with "--" = Ok $ line.to_string!
    | _                                                                            =
      open  = split + " : given ".len!
      close = angle_close line open
      | close >= line.len! = Err $ manual at $ String.from "this `given` list does not close on its line"
      | _                  =
        head = &line[0..split]
        list = &line[open + 1..close]
        rest = line[close + 1..line.len!].trim!
        vars : Vec String = Vec.new!
        clause : Vec String = Vec.new!
        lifetimes : Vec String = Vec.new!
        it = (split_given list).into_iter!
        loop
          Some param = it.next! else break
          | param.starts_with '\''     =
            | param.contains ':' = lifetimes.push param
            ()
          | param.starts_with "const " =
            named = ((param["const ".len!..param.len!].split ':').next!.unwrap_or "").trim!.to_string!
            | not param.ends_with "usize" or not rest.contains (&format "; {named}]") or not named.chars!.all (c -> c.is_uppercase! or c.is_ascii_digit! or c == '_') =
              break 'done Err $ manual at $ format "`{param}` has no array length to be synthesized from; keep it in a `rust` block"
            ()
          | _                          =
            pair = param.split_once ':'
            name =
              | pair is Some (left, _) = left.trim!.to_string!
              | _                      = param.trim!.to_string!
            vars.push name.clone!
            | pair is Some (_, bounds) =
              each = bounds.split '+'
              loop
                Some bound = each.next! else break
                | bound.trim!.starts_with '\'' = lifetimes.push $ format "{(name.to_lowercase!)}: {(bound.trim!)}"
                | _                            = clause.push (clause_entry bound.trim! (&name.to_lowercase!) at)
        | body_names lines at vars.as_slice! is Some named = Err $ manual at $ format "the body names the type parameter `{named}`, which the rename to a lowercase variable would not reach"
        | _                                                =
          spine = rest.to_string!
          written : Vec String = Vec.new!
          each = clause.iter!
          loop
            Some entry = each.next! else break
            written.push (renamed entry $ vars.as_slice!)
          names = vars.iter!
          loop
            Some name = names.next! else break
            spine = renamed_one spine name $ &name.to_lowercase!
          | not lifetimes.is_empty! and spine.contains " where " =
            spine = format "{spine}, {(lifetimes.join ", ")}"
          | not lifetimes.is_empty!                              =
            spine = format "{spine} where {(lifetimes.join ", ")}"

          | written.is_empty! = Ok $ format "{head} : {spine}"
          | _                 = Ok $ format "{head} : {(written.join ", ")} => {spine}"
  | _                                                                     = Ok $ line.to_string!

named_head : &str -> bool
named_head head =
  bare = head.trim!
  name = ((bare.strip_prefix "pub(crate) ").or_else (-> bare.strip_prefix "pub ")).unwrap_or bare
  not name.is_empty! and (name.chars!.all (c -> c.is_alphanumeric! or c == '_' or c == '.') or name.starts_with '(' and name.ends_with ')')

angle_close : &str -> usize -> usize
angle_close line open = 'done
  chars : Vec char = line.chars!.collect!
  depth : i32 = 0
  i = open
  loop
    | not (i < chars.len!) =
      break 'done line.len!
    c = chars[i]
    | c == '<'                                         =
      depth += 1
    | c == '>' and not (i > 0 and chars[i - 1] == '-') =
      depth -= 1
      | depth == 0 =
        break 'done i
    | _                                                = ()
    i += 1

split_given : &str -> Vec String
split_given list =
  out : Vec String = Vec.new!
  piece            = String.new!
  depth : i32      = 0
  prev             = ' '
  it = list.chars!
  loop
    Some c = it.next! else break
    | c == ',' and depth == 0 =
      out.push (piece.trim!.to_string!)
      piece = String.new!
      prev  = c
      ()
    | _                       =
      | c == '<' or c == '(' or c == '['                 =
        depth += 1
      | c == ')' or c == ']' or c == '>' and prev != '-' =
        depth -= 1
      | _                                                = ()
      piece.push c
      prev = c
  | not piece.trim!.is_empty! = out.push (piece.trim!.to_string!)
  out

clause_entry : &str -> &str -> usize -> Result String Refusal
clause_entry bound var at = 'done
  | bound.starts_with "Fn(" or bound.starts_with "FnMut(" or bound.starts_with "FnOnce(" =
    | bound.find '(' is Some open =
      family = &bound[0..open]
      close = paren_close bound open
      inside = &bound[open + 1..close]
      after = bound[close + 1..bound.len!].trim!
      result = (after.strip_prefix "->").map_or "()" (r -> r.trim!)
      pieces : Vec String = split_given inside
      | pieces.is_empty! = pieces.push $ String.from "()"
      pieces.push result.to_string!
      Ok $ format "{family} ({(pieces.join " -> ")}) {var}"
    | _                           = Ok $ format "{bound} {var}"
  | _                                                                                    =
    | bound.find '<' is Some open =
      name = &bound[0..open]
      inner = bound[open + 1..bound.len!].trim_end_matches '>'
      args : Vec String = Vec.new!
      it = (split_given inner).into_iter!
      loop
        Some arg = it.next! else break
        | arg.contains '<'                     =
          break 'done Err $ manual at $ format "`{bound}` has a type argument that is itself an application; write the entry by hand, bracketing it"
        | arg.contains ' ' or arg.contains '=' = args.push $ format "({arg})"
        | _                                    = args.push arg
      Ok $ format "{name} {(args.join " ")} {var}"
    | _                           = Ok $ format "{bound} {var}"

paren_close : &str -> usize -> usize
paren_close text open = 'done
  chars : Vec char = text.chars!.collect!
  depth : i32 = 0
  i = open
  loop
    | not (i < chars.len!) =
      break 'done text.len!

    | chars[i] == '(' =
      depth += 1
    | chars[i] == ')' =
      depth -= 1
      | depth == 0 =
        break 'done i
    | _               = ()
    i += 1

renamed : &str -> &[String] -> String
renamed text vars =
  out = text.to_string!
  it = vars.iter!
  loop
    Some name = it.next! else break
    out = renamed_one out name $ &name.to_lowercase!
  out

renamed_one : &str -> &str -> &str -> String
renamed_one text from to =
  out    = String.new!
  word   = String.new!
  quoted = false
  it = text.chars!
  loop
    Some c = it.next! else break
    | c.is_alphanumeric! or c == '_' =
      word.push c
      ()
    | _                              =
      flush_into out (&mut word) from to quoted
      quoted = c == '\''
      out.push c
  flush_into out (&mut word) from to quoted
  out

flush_into : &mut String -> &mut String -> &str -> &str -> bool -> ()
flush_into out word from to quoted =
  | word.as_str! == from and not quoted = out.push_str to
  | _                                   = out.push_str word.as_str!
  word.clear!

body_names : &[&str] -> usize -> &[String] -> Option String
body_names lines at vars = 'done
  margin = lines[at].len! - lines[at].trim_start!.len!
  i      = at + 1
  loop
    | not (i < lines.len!) =
      break 'done None
    line  = lines[i]
    named = ((lines[at].trim_start!.trim_start_matches "pub ").split ' ').next!.unwrap_or ""
    | not line.trim!.is_empty! and line.len! - line.trim_start!.len! <= margin and not line.trim_start!.starts_with named =
      break 'done None
    it = vars.iter!
    loop
      Some name = it.next! else break
      | renamed_one line name "__vlt_probe" != line =
        break 'done Some $ name.clone!
    i += 1
```
