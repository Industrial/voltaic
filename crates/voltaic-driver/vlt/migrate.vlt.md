# The migration gate

`voltaic migrate` rewrites source text, and a rewrite is accepted only if the program
still means the same. The test is the generated Rust: the file before and the file
after must build to the same text. [doc 101, The Generation Migrator](<../../../docs/101 - 103 - The Generation Migrator.md>) is the design.

`transpile` builds one source to Rust for the comparison. It accepts the retired
receiver spelling and ignores the refusal for a retired `instance` header, since the
file before the migration is expected to have both. `transpile_admitting` also ignores
the refusals whose codes it is given: a rewrite that exists to remove a shape the
compiler now refuses reads its original side so, since that side is expected to have the
shape, and a rule that only refuses adds nothing to the Rust it would have built. Admitting
`VLT1003`, the 3.x shadow, reads the side with every `=` binding as 3.x read it
([`scope`](scope.vlt.md)'s `ShadowReading`), which is the Rust a rewrite that renames
shadows before [#511](<../../../docs/140 - 141 - What Is Implicit.md#53-both-spellings-phase>)
must keep.

```voltaic
@!voltaic::propagate

import std::path::Path

import crate::check::diagnose

pub transpile : &Path -> &str -> Result String (Vec Diagnostic)
transpile path text = transpile_admitting (&[]) path text

pub transpile_admitting : &[voltaic_diag::Code] -> &Path -> &str -> Result String (Vec Diagnostic)
transpile_admitting admitted path text =
  _reading =
    | admitted.contains (&voltaic_diag::Code::ShadowedBinding) = Some $ crate::scope::ShadowReading::enter ()
    | _                                                        = None
  mut program = (voltaic_parser::parse_source_accepting_self text).map_err (\failure -> diagnose path text (&failure))
  analysis = crate::annotate::analyse_at (&mut program) path
  mut open : Vec crate::annotate::Unresolved = Vec::new ()
  mut it = analysis.open.iter ()
  loop
    Some one = it.next () else break
    retired = one.name == crate::annotate::RETIRED_HEADER && one.code == voltaic_diag::Code::RetiredSpelling
    | !retired && !admitted.contains (&one.code) = open.push (one.clone ())
  | !open.is_empty () =
    return Err $ crate::annotate::refusals path text (open.as_slice ())
  shown   = path.display ().to_string ()
  scope   = voltaic_emit::MethodScope::enter $ voltaic_emit::MethodTable::from_spans $ analysis.methods.as_slice ()
  emitted = voltaic_emit::emit_with_map (&program) text (&shown)
  drop scope
  Ok emitted.0
```

A `Gate` is the verdict: identical, different at a line, one side does not compile, or a
claim a rewrite made about its own change refused.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Side
  = Original
  | Migrated

@derive Debug Clone
pub data Gate
  = Identical
  | Differs
    line usize
    was  String
    now  String
  | Unreadable
    side     Side
    problems (Vec Diagnostic)
  | Refused
    reason String

  pub passed : bool
  passed =
    | it is Gate::Identical = true
    | _                       = false

  pub original_unreadable : bool
  original_unreadable =
    | it is Gate::Unreadable { side, .. } = *side == Side::Original
    | _                                     = false

  pub explain : String
  explain =
    | it is Gate::Identical                     = "the generated Rust is byte-identical".to_string ()
    | it is Gate::Differs { line, was, now }    = format! \-> "the generated Rust differs at line {line}:\n  was: {was}\n  now: {now}"
    | it is Gate::Unreadable { side, problems } =
      which =
        | side is Side::Original = "the original"
        | side is Side::Migrated = "the migrated source"
      shown = voltaic_diag::render (problems.as_slice ()) true
      format! \-> "{which} does not compile: {(.len problems)} diagnostics\n{shown}"
    | it is Gate::Refused { reason }            = reason.clone ()
```

`gate` builds both sides and compares. `gate_recorded` compares against Rust recorded
earlier. The `_with` variants take `strict`; without it the comparison is of
`normalised` text.

```voltaic
pub gate : &Path -> &str -> &str -> Gate
gate path original migrated = gate_with true path original migrated

pub gate_with : bool -> &Path -> &str -> &str -> Gate
gate_with strict path original migrated =
  | transpile path original is Err problems = Gate::Unreadable {
    side = Side::Original,
    problems,
  }
  | transpile path original is Ok before    =
    | transpile path migrated is Err problems = Gate::Unreadable {
      side = Side::Migrated,
      problems,
    }
    | transpile path migrated is Ok after     = compare_with strict (&before) $ &after

pub gate_recorded : &Path -> &str -> &str -> Gate
gate_recorded path recorded migrated = gate_recorded_with true path recorded migrated

pub gate_recorded_with : bool -> &Path -> &str -> &str -> Gate
gate_recorded_with strict path recorded migrated =
  | transpile path migrated is Err problems = Gate::Unreadable {
    side = Side::Migrated,
    problems,
  }
  | transpile path migrated is Ok after     = compare_with strict recorded (&recorded_view recorded (&after))

recorded_view : &str -> &str -> String
recorded_view recorded after =
  mut out : Vec String = Vec::new ()
  mut it = after.lines ()
  loop
    Some line = it.next () else break
    | line.trim_start ().starts_with "const fn " && !recorded.contains line = out.push (line.replacen "const fn " "fn " 1)
    | _                                                                     = out.push (line.to_string ())
  mut text = out.join "\n"
  | after.ends_with '\n' = text.push '\n'
  text
```

Recorded Rust is an older compiler's, and `recorded_view` forgives the one thing a newer
compiler adds that no program can observe at run time: #521's inferred `const` on a
private `fn` ([doc 140 §10.3](<../../../docs/140 - 141 - What Is Implicit.md#103-both-spellings-phase>)).
A `const fn` called outside a const context runs exactly as the `fn` it was, so a migrated
file whose only difference from its recorded Rust is that word still means what it meant.
A `const fn` line the recorded Rust already has is left alone, and nothing else is
forgiven; the gates that compare two texts from the same compiler are untouched.

`compare_with` compares two Rust texts and reports the first line that differs.

```voltaic
pub compare_with : bool -> &str -> &str -> Gate
compare_with strict before after =
  | !strict && normalised before == normalised after           = Gate::Identical
  | !strict && surviving_difference before after is Some found = Gate::Differs {
    line = found.0,
    was = found.1,
    now = found.2,
  }
  | _                                                          = compare before after

kept_lines : &str -> Vec (usize, String)
kept_lines text =
  numbered : Vec (usize, &str) = (text.lines ().enumerate ().map (\pair -> (pair.0 + 1, pair.1))).collect ()
  kept = numbered.into_iter ().filter (\pair -> !pair.1.trim ().starts_with "use " && !(normalised pair.1).trim ().is_empty ())
  (kept.map (\pair -> (pair.0, pair.1.to_string ()))).collect ()

surviving_difference : &str -> &str -> Option (usize, String, String)
surviving_difference before after =
  mine   = kept_lines before
  theirs = kept_lines after
  mut i  = 0
  loop
    | !(i < mine.len () || i < theirs.len ()) =
      break
    left  = (mine.get i).cloned ().unwrap_or (0, String::new ())
    right = (theirs.get i).cloned ().unwrap_or (0, String::new ())
    | normalised (&left.1) != normalised (&right.1) =
      line = left.0.max right.0
      return Some (line, left.1, right.1)
    i += 1
  None
```

`normalised` removes the differences a migration is allowed to make to the Rust:
layout, redundant parentheses, and the order of `use` items.

```voltaic
pub normalised : &str -> String
normalised text =
  mut uses : Vec String = Vec::new ()
  mut rest : Vec char   = Vec::new ()
  mut stack : Vec usize = Vec::new ()
  mut quoted            = false
  mut escaped           = false
  mut lines = text.lines ()
  loop
    Some line = lines.next () else break
    trimmed = line.trim ()
    | !quoted && trimmed.starts_with "use " && trimmed.ends_with ';' =
      flat = (trimmed.trim_start_matches "use ").trim_end_matches ';'
      squeezed : String = (flat.chars ().filter (\c -> !c.is_whitespace ())).collect ()
      uses.extend $ use_paths $ &squeezed
      continue
    mut chars = trimmed.chars ()
    loop
      Some c = chars.next () else break
      prior = rest.last ().copied ().unwrap_or ' '
      | quoted                                                 =
        rest.push c
        quoted := escaped || c != '"'
        escaped := !escaped && c == '\\'
        continue
      | c == '"' && prior != '\'' && prior != '\\'             =
        quoted := true
        rest.push c
        continue
      | c.is_whitespace () || c == '{' || c == '}' || c == ',' =
        continue
      | c == '('                                               =
        stack.push (rest.len ())
        rest.push c
      | c == ')'                                               = close_paren (&mut rest) $ &mut stack
      | c == '|' && ends_in_move (rest.as_slice ())            =
        rest.truncate (rest.len () - 4)
        rest.push c
      | _                                                      = rest.push c
  uses.sort ()
  uses.dedup ()
  head          = uses.join "\n"
  body : String = rest.into_iter ().collect ()
  format! \-> "{head}\n{body}"

ends_in_move : &[char] -> bool
ends_in_move rest =
  n = rest.len ()
  | n < 4 || rest[n - 4..n] != ['m', 'o', 'v', 'e'] =
    return false
  n == 4 || !(rest[n - 5].is_alphanumeric () || rest[n - 5] == '_')

close_paren : &mut Vec char -> &mut Vec usize -> ()
close_paren rest stack =
  Some open = stack.pop () else return rest.push ')'
  wraps = (rest.iter ().skip (open + 1)).any (\c -> "+-*/%&|<>=!^?:".contains (*c))
  | wraps = rest.push ')'
  | _     = rest.remove open
  ()

use_paths : &str -> Vec String
use_paths text =
  Some open = text.find '{' else return [text.to_string ()].to_vec ()
  split = text.split_at open
  prefix = split.0
  inner : String = ((split.1.chars ().skip 1).take (split.1.len () - 2)).collect ()
  mut out : Vec String = Vec::new ()
  mut parts = (split_top $ &inner).into_iter ()
  loop
    Some part = parts.next () else break
    mut leaves = (use_paths $ &part).into_iter ()
    loop
      Some leaf = leaves.next () else break
      out.push $ format! \-> "{prefix}{leaf}"
  out

split_top : &str -> Vec String
split_top text =
  mut parts : Vec String = Vec::new ()
  mut current = String::new ()
  mut depth = 0
  mut chars = text.chars ()
  loop
    Some c = chars.next () else break
    | c == ',' && depth == 0 =
      parts.push (current.clone ())
      current := String::new ()
      continue
    | c == '{'               =
      depth += 1
    | c == '}'               =
      depth -= 1
    current.push c
  | !current.is_empty () = parts.push current
  parts
```

`compare` and `first_difference` are the strict comparison.

```voltaic
pub compare : &str -> &str -> Gate
compare before after =
  | first_difference before after is Some found = Gate::Differs {
    line = found.0,
    was = found.1,
    now = found.2,
  }
  | first_difference before after is None       = Gate::Identical

pub first_difference : &str -> &str -> Option (usize, String, String)
first_difference before after =
  mine : Vec (&str) = before.lines ().collect ()
  theirs : Vec (&str) = after.lines ().collect ()
  mut i = 0
  loop
    | !(i < mine.len () || i < theirs.len ()) =
      break
    left  = (mine.get i).copied ().unwrap_or ""
    right = (theirs.get i).copied ().unwrap_or ""
    | left != right =
      return Some (i + 1, left.to_string (), right.to_string ())
    i += 1
  None
```

`alpha_identical` is the gate a renaming rewrite declares, `AlphaIdentical` in
[doc 142 §2.3](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#23-gate-shapes>): the
Rust after must equal the Rust before with the rewrite's own rename map applied to it
([doc 140 §3.4](<../../../docs/140 - 141 - What Is Implicit.md#34-the-migrator>)). Both
texts are read as tokens, each an identifier run or one other character, so a hole in a
string literal is renamed with its binder. Every position where the two differ must hold a
pair the map declares. The map must be sound before it is used: each entry one identifier
to another, one to one, and no new name already present in the Rust before, since a name
that was already there could capture a use. A use the rewrite forgot to rename is caught
by `missed_use`: from each renamed position to the end of the brace block it sits in, every
use of the old name must be renamed too, unless the name is bound again there (after `let`,
`mut`, `ref`, `for` or `|`, or before a single `:` or an `@`) or reached through a `.` or a
path. A renamed `let` binder is in scope only after its statement, so `initialised` starts
that search past the `;` that ends it: in `let total_inner = total + n;` the `total` read is
the outer one, which #511's inner-shadow rename keeps
([doc 140 §5.4](<../../../docs/140 - 141 - What Is Implicit.md#54-the-migrator>)).
That is a reading of the Rust's blocks rather than its scopes, and it errs towards
refusing; a use that now lowers to something else changes the tokens and is refused anyway,
and rustc checks the rest.

Only the Rust's code is searched for the new name: a comment or a string literal that
spells it cannot capture a use, so `code_tokens` leaves out every token inside a comment,
a string, a raw string or a character literal before the search. A record shorthand reads
the local of its field's name, so a rename turns `S { x }` into `S { x: x_local }`;
`shorthand_spelled` writes each such shorthand of the Rust before in the long form, guided
by the Rust after. The alignment itself is over `significant` tokens, which drops the
whitespace between code tokens and a comma before a closing brace or bracket, both of
which follow the line width, and keeps each token's line for the report and whether it is code, quoted
or a comment, so a statement
the emitter wraps differently once a name grows is still the same program. The search for
a missed use reads code, and a string only where a hole names a local (`{x}`): an old name
in a comment, or in a message's words, is not a use.

`alpha_renamed` is the same comparison without the search for a missed use, for a text that
is not Rust and has no blocks to search, which is what a sidecar is.

`gate_alpha` builds both sides with the in-tree compiler and compares them so, and
`transpiled` is the building it shares with the other gates that read both sides.
`transpiled_admitting` reads the original side with the refusals of the codes it is given
ignored, as `transpile_admitting` does.

```voltaic
pub gate_alpha : &[(String, String)] -> &Path -> &str -> &str -> Gate
gate_alpha renames path original migrated =
  | transpiled path original migrated is Ok pair     = alpha_identical renames (&pair.0) $ &pair.1
  | transpiled path original migrated is Err verdict = verdict

pub transpiled : &Path -> &str -> &str -> Result (String, String) Gate
transpiled path original migrated = transpiled_admitting (&[]) path original migrated

pub transpiled_admitting : &[voltaic_diag::Code] -> &Path -> &str -> &str -> Result (String, String) Gate
transpiled_admitting admitted path original migrated =
  | transpile_admitting admitted path original is Err problems = Err (Gate::Unreadable {
    side = Side::Original,
    problems,
  })
  | transpile_admitting admitted path original is Ok before    =
    | transpile path migrated is Err problems = Err (Gate::Unreadable {
      side = Side::Migrated,
      problems,
    })
    | transpile path migrated is Ok after     = Ok (before, after)

const CODE : u8 = 0
const QUOTED : u8 = 1
const COMMENT : u8 = 2

pub alpha_identical : &[(String, String)] -> &str -> &str -> Gate
alpha_identical renames before after =
  was  = rust_tokens before
  now  = rust_tokens after
  code = code_tokens $ was.as_slice ()
  Some reason = unsound_renames renames $ code.as_slice () else return spelled_aligned true renames before after (was.as_slice ()) $ now.as_slice ()
  Gate::Refused {
    reason,
  }

pub alpha_renamed : &[(String, String)] -> &str -> &str -> Gate
alpha_renamed renames before after =
  was  = rust_tokens before
  now  = rust_tokens after
  code = code_tokens $ was.as_slice ()
  Some reason = unsound_renames renames $ code.as_slice () else return spelled_aligned false renames before after (was.as_slice ()) $ now.as_slice ()
  Gate::Refused {
    reason,
  }

spelled_aligned : bool -> &[(String, String)] -> &str -> &str -> &[&str] -> &[&str] -> Gate
spelled_aligned searching renames before after was now =
  now_kept = significant now
  was_read = significant was
  was_kept = shorthand_spelled renames (was_read.as_slice ()) $ now_kept.as_slice ()
  aligned_tokens searching renames before after (was_kept.as_slice ()) $ now_kept.as_slice ()

significant : &[&'a str] -> Vec (&'a str, usize, u8)
significant tokens =
  mut out : Vec (&str, usize, u8) = Vec::new ()
  mut line = 1
  mut k = 0
  loop
    | k >= tokens.len () =
      break
    end = (literal_end tokens k).unwrap_or (k + 1)
    kind =
      | end == k + 1     = CODE
      | tokens[k] == "/" = COMMENT
      | _                = QUOTED
    mut at = k
    loop
      | at >= end =
        break
      token    = tokens[at]
      dangling = kind == CODE && token == "," && (tokens.get $ following tokens at).is_some_and (\next -> *next == "}}" || *next == "]")
      | !dangling && (kind != CODE || !token.trim ().is_empty ()) = out.push (token, line, kind)
      | token == "\n"                                             = line += 1
      at += 1
    k := end
  out

shorthand_spelled : &[(String, String)] -> &[(&str, usize, u8)] -> &[(&str, usize, u8)] -> Vec (String, usize, u8)
shorthand_spelled renames was now =
  words : Vec (&str) = (was.iter ().map (\kept -> kept.0)).collect ()
  later : Vec (&str) = (now.iter ().map (\kept -> kept.0)).collect ()
  mut out : Vec (String, usize, u8) = Vec::new ()
  mut i = 0
  mut j = 0
  loop
    | i >= words.len () =
      break
    line = was[i].1
    kind = was[i].2
    | j < later.len () && kind == CODE && words[i] == later[j] && punned renames (words.as_slice ()) (later.as_slice ()) i j is Some end =
      out.push (words[i].to_string (), line, kind)
      out.extend (later[j + 1..end - 1].iter ().map (\token -> (token.to_string (), line, kind)))
      out.push (words[i].to_string (), line, kind)
      i += 1
      j := end
      continue
    out.push (words[i].to_string (), line, kind)
    i += 1
    j += 1
  out

punned : &[(String, String)] -> &[&str] -> &[&str] -> usize -> usize -> Option usize
punned renames was now i j =
  pair    = (renames.iter ().find (\pair -> pair.0 == was[i]))?
  opens   = word_before was i
  closes  = (was.get $ following was i).copied ().unwrap_or ""
  outside = !(opens == "{{" || opens == ",") || !(closes == "," || closes == "}}")
  | outside || (now.get $ j + 1).copied () != Some ":" || (now.get $ j + 2).copied () == Some ":" =
    return None
  at = following now $ j + 1
  | (now.get at).copied () != Some (pair.1.as_str ()) =
    return None
  Some $ at + 1

pub(crate) code_tokens : &[&'a str] -> Vec (&'a str)
code_tokens tokens =
  mut out : Vec (&str) = Vec::new ()
  mut k = 0
  loop
    | k >= tokens.len ()               =
      break
    | literal_end tokens k is Some end =
      k := end
      continue
    out.push tokens[k]
    k += 1
  out

literal_end : &[&str] -> usize -> Option usize
literal_end tokens k =
  token = tokens[k]
  next  = (tokens.get $ k + 1).copied ().unwrap_or ""
  | token == "/" && next == "/"   = Some $ line_end tokens k
  | token == "/" && next == "*"   = Some $ block_end tokens $ k + 2
  | token == "\""                 = Some $ string_end tokens $ k + 1
  | token == "b" && next == "\""  = Some $ string_end tokens $ k + 2
  | token == "r" || token == "br" = raw_end tokens k
  | token == "'"                  = char_end tokens k
  | _                             = None

line_end : &[&str] -> usize -> usize
line_end tokens from =
  mut k = from
  loop
    | k >= tokens.len () || tokens[k] == "\n" =
      return k
    k += 1

block_end : &[&str] -> usize -> usize
block_end tokens from =
  mut k = from
  loop
    | k + 1 >= tokens.len ()                   =
      return tokens.len ()
    | tokens[k] == "*" && tokens[k + 1] == "/" =
      return k + 2
    k += 1

string_end : &[&str] -> usize -> usize
string_end tokens from =
  mut k = from
  loop
    | k >= tokens.len () =
      return k
    | tokens[k] == "\\"  =
      k += 2
      continue
    | tokens[k] == "\""  =
      return k + 1
    k += 1

raw_end : &[&str] -> usize -> Option usize
raw_end tokens at =
  mut k = at + 1
  mut hashes : usize = 0
  loop
    | !(k < tokens.len () && tokens[k] == "#") =
      break
    hashes += 1
    k += 1
  | k >= tokens.len () || tokens[k] != "\"" =
    return None
  k += 1
  loop
    | k >= tokens.len ()                                   =
      return Some k
    | tokens[k] == "\"" && hashes_at tokens (k + 1) hashes =
      return Some $ k + 1 + hashes
    k += 1

hashes_at : &[&str] -> usize -> usize -> bool
hashes_at tokens from hashes = (0..hashes).all (\n -> (tokens.get $ from + n).is_some_and (\token -> *token == "#"))

char_end : &[&str] -> usize -> Option usize
char_end tokens at =
  first = (tokens.get $ at + 1)?
  | *first == "\\"                                                                              =
    mut k = at + 3
    loop
      | k >= tokens.len () || tokens[k] == "\n" =
        return None
      | tokens[k] == "'"                        =
        return Some $ k + 1
      k += 1
  | first.chars ().count () == 1 && (tokens.get $ at + 2).is_some_and (\token -> *token == "'") =
    return Some $ at + 3
  None

unsound_renames : &[(String, String)] -> &[&str] -> Option String
unsound_renames renames was =
  mut it = renames.iter ()
  loop
    Some pair = it.next () else break
    old_name   = pair.0.as_str ()
    fresh_name = pair.1.as_str ()
    | !is_identifier old_name || !is_identifier fresh_name || old_name == fresh_name =
      return Some $ format! \-> "the rename of `{old_name}` to `{fresh_name}` is not one identifier to another"

    | was.contains (&fresh_name) =
      return Some $ format! \-> "the rename of `{old_name}` to `{fresh_name}` could capture a use: `{fresh_name}` already appears in the Rust before it"

    | (renames.iter ().filter (\other -> other.0 == pair.0 || other.1 == pair.1)).count () > 1 =
      return Some $ format! \-> "the rename map is not one to one at `{old_name}` to `{fresh_name}`"
  None

is_identifier : &str -> bool
is_identifier text =
  Some first = text.chars ().next () else return false
  (first.is_alphabetic () || first == '_') && text.chars ().all (\c -> c.is_alphanumeric () || c == '_')

aligned_tokens : bool -> &[(String, String)] -> &str -> &str -> &[(String, usize, u8)] -> &[(&str, usize, u8)] -> Gate
aligned_tokens searching renames before after was_kept now_kept =
  was : Vec (&str) = (was_kept.iter ().map (\kept -> kept.0.as_str ())).collect ()
  now : Vec (&str) = (now_kept.iter ().map (\kept -> kept.0)).collect ()
  was_lines : Vec usize = (was_kept.iter ().map (\kept -> kept.1)).collect ()
  now_lines : Vec usize = (now_kept.iter ().map (\kept -> kept.1)).collect ()
  kinds : Vec u8 = (was_kept.iter ().map (\kept -> kept.2)).collect ()
  mut i = 0
  loop
    | !(i < was.len () || i < now.len ()) =
      break
    left  = (was.get i).copied ().unwrap_or ""
    right = (now.get i).copied ().unwrap_or ""
    | left != right && !renames.iter ().any (\pair -> pair.0 == left && pair.1 == right) =
      return token_difference before after (line_at (was_lines.as_slice ()) i) $ line_at (now_lines.as_slice ()) i
    i += 1
  | !searching =
    return Gate::Identical
  Some at = missed_use renames (was.as_slice ()) (now.as_slice ()) $ kinds.as_slice () else return Gate::Identical
  token_difference before after (line_at (was_lines.as_slice ()) at) $ line_at (now_lines.as_slice ()) at

missed_use : &[(String, String)] -> &[&str] -> &[&str] -> &[u8] -> Option usize
missed_use renames was now kinds =
  mut i = 0
  loop
    | !(i < was.len () && i < now.len ()) =
      return None
    renamed = was[i] != now[i] && renames.iter ().any (\pair -> pair.0 == was[i] && pair.1 == now[i])
    | renamed && unrenamed_after was now kinds i is Some at =
      return Some at
    i += 1

unrenamed_after : &[&str] -> &[&str] -> &[u8] -> usize -> Option usize
unrenamed_after was now kinds from =
  old_name  = was[from]
  mut depth = 0
  mut k     = initialised was kinds from
  loop
    | !(k < was.len () && k < now.len ()) =
      return None
    token = was[k]
    code  = (kinds.get k).copied ().unwrap_or CODE == CODE
    | code && token == "{{"                                                                             =
      depth += 1
    | code && token == "}}" && depth == 0                                                               =
      return None
    | code && token == "}}"                                                                             =
      depth -= 1
    | token == old_name && now[k] == old_name && visible was kinds k && !qualified was k && binds was k =
      return None
    | token == old_name && now[k] == old_name && visible was kinds k && !qualified was k                =
      return Some k
    | _                                                                                                 = ()
    k += 1

initialised : &[&str] -> &[u8] -> usize -> usize
initialised was kinds from =
  binder = from >= 1 && was[from - 1] == "let" || from >= 2 && was[from - 1] == "mut" && was[from - 2] == "let"
  | !binder =
    return from + 1
  mut depth : i64 = 0
  mut k           = from + 1
  loop
    | k >= was.len () =
      return k
    token = was[k]
    code  = (kinds.get k).copied ().unwrap_or CODE == CODE
    | code && (token == "(" || token == "[" || token == "{{") =
      depth += 1
    | code && (token == ")" || token == "]" || token == "}}") =
      depth -= 1
    | code && token == ";" && depth == 0                      =
      return k + 1
    | code && depth < 0                                       =
      return from + 1
    | _                                                       = ()
    k += 1

visible : &[&str] -> &[u8] -> usize -> bool
visible tokens kinds at =
  kind = (kinds.get at).copied ().unwrap_or CODE
  | kind == CODE    = true
  | kind == COMMENT = false
  | _               = at >= 1 && tokens[at - 1] == "{{" && !(at >= 2 && tokens[at - 2] == "{{")

qualified : &[&str] -> usize -> bool
qualified tokens at =
  before = word_before tokens at
  before == "." || before == ":" || before == "'"

binds : &[&str] -> usize -> bool
binds tokens at =
  before = word_before tokens at
  | before == "let" || before == "mut" || before == "ref" || before == "for" || before == "|" =
    return true
  next  = following tokens at
  after = following tokens next
  next < tokens.len () && (tokens[next] == "@" || tokens[next] == ":" && !(after < tokens.len () && tokens[after] == ":"))

word_before : &[&str] -> usize -> String
word_before tokens at =
  mut k = at
  loop
    | k == 0 =
      return String::new ()
    k -= 1
    | !tokens[k].trim ().is_empty () =
      return tokens[k].to_string ()

following : &[&str] -> usize -> usize
following tokens at =
  mut k = at + 1
  loop
    | k >= tokens.len () || !tokens[k].trim ().is_empty () =
      return k
    k += 1

pub(crate) rust_tokens : &str -> Vec (&str)
rust_tokens text =
  mut out : Vec (&str)     = Vec::new ()
  mut start : Option usize = None
  mut it = text.char_indices ()
  loop
    Some pair = it.next () else break
    at = pair.0
    c  = pair.1
    | c.is_alphanumeric () || c == '_' =
      | start.is_none () =
        start := Some at
      continue

    | start is Some from = out.push (&text[from..at])
    start := None
    out.push (&text[at..at + c.len_utf8 ()])
  | start is Some from = out.push (&text[from..text.len ()])
  out

line_at : &[usize] -> usize -> usize
line_at lines at = ((lines.get at).or (lines.last ())).copied ().unwrap_or 1

token_difference : &str -> &str -> usize -> usize -> Gate
token_difference before after was_line now_line =
  left  = (before.lines ().nth $ was_line - 1).unwrap_or ""
  right = (after.lines ().nth $ now_line - 1).unwrap_or ""
  Gate::Differs {
    line = was_line,
    was = left.to_string (),
    now = right.to_string (),
  }
```

`named_difference` is the `NamedDifference` shape: the two texts must agree line for line
except where the rewrite's declared predicate accepts the pair, as the 3.0 gate accepted
`x = x op v` written `x op= v`
([doc 140 §11.2](<../../../docs/140 - 141 - What Is Implicit.md#112-two-gate-shapes-505-must-provide>)).
`item_set` is `ItemSet`: the same top-level items, in any order, which is what moving an
`instance` block under its type does to the Rust. `rust_items` cuts the text at each item's
last line, a line at the margin that closes a brace or ends a statement, with its
attributes and doc comments travelling with it.

```voltaic
pub named_difference : (fn(&str, &str) -> bool) -> &str -> &str -> Gate
named_difference accepts before after =
  mine : Vec (&str) = before.lines ().collect ()
  theirs : Vec (&str) = after.lines ().collect ()
  mut i = 0
  loop
    | !(i < mine.len () || i < theirs.len ()) =
      break
    left  = (mine.get i).copied ().unwrap_or ""
    right = (theirs.get i).copied ().unwrap_or ""
    | left != right && !accepts left right =
      return Gate::Differs {
        line = i + 1,
        was = left.to_string (),
        now = right.to_string (),
      }
    i += 1
  Gate::Identical

pub item_set : &str -> &str -> Gate
item_set before after =
  mut mine   = rust_items before
  mut theirs = rust_items after
  mine.sort ()
  theirs.sort ()
  | mine == theirs =
    return Gate::Identical
  lost  = mine.iter ().find (\item -> !theirs.contains item)
  found = theirs.iter ().find (\item -> !mine.contains item)
  reason =
    | lost is Some item  = format! \-> "an item of the Rust before is missing after, or changed:\n{item}"
    | found is Some item = format! \-> "an item appears in the Rust after that was not there before:\n{item}"
    | _                  = "the Rust holds the same items in different numbers".to_string ()
  Gate::Refused {
    reason,
  }

pub(crate) rust_items : &str -> Vec String
rust_items text =
  mut items : Vec String   = Vec::new ()
  mut current : Vec (&str) = Vec::new ()
  mut it = text.lines ()
  loop
    Some line = it.next () else break
    | line.trim ().is_empty () =
      continue

    | line.starts_with "//!" || line.starts_with "#!" =
      items.push (line.to_string ())
      continue
    current.push line
    margin = !line.starts_with char::is_whitespace && !line.starts_with '#' && !line.starts_with "//"
    | margin && (line.ends_with ';' || line.ends_with '}') =
      items.push (current.join "\n")
      current := Vec::new ()
  | !current.is_empty () = items.push (current.join "\n")
  items
```

`bounds_hoisted` is `BoundsHoisted`: the Rust must be identical once every function's and
`impl`'s bounds are written one way, which `hoisted` does by reading the generic parameter
list and any `where` clause and writing the names alone in the list and every bound, one
predicate per bound, sorted, in the `where` clause. So `fn f<T: A + B>(x: T)` and
`fn f<T>(x: T) where T: B, T: A` read the same, and a changed bound does not
([doc 141 Q7](<../../../docs/141 - Names, Records and Declarations.md>)). The comparison
is over tokens with the layout dropped; `nesting` counts brackets, with the `>` of `->`
left out.

```voltaic
pub bounds_hoisted : &str -> &str -> Gate
bounds_hoisted before after =
  mine   = hoisted before
  theirs = hoisted after
  Some at = (0..mine.len ().max (theirs.len ())).find (\k -> mine.get (*k) != theirs.get (*k)) else return Gate::Identical
  from = at.saturating_sub 6
  upto = (at + 6).min (theirs.len ())
  near = (theirs.get (from..upto)).map_or (String::new ()) (\part -> part.join " ")
  Gate::Refused {
    reason = format! \-> "the Rust differs by more than bounds moved into a `where` clause, near `{near}`",
  }

pub(crate) hoisted : &str -> Vec String
hoisted text =
  tokens : Vec String = (((rust_tokens text).into_iter ().filter (\token -> !token.trim ().is_empty ())).map (\token -> token.to_string ())).collect ()
  mut out : Vec String = Vec::new ()
  mut i = 0
  loop
    | !(i < tokens.len ()) =
      break

    | tokens[i] == "fn" || tokens[i] == "impl" =
      i := signature (tokens.as_slice ()) i $ &mut out
      continue
    out.push (tokens[i].clone ())
    i += 1
  out

signature : &[String] -> usize -> &mut Vec String -> usize
signature tokens at out =
  out.push (tokens[at].clone ())
  mut i = at + 1
  | tokens[at] == "fn" =
    | !(i < tokens.len ()) || !is_identifier (&tokens[i]) =
      return i
    out.push (tokens[i].clone ())
    i += 1
  mut names : Vec String      = Vec::new ()
  mut predicates : Vec String = Vec::new ()
  | i < tokens.len () && tokens[i] == "<" =
    close = matching_angle tokens i
    mut params = (split_tokens (&tokens[i + 1..close]) ",").into_iter ()
    loop
      Some param = params.next () else break
      | param.first ().is_some_and (\word -> word == "const") || (colon_at $ param.as_slice ()).is_none () =
        names.push (param.join " ")
        continue
      colon = (colon_at $ param.as_slice ()).unwrap_or 0
      names.push (param[0..colon].join " ")
      predicates.extend (bounds_of (&param[0..colon]) $ &param[colon + 1..param.len ()])
    i := close + 1

  | !names.is_empty () =
    out.push $ String::from "<"
    out.push (names.join ",")
    out.push $ String::from ">"
  mut depth : i32 = 0
  loop
    | !(i < tokens.len ()) || depth == 0 && (tokens[i] == "{{" || tokens[i] == ";") =
      break

    | depth == 0 && tokens[i] == "where" =
      end = clause_end tokens $ i + 1
      mut clauses = (split_tokens (&tokens[i + 1..end]) ",").into_iter ()
      loop
        Some clause = clauses.next () else break
        Some colon = colon_at $ clause.as_slice () else continue
        predicates.extend (bounds_of (&clause[0..colon]) $ &clause[colon + 1..clause.len ()])
      i := end
      continue
    depth += nesting tokens i
    out.push (tokens[i].clone ())
    i += 1
  predicates.sort ()
  predicates.dedup ()
  | !predicates.is_empty () =
    out.push $ String::from "where"
    out.push (predicates.join ",")
  i

nesting : &[String] -> usize -> i32
nesting tokens i =
  token = tokens[i].as_str ()
  | token == "(" || token == "[" || token == "<"                                     = 1
  | token == ")" || token == "]" || token == ">" && (i == 0 || tokens[i - 1] != "-") = -1
  | _                                                                                = 0

matching_angle : &[String] -> usize -> usize
matching_angle tokens open =
  mut depth : i32 = 0
  mut i           = open
  loop
    | !(i < tokens.len ()) =
      return tokens.len ()
    depth += nesting tokens i
    | depth == 0 =
      return i
    i += 1

clause_end : &[String] -> usize -> usize
clause_end tokens start =
  mut depth : i32 = 0
  mut i           = start
  loop
    | !(i < tokens.len ()) || depth == 0 && (tokens[i] == "{{" || tokens[i] == ";") =
      return i
    depth += nesting tokens i
    i += 1

split_tokens : &[String] -> &str -> Vec (Vec String)
split_tokens tokens separator =
  mut parts : Vec (Vec String) = Vec::new ()
  mut current : Vec String = Vec::new ()
  mut depth : i32 = 0
  mut i = 0
  loop
    | !(i < tokens.len ()) =
      break

    | depth == 0 && tokens[i] == separator =
      | !current.is_empty () = parts.push (current.clone ())
      current := Vec::new ()
      i += 1
      continue
    depth += nesting tokens i
    current.push (tokens[i].clone ())
    i += 1
  | !current.is_empty () = parts.push current
  parts

colon_at : &[String] -> Option usize
colon_at tokens =
  mut depth : i32 = 0
  mut i           = 0
  loop
    | !(i < tokens.len ()) =
      return None
    lone = tokens[i] == ":" && (i == 0 || tokens[i - 1] != ":") && (i + 1 >= tokens.len () || tokens[i + 1] != ":")
    | depth == 0 && lone =
      return Some i
    depth += nesting tokens i
    i += 1

bounds_of : &[String] -> &[String] -> Vec String
bounds_of name bounds =
  bound = name.join " "
  mut out : Vec String = Vec::new ()
  mut it = (split_tokens bounds "+").into_iter ()
  loop
    Some one = it.next () else break
    written = one.join " "
    out.push $ format! \-> "{bound}:{written}"
  out
```

`apply` writes the migrated text over the file only when the gate passes.

```voltaic
pub apply : &Path -> &str -> Result Gate String
apply path migrated =
  shown    = path.display ().to_string ()
  original = (std::fs::read_to_string path).map_err (\e -> format! \-> "cannot read {shown}: {e}")
  verdict  = gate path (&original) migrated
  | !verdict.passed () =
    return Ok verdict
  ((std::fs::write path migrated).map_err (\e -> format! \-> "cannot write {shown}: {e}"))?
  Ok verdict

test "recorded Rust forgives an inferred const fn and nothing else"
  recorded = "fn add(a: i32, b: i32) -> i32 {{\n    a + b\n}}\nconst fn kept() -> i32 {{\n    1\n}}\n"
  after    = "const fn add(a: i32, b: i32) -> i32 {{\n    a + b\n}}\nconst fn kept() -> i32 {{\n    1\n}}\n"
  assert_eq! \-> recorded_view recorded after \-> recorded.to_string ()
  changed = "const fn add(a: i32, b: i32) -> i32 {{\n    a - b\n}}\n"
  assert! \-> recorded_view recorded changed != recorded.to_string ()

test "an unchanged file passes the gate"
  source = "twice : u64 -> u64\ntwice n = n + n\n"
  (gate (Path::new "probe.vlt") source source).passed ()

test "a changed body fails the gate, and names the line"
  before = "twice : u64 -> u64\ntwice n = n + n\n"
  after  = "twice : u64 -> u64\ntwice n = n * 2\n"
  | gate (Path::new "probe.vlt") before after is Gate::Differs { line, .. } = line > 0
  | _                                                                       = false

test "a spelling change with the same lowering passes"
  before = "pick : u64 -> u64\npick n = n |> .max 3\n"
  after  = "pick : u64 -> u64\npick n = .max 3 n\n"
  (gate (Path::new "probe.vlt") before after).passed ()

test "the spelling the gate forgives stops at a string literal"
  assert_eq! \-> normalised "f(a, b) {{ (x) }}" \-> normalised "f(a b) x"
  assert! \-> normalised "println!(\"a {{{{n}}}}\");" != normalised "println!(\"a {{n}}\");" \-> "a literal brace and a hole are two programs"
  assert! \-> normalised "say(\"a, b\");" != normalised "say(\"a b\");"
  assert_eq! \-> normalised "g('\"', {{ 1 }})" \-> normalised "g('\"' 1)" \-> "a quote in a character literal opens no string"
  assert_eq! \-> normalised "h(\"a \\\" {{{{\", {{ 1 }})" \-> normalised "h(\"a \\\" {{{{\" 1)" \-> "an escaped quote does not close one"

test "a recorded generation-one output stands in for an original the tree cannot read"
  source   = "twice : u64 -> u64\ntwice n = n + n\n"
  recorded = (transpile (Path::new "probe.vlt") source).expect "should transpile"
  assert! \-> (gate_recorded (Path::new "probe.vlt") (&recorded) source).passed ()
  assert! \-> !(gate_recorded (Path::new "probe.vlt") "fn other() {{}}\n" source).passed ()

test "only an unreadable original asks for the recorded output"
  before = "twice : u64 -> u64\ntwice n = n + n\n"
  assert! \-> (gate (Path::new "probe.vlt") "twice n = = =\n" before).original_unreadable ()
  assert! \-> !(gate (Path::new "probe.vlt") before "twice n = = =\n").original_unreadable ()

test "source the compiler cannot read is rejected, not compared"
  before = "twice : u64 -> u64\ntwice n = n + n\n"
  | gate (Path::new "probe.vlt") before "twice n = = =\n" is Gate::Unreadable { side, .. } = side == Side::Migrated
  | _                                                                                      = false

test "a renamed local passes the alpha gate, and the same change fails the strict one"
  before  = "pick : u64 -> u64\npick n =\n  probe = n + 1\n  probe * 2\n"
  after   = "pick : u64 -> u64\npick n =\n  probe_renamed = n + 1\n  probe_renamed * 2\n"
  renames = [("probe".to_string (), "probe_renamed".to_string ())]
  assert! \-> (gate_alpha (&renames) (Path::new "probe.vlt") before after).passed ()
  assert! \-> !(gate (Path::new "probe.vlt") before after).passed ()

test "a use the rename missed fails the alpha gate"
  before  = "pick : u64 -> u64 -> u64\npick n probe =\n  probe_x = n + 1\n  probe_x * probe\n"
  after   = "pick : u64 -> u64 -> u64\npick n probe =\n  probe_y = n + 1\n  probe_x * probe\n"
  renames = [("probe_x".to_string (), "probe_y".to_string ())]
  assert! \-> !(gate_alpha (&renames) (Path::new "probe.vlt") before after).passed ()

test "a rename onto a name the Rust already holds is refused before it is compared"
  before  = "pick : u64 -> u64 -> u64\npick n m =\n  k = n + 1\n  k * m\n"
  after   = "pick : u64 -> u64 -> u64\npick n m =\n  m = n + 1\n  m * m\n"
  renames = [("k".to_string (), "m".to_string ())]
  verdict = gate_alpha (&renames) (Path::new "probe.vlt") before after
  assert! \-> verdict.explain ().contains "capture" \-> "{verdict | ?}"

test "a rename map that is not one to one is refused"
  renames = [("a".to_string (), "c".to_string ()), ("b".to_string (), "c".to_string ())]
  assert! \-> (alpha_identical (&renames) "let a = b;" "let c = c;").explain ().contains "one to one"

@cfg test
differs_at : Gate -> usize
differs_at verdict =
  | verdict is Gate::Differs { line, .. } = line
  | _                                     = 0

test "an undeclared difference fails the alpha gate at its line"
  renames = [("a".to_string (), "z".to_string ())]
  assert_eq! \-> differs_at $ alpha_identical (&renames) "let a = 1;\nlet b = a;\n" "let z = 1;\nlet b = 2;\n" \-> 2

@cfg test
wildcard_let : &str -> &str -> bool
wildcard_let was now = now.trim_start () == (format! \-> "let {was.trim_start ()}")

test "a named difference passes where its predicate accepts the pair, and nowhere else"
  before = "fn f() {{\n    _ = g();\n    h();\n}}\n"
  after  = "fn f() {{\n    let _ = g();\n    h();\n}}\n"
  assert! \-> (named_difference wildcard_let before after).passed ()
  changed = "fn f() {{\n    let _ = g();\n    k();\n}}\n"
  assert_eq! \-> differs_at $ named_difference wildcard_let before changed \-> 3

test "the item set gate forgives order and nothing else"
  before = "struct A;\n\nimpl A {{\n    fn a() {{}}\n}}\n\nfn main() {{}}\n"
  after  = "struct A;\n\nfn main() {{}}\n\nimpl A {{\n    fn a() {{}}\n}}\n"
  assert! \-> (item_set before after).passed ()
  changed = "struct A;\n\nfn main() {{}}\n\nimpl A {{\n    fn b() {{}}\n}}\n"
  assert! \-> !(item_set before changed).passed ()
  assert! \-> !(item_set before "struct A;\n\nfn main() {{}}\n").passed ()

test "bounds moved into the where clause read the same, and a changed bound does not"
  inline  = "fn f<T: Display + Clone, const N: usize>(x: T) -> String {{\n    x.to_string()\n}}\n"
  hoisted = "fn f<T, const N: usize>(x: T) -> String\nwhere\n    T: Clone,\n    T: Display,\n{{\n    x.to_string()\n}}\n"
  assert! \-> (bounds_hoisted inline hoisted).passed ()
  assert! \-> !(compare inline hoisted).passed ()
  weaker = "fn f<T, const N: usize>(x: T) -> String\nwhere\n    T: Display,\n{{\n    x.to_string()\n}}\n"
  assert! \-> !(bounds_hoisted inline weaker).passed ()
  arrow   = "fn g<F: Fn(u8) -> u8>(f: F) -> u8 {{\n    f(1)\n}}\n"
  arrowed = "fn g<F>(f: F) -> u8\nwhere\n    F: Fn(u8) -> u8,\n{{\n    f(1)\n}}\n"
  assert! \-> (bounds_hoisted arrow arrowed).passed ()
```
