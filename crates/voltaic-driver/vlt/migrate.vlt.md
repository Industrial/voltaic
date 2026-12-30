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

Names a file uses without an import are resolved against the text in hand, not the file on
disk ([`names`](names.vlt.md)'s `SourceInHand`), so the migrated side is not lent the
original's imports (#708).

```voltaic
import std.path.Path

import crate.check.diagnose

pub transpile : &Path -> &str -> Result String (Vec Diagnostic)
transpile path text = transpile_admitting (&[]) path text

pub transpile_admitting : &[voltaic_diag.Code] -> &Path -> &str -> Result String (Vec Diagnostic)
transpile_admitting admitted path text =
  _in_hand = crate.names.SourceInHand.enter text.to_string!
  _reading =
    | admitted.contains (&voltaic_diag.Code.ShadowedBinding) = Some $ crate.scope.ShadowReading.enter!
    | _                                                      = None
  program = (voltaic_parser.parse_source_accepting_self text).map_err (failure -> diagnose path text (&failure))
  analysis = crate.annotate.analyse_at (&mut program) path
  open : Vec crate.annotate.Unresolved = Vec.new!
  it = analysis.open.iter!
  loop
    Some one = it.next! else break
    retired = one.code == voltaic_diag.Code.RetiredSpelling
    | not retired and not admitted.contains (&one.code) = open.push one.clone!
  | not open.is_empty! = Err $ crate.annotate.refusals path text open.as_slice!
  | _                  =
    shown   = path.display!.to_string!
    scope   = voltaic_emit.MethodScope.enter $ voltaic_emit.MethodTable.from_spans $ analysis.methods.as_slice!
    emitted = voltaic_emit.emit_with_map (&program) text (&shown)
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
    | it is Gate.Identical = true
    | _                      = false

  pub original_unreadable : bool
  original_unreadable =
    | it is Gate.Unreadable { side, .. } = *side == Side.Original
    | _                                    = false

  pub explain : String
  explain =
    | it is Gate.Identical                     = "the generated Rust is byte-identical".to_string!
    | it is Gate.Differs { line, was, now }    = format "the generated Rust differs at line {line}:\n  was: {was}\n  now: {now}"
    | it is Gate.Unreadable { side, problems } =
      which =
        | side is Side.Original = "the original"
        | side is Side.Migrated = "the migrated source"
      shown = voltaic_diag.render problems.as_slice! true
      format "{which} does not compile: {(.len problems)} diagnostics\n{shown}"
    | it is Gate.Refused { reason }            = reason.clone!
```

`gate` builds both sides and compares. `gate_recorded` compares against Rust recorded
earlier. The `_with` variants take `strict`; without it the comparison is of
`normalised` text.

```voltaic
pub gate : &Path -> &str -> &str -> Gate
gate path original migrated = gate_with true path original migrated

pub gate_with : bool -> &Path -> &str -> &str -> Gate
gate_with strict path original migrated =
  | transpile path original is Err problems = Gate.Unreadable side: Side.Original problems: problems
  | transpile path original is Ok before    =
    | transpile path migrated is Err problems = Gate.Unreadable side: Side.Migrated problems: problems
    | transpile path migrated is Ok after     = compare_with strict (&before) $ &after

pub gate_recorded : &Path -> &str -> &str -> Gate
gate_recorded path recorded migrated = gate_recorded_with true path recorded migrated

pub gate_recorded_with : bool -> &Path -> &str -> &str -> Gate
gate_recorded_with strict path recorded migrated =
  | transpile path migrated is Err problems = Gate.Unreadable side: Side.Migrated problems: problems
  | transpile path migrated is Ok after     = compare_with strict recorded (&recorded_view recorded (&after))

recorded_view : &str -> &str -> String
recorded_view recorded after =
  out : Vec String = Vec.new!
  it = after.lines!
  loop
    Some line = it.next! else break
    | line.trim_start!.starts_with "const fn " and not recorded.contains line = out.push (line.replacen "const fn " "fn " 1)
    | _                                                                       = out.push line.to_string!
  text = out.join "\n"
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
  | not strict and normalised before == normalised after           = Gate.Identical
  | not strict and surviving_difference before after is Some found = Gate.Differs line: found.0 was: found.1 now: found.2
  | _                                                              = compare before after

kept_lines : &str -> Vec (usize, String)
kept_lines text =
  numbered : Vec (usize, &str) = (text.lines!.enumerate!.map (pair -> (pair.0 + 1, pair.1))).collect!
  kept = numbered.into_iter!.filter (pair -> not pair.1.trim!.starts_with "use " and not (normalised pair.1).trim!.is_empty!)
  (kept.map (pair -> (pair.0, pair.1.to_string!))).collect!

surviving_difference : &str -> &str -> Option (usize, String, String)
surviving_difference before after = 'done
  mine   = kept_lines before
  theirs = kept_lines after
  i      = 0
  loop
    | not (i < mine.len! or i < theirs.len!) =
      break
    left  = (mine.get i).cloned!.unwrap_or (0, String.new!)
    right = (theirs.get i).cloned!.unwrap_or (0, String.new!)
    | normalised (&left.1) != normalised (&right.1) =
      line = left.0.max right.0
      break 'done Some (line, left.1, right.1)
    i += 1
  None
```

`normalised` removes the differences a migration is allowed to make to the Rust:
layout, redundant parentheses, and the order of `use` items.

```voltaic
pub normalised : &str -> String
normalised text =
  uses : Vec String = Vec.new!
  rest : Vec char   = Vec.new!
  stack : Vec usize = Vec.new!
  quoted            = false
  escaped           = false
  lines = text.lines!
  loop
    Some line = lines.next! else break
    trimmed = line.trim!
    | not quoted and trimmed.starts_with "use " and trimmed.ends_with ';' =
      flat = (trimmed.trim_start_matches "use ").trim_end_matches ';'
      squeezed : String = (flat.chars!.filter (c -> not c.is_whitespace!)).collect!
      uses.extend $ use_paths $ &squeezed
      ()
    | _                                                                   =
      chars = trimmed.chars!
      loop
        Some c = chars.next! else break
        prior = rest.last!.copied!.unwrap_or ' '
        | quoted                                               =
          rest.push c
          quoted  = escaped or c != '"'
          escaped = not escaped and c == '\\'
        | c == '"' and prior != '\'' and prior != '\\'         =
          quoted = true
          rest.push c
        | c.is_whitespace! or c == '{' or c == '}' or c == ',' = ()
        | c == '('                                             =
          stack.push rest.len!
          rest.push c
        | c == ')'                                             = close_paren rest $ stack
        | c == '|' and ends_in_move rest.as_slice!             =
          rest.truncate (rest.len! - 4)
          rest.push c
        | _                                                    = rest.push c
  uses.sort!
  uses.dedup!
  head          = uses.join "\n"
  body : String = rest.into_iter!.collect!
  format "{head}\n{body}"

ends_in_move : &[char] -> bool
ends_in_move rest =
  n = rest.len!
  | n < 4 or rest[n - 4..n] != ['m', 'o', 'v', 'e'] = false
  | _                                               = n == 4 or not (rest[n - 5].is_alphanumeric! or rest[n - 5] == '_')

close_paren : &mut Vec char -> &mut Vec usize -> ()
close_paren rest stack = 'done
  Some open = stack.pop! else break 'done rest.push ')'
  wraps = (rest.iter!.skip (open + 1)).any (c -> "+-*/%&|<>=!^?:".contains (*c))
  | wraps = rest.push ')'
  | _     = rest.remove open
  ()

use_paths : &str -> Vec String
use_paths text =
  | text.find '{' is Some open =
    split            = text.split_at open
    prefix           = split.0
    inner : String   = ((split.1.chars!.skip 1).take (split.1.len! - 2)).collect!
    out : Vec String = Vec.new!
    parts = (split_top $ inner).into_iter!
    loop
      Some part = parts.next! else break
      leaves = (use_paths $ &part).into_iter!
      loop
        Some leaf = leaves.next! else break
        out.push $ format "{prefix}{leaf}"
    out
  | _                          = [text.to_string!].to_vec!

split_top : &str -> Vec String
split_top text =
  parts : Vec String = Vec.new!
  current = String.new!
  depth = 0
  chars = text.chars!
  loop
    Some c = chars.next! else break
    | c == ',' and depth == 0 =
      parts.push current.clone!
      current = String.new!
    | _                       =
      | c == '{' =
        depth += 1
      | c == '}' =
        depth -= 1
      current.push c
  | not current.is_empty! = parts.push current
  parts
```

`compare` and `first_difference` are the strict comparison.

```voltaic
pub compare : &str -> &str -> Gate
compare before after =
  | first_difference before after is Some found = Gate.Differs line: found.0 was: found.1 now: found.2
  | first_difference before after is None       = Gate.Identical

pub first_difference : &str -> &str -> Option (usize, String, String)
first_difference before after = 'done
  mine : Vec (&str) = before.lines!.collect!
  theirs : Vec (&str) = after.lines!.collect!
  i = 0
  loop
    | not (i < mine.len! or i < theirs.len!) =
      break
    left  = (mine.get i).copied!.unwrap_or ""
    right = (theirs.get i).copied!.unwrap_or ""
    | left != right =
      break 'done Some (i + 1, left.to_string!, right.to_string!)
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

pub transpiled_admitting : &[voltaic_diag.Code] -> &Path -> &str -> &str -> Result (String, String) Gate
transpiled_admitting admitted path original migrated =
  | transpile_admitting admitted path original is Err problems = Err (Gate.Unreadable side: Side.Original problems: problems)
  | transpile_admitting admitted path original is Ok before    =
    | transpile path migrated is Err problems = Err (Gate.Unreadable side: Side.Migrated problems: problems)
    | transpile path migrated is Ok after     = Ok (before, after)

CODE : u8 = 0
QUOTED : u8 = 1
COMMENT : u8 = 2

pub alpha_identical : &[(String, String)] -> &str -> &str -> Gate
alpha_identical renames before after =
  was  = rust_tokens before
  now  = rust_tokens after
  code = code_tokens $ was.as_slice!
  | (unsound_renames renames $ code.as_slice!) is Some reason = Gate.Refused reason: reason
  | _                                                         = spelled_aligned true renames before after was.as_slice! $ now.as_slice!

pub alpha_renamed : &[(String, String)] -> &str -> &str -> Gate
alpha_renamed renames before after =
  was  = rust_tokens before
  now  = rust_tokens after
  code = code_tokens $ was.as_slice!
  | (unsound_renames renames $ code.as_slice!) is Some reason = Gate.Refused reason: reason
  | _                                                         = spelled_aligned false renames before after was.as_slice! $ now.as_slice!

spelled_aligned : bool -> &[(String, String)] -> &str -> &str -> &[&str] -> &[&str] -> Gate
spelled_aligned searching renames before after was now =
  now_kept = significant now
  was_read = significant was
  was_kept = shorthand_spelled renames was_read.as_slice! $ now_kept.as_slice!
  aligned_tokens searching renames before after was_kept.as_slice! $ now_kept.as_slice!

significant : &[&'a str] -> Vec (&'a str, usize, u8)
significant tokens =
  out : Vec (&str, usize, u8) = Vec.new!
  line = 1
  k = 0
  loop
    | k >= tokens.len! =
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
      dangling = kind == CODE and token == "," and (tokens.get $ following tokens at).is_some_and (next -> *next == "}}" or *next == "]")
      | not dangling and (kind != CODE or not token.trim!.is_empty!) = out.push (token, line, kind)
      | token == "\n"                                                = line += 1
      at += 1
    k = end
  out

shorthand_spelled : &[(String, String)] -> &[(&str, usize, u8)] -> &[(&str, usize, u8)] -> Vec (String, usize, u8)
shorthand_spelled renames was now =
  words : Vec (&str) = (was.iter!.map (kept -> kept.0)).collect!
  later : Vec (&str) = (now.iter!.map (kept -> kept.0)).collect!
  out : Vec (String, usize, u8) = Vec.new!
  i = 0
  j = 0
  loop
    | i >= words.len! =
      break
    line = was[i].1
    kind = was[i].2
    | j < later.len! and kind == CODE and words[i] == later[j] and punned renames words.as_slice! later.as_slice! i j is Some end =
      out.push (words[i].to_string!, line, kind)
      out.extend (later[j + 1..end - 1].iter!.map (token -> (token.to_string!, line, kind)))
      out.push (words[i].to_string!, line, kind)
      i += 1
      j = end
      ()
    | _                                                                                                                           =
      out.push (words[i].to_string!, line, kind)
      i += 1
      j += 1
  out

punned : &[(String, String)] -> &[&str] -> &[&str] -> usize -> usize -> Option usize
punned renames was now i j =
  pair    = renames.iter!.find (pair -> pair.0 == was[i])
  opens   = word_before was i
  closes  = (was.get $ following was i).copied!.unwrap_or ""
  outside = not (opens == "{{" or opens == ",") or not (closes == "," or closes == "}}")
  | outside or (now.get $ j + 1).copied! != Some ":" or (now.get $ j + 2).copied! == Some ":" = None
  | _                                                                                         =
    at = following now $ j + 1
    | (now.get at).copied! != Some pair.1.as_str! = None
    | _                                           = Some $ at + 1

pub(crate) code_tokens : &[&'a str] -> Vec (&'a str)
code_tokens tokens =
  out : Vec (&str) = Vec.new!
  k = 0
  loop
    | k >= tokens.len!                 =
      break
    | literal_end tokens k is Some end =
      k = end
      ()
    | _                                =
      out.push tokens[k]
      k += 1
  out

literal_end : &[&str] -> usize -> Option usize
literal_end tokens k =
  token = tokens[k]
  next  = (tokens.get $ k + 1).copied!.unwrap_or ""
  | token == "/" and next == "/"  = Some $ line_end tokens k
  | token == "/" and next == "*"  = Some $ block_end tokens $ k + 2
  | token == "\""                 = Some $ string_end tokens $ k + 1
  | token == "b" and next == "\"" = Some $ string_end tokens $ k + 2
  | token == "r" or token == "br" = raw_end tokens k
  | token == "'"                  = char_end tokens k
  | _                             = None

line_end : &[&str] -> usize -> usize
line_end tokens from =
  k = from
  loop
    | k >= tokens.len! or tokens[k] == "\n" =
      break k
    k += 1

block_end : &[&str] -> usize -> usize
block_end tokens from =
  k = from
  loop
    | k + 1 >= tokens.len!                      =
      break tokens.len!
    | tokens[k] == "*" and tokens[k + 1] == "/" =
      break k + 2
    k += 1

string_end : &[&str] -> usize -> usize
string_end tokens from =
  k = from
  loop
    | k >= tokens.len!  =
      break k
    | tokens[k] == "\\" =
      k += 2
      ()
    | tokens[k] == "\"" =
      break k + 1
    | _                 =
      k += 1

raw_end : &[&str] -> usize -> Option usize
raw_end tokens at = 'done
  k = at + 1
  hashes : usize = 0
  loop
    | not (k < tokens.len! and tokens[k] == "#") =
      break
    hashes += 1
    k += 1
  | k >= tokens.len! or tokens[k] != "\"" = None
  | _                                     =
    k += 1
    loop
      | k >= tokens.len!                                      =
        break 'done Some k
      | tokens[k] == "\"" and hashes_at tokens (k + 1) hashes =
        break 'done Some $ k + 1 + hashes
      k += 1

hashes_at : &[&str] -> usize -> usize -> bool
hashes_at tokens from hashes = (0..hashes).all (n -> (tokens.get $ from + n).is_some_and (token -> *token == "#"))

char_end : &[&str] -> usize -> Option usize
char_end tokens at = 'done
  first = (tokens.get $ at + 1)?
  | *first == "\\"                                                                          =
    k = at + 3
    loop
      | k >= tokens.len! or tokens[k] == "\n" =
        break 'done None
      | tokens[k] == "'"                      =
        break 'done Some $ k + 1
      k += 1
  | first.chars!.count! == 1 and (tokens.get $ at + 2).is_some_and (token -> *token == "'") =
    break 'done Some $ at + 3
  None

unsound_renames : &[(String, String)] -> &[&str] -> Option String
unsound_renames renames was = 'done
  it = renames.iter!
  loop
    Some pair = it.next! else break
    old_name   = pair.0.as_str!
    fresh_name = pair.1.as_str!
    | not is_identifier old_name or not is_identifier fresh_name or old_name == fresh_name =
      break 'done Some $ format "the rename of `{old_name}` to `{fresh_name}` is not one identifier to another"

    | was.contains (&fresh_name) =
      break 'done Some $ format "the rename of `{old_name}` to `{fresh_name}` could capture a use: `{fresh_name}` already appears in the Rust before it"

    | (renames.iter!.filter (other -> other.0 == pair.0 or other.1 == pair.1)).count! > 1 =
      break 'done Some $ format "the rename map is not one to one at `{old_name}` to `{fresh_name}`"
  None

is_identifier : &str -> bool
is_identifier text =
  | text.chars!.next! is Some first = (first.is_alphabetic! or first == '_') and text.chars!.all (c -> c.is_alphanumeric! or c == '_')
  | _                               = false

aligned_tokens : bool -> &[(String, String)] -> &str -> &str -> &[(String, usize, u8)] -> &[(&str, usize, u8)] -> Gate
aligned_tokens searching renames before after was_kept now_kept = 'done
  was : Vec (&str) = (was_kept.iter!.map (kept -> kept.0.as_str!)).collect!
  now : Vec (&str) = (now_kept.iter!.map (kept -> kept.0)).collect!
  was_lines : Vec usize = (was_kept.iter!.map (kept -> kept.1)).collect!
  now_lines : Vec usize = (now_kept.iter!.map (kept -> kept.1)).collect!
  kinds : Vec u8 = (was_kept.iter!.map (kept -> kept.2)).collect!
  i = 0
  loop
    | not (i < was.len! or i < now.len!) =
      break
    left  = (was.get i).copied!.unwrap_or ""
    right = (now.get i).copied!.unwrap_or ""
    | left != right and not renames.iter!.any (pair -> pair.0 == left and pair.1 == right) =
      break 'done token_difference before after (line_at was_lines.as_slice! i) $ line_at now_lines.as_slice! i
    i += 1
  | not searching = Gate.Identical
  | _             =
    | (missed_use renames was.as_slice! now.as_slice! $ kinds.as_slice!) is Some at = token_difference before after (line_at was_lines.as_slice! at) $ line_at now_lines.as_slice! at
    | _                                                                             = Gate.Identical

missed_use : &[(String, String)] -> &[&str] -> &[&str] -> &[u8] -> Option usize
missed_use renames was now kinds = 'done
  i = 0
  loop
    | not (i < was.len! and i < now.len!) =
      break 'done None
    renamed = was[i] != now[i] and renames.iter!.any (pair -> pair.0 == was[i] and pair.1 == now[i])
    | renamed and unrenamed_after was now kinds i is Some at =
      break 'done Some at
    i += 1

unrenamed_after : &[&str] -> &[&str] -> &[u8] -> usize -> Option usize
unrenamed_after was now kinds from = 'done
  old_name = was[from]
  depth    = 0
  k        = initialised was kinds from
  loop
    | not (k < was.len! and k < now.len!) =
      break 'done None
    token = was[k]
    code  = (kinds.get k).copied!.unwrap_or CODE == CODE
    | code and token == "{{"                                                                                   =
      depth += 1
    | code and token == "}}" and depth == 0                                                                    =
      break 'done None
    | code and token == "}}"                                                                                   =
      depth -= 1
    | token == old_name and now[k] == old_name and visible was kinds k and not qualified was k and binds was k =
      break 'done None
    | token == old_name and now[k] == old_name and visible was kinds k and not qualified was k                 =
      break 'done Some k
    | _                                                                                                        = ()
    k += 1

initialised : &[&str] -> &[u8] -> usize -> usize
initialised was kinds from = 'done
  binder = from >= 1 and was[from - 1] == "let" or from >= 2 and was[from - 1] == "mut" and was[from - 2] == "let"
  | not binder = from + 1
  | _          =
    depth : i64 = 0
    k           = from + 1
    loop
      | k >= was.len! =
        break 'done k
      token = was[k]
      code  = (kinds.get k).copied!.unwrap_or CODE == CODE
      | code and (token == "(" or token == "[" or token == "{{") =
        depth += 1
      | code and (token == ")" or token == "]" or token == "}}") =
        depth -= 1
      | code and token == ";" and depth == 0                     =
        break 'done k + 1
      | code and depth < 0                                       =
        break 'done from + 1
      | _                                                        = ()
      k += 1

visible : &[&str] -> &[u8] -> usize -> bool
visible tokens kinds at =
  kind = (kinds.get at).copied!.unwrap_or CODE
  | kind == CODE    = true
  | kind == COMMENT = false
  | _               = at >= 1 and tokens[at - 1] == "{{" and not (at >= 2 and tokens[at - 2] == "{{")

qualified : &[&str] -> usize -> bool
qualified tokens at =
  before = word_before tokens at
  before == "." or before == ":" or before == "'"

binds : &[&str] -> usize -> bool
binds tokens at =
  before = word_before tokens at
  | before == "let" or before == "mut" or before == "ref" or before == "for" or before == "|" = true
  | _                                                                                         =
    next  = following tokens at
    after = following tokens next
    next < tokens.len! and (tokens[next] == "@" or tokens[next] == ":" and not (after < tokens.len! and tokens[after] == ":"))

word_before : &[&str] -> usize -> String
word_before tokens at =
  k = at
  loop
    | k == 0 =
      break String.new!
    k -= 1
    | not tokens[k].trim!.is_empty! =
      break tokens[k].to_string!

following : &[&str] -> usize -> usize
following tokens at =
  k = at + 1
  loop
    | k >= tokens.len! or not tokens[k].trim!.is_empty! =
      break k
    k += 1

pub(crate) rust_tokens : &str -> Vec (&str)
rust_tokens text =
  out : Vec (&str)     = Vec.new!
  start : Option usize = None
  it = text.char_indices!
  loop
    Some pair = it.next! else break
    at = pair.0
    c  = pair.1
    | c.is_alphanumeric! or c == '_' =
      | start.is_none! =
        start = Some at
      ()
    | _                              =
      | start is Some from = out.push (&text[from..at])
      start = None
      out.push (&text[at..at + c.len_utf8!])
  | start is Some from = out.push (&text[from..text.len!])
  out

line_at : &[usize] -> usize -> usize
line_at lines at = ((lines.get at).or lines.last!).copied!.unwrap_or 1

token_difference : &str -> &str -> usize -> usize -> Gate
token_difference before after was_line now_line =
  left  = (before.lines!.nth $ was_line - 1).unwrap_or ""
  right = (after.lines!.nth $ now_line - 1).unwrap_or ""
  Gate.Differs line: was_line was: left.to_string! now: right.to_string!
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
pub named_difference : fn (&str -> &str -> bool) -> &str -> &str -> Gate
named_difference accepts before after = 'done
  mine : Vec (&str) = before.lines!.collect!
  theirs : Vec (&str) = after.lines!.collect!
  i = 0
  loop
    | not (i < mine.len! or i < theirs.len!) =
      break
    left  = (mine.get i).copied!.unwrap_or ""
    right = (theirs.get i).copied!.unwrap_or ""
    | left != right and not accepts left right =
      break 'done Gate.Differs line: (i + 1) was: left.to_string! now: right.to_string!
    i += 1
  Gate.Identical

pub item_set : &str -> &str -> Gate
item_set before after =
  mine   = rust_items before
  theirs = rust_items after
  mine.sort!
  theirs.sort!
  | mine == theirs = Gate.Identical
  | _              =
    lost  = mine.iter!.find (item -> not theirs.contains item)
    found = theirs.iter!.find (item -> not mine.contains item)
    reason =
      | lost is Some item  = format "an item of the Rust before is missing after, or changed:\n{item}"
      | found is Some item = format "an item appears in the Rust after that was not there before:\n{item}"
      | _                  = "the Rust holds the same items in different numbers".to_string!
    Gate.Refused reason: reason

pub(crate) rust_items : &str -> Vec String
rust_items text =
  items : Vec String   = Vec.new!
  current : Vec (&str) = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.trim!.is_empty!                            = ()
    | line.starts_with "//!" or line.starts_with "#!" =
      items.push line.to_string!
      ()
    | _                                               =
      current.push line
      margin = not line.starts_with char.is_whitespace and not line.starts_with '#' and not line.starts_with "//"
      | margin and (line.ends_with ';' or line.ends_with '}') =
        items.push (current.join "\n")
        current = Vec.new!
  | not current.is_empty! = items.push (current.join "\n")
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
  | (0..mine.len!.max theirs.len!).find (k -> mine.get (*k) != theirs.get (*k)) is Some at =
    from = at.saturating_sub 6
    upto = (at + 6).min theirs.len!
    near = (theirs.get (from..upto)).map_or String.new! (part -> part.join " ")
    Gate.Refused
      reason: format "the Rust differs by more than bounds moved into a `where` clause, near `{near}`"
  | _                                                                                      = Gate.Identical

pub(crate) hoisted : &str -> Vec String
hoisted text =
  tokens : Vec String = (((rust_tokens text).into_iter!.filter (token -> not token.trim!.is_empty!)).map (token -> token.to_string!)).collect!
  out : Vec String = Vec.new!
  i = 0
  loop
    | not (i < tokens.len!) =
      break

    | tokens[i] == "fn" or tokens[i] == "impl" =
      i = signature tokens.as_slice! i $ out
      ()
    | _                                        =
      out.push tokens[i].clone!
      i += 1
  out

signature : &[String] -> usize -> &mut Vec String -> usize
signature tokens at out = 'done
  out.push tokens[at].clone!
  i = at + 1
  | tokens[at] == "fn" =
    | not (i < tokens.len!) or not is_identifier (&tokens[i]) =
      break 'done i
    out.push tokens[i].clone!
    i += 1
  names : Vec String      = Vec.new!
  predicates : Vec String = Vec.new!
  | i < tokens.len! and tokens[i] == "<" =
    close = matching_angle tokens i
    params = (split_tokens (&tokens[i + 1..close]) ",").into_iter!
    loop
      Some param = params.next! else break
      | param.first!.is_some_and (word -> word == "const") or (colon_at $ param.as_slice!).is_none! =
        names.push (param.join " ")
        ()
      | _                                                                                           =
        colon = (colon_at $ param.as_slice!).unwrap_or 0
        names.push (param[0..colon].join " ")
        predicates.extend (bounds_of (&param[0..colon]) $ &param[colon + 1..param.len!])
    i = close + 1

  | not names.is_empty! =
    out.push $ String.from "<"
    out.push (names.join ",")
    out.push $ String.from ">"
  depth : i32 = 0
  loop
    | not (i < tokens.len!) or depth == 0 and (tokens[i] == "{{" or tokens[i] == ";") =
      break

    | depth == 0 and tokens[i] == "where" =
      end = clause_end tokens $ i + 1
      clauses = (split_tokens (&tokens[i + 1..end]) ",").into_iter!
      loop
        Some clause = clauses.next! else break
        | (colon_at $ clause.as_slice!) is Some colon = predicates.extend (bounds_of (&clause[0..colon]) $ &clause[colon + 1..clause.len!])
      i = end
      ()
    | _                                   =
      depth += nesting tokens i
      out.push tokens[i].clone!
      i += 1
  predicates.sort!
  predicates.dedup!
  | not predicates.is_empty! =
    out.push $ String.from "where"
    out.push (predicates.join ",")
  i

nesting : &[String] -> usize -> i32
nesting tokens i =
  token = tokens[i].as_str!
  | token == "(" or token == "[" or token == "<"                                      = 1
  | token == ")" or token == "]" or token == ">" and (i == 0 or tokens[i - 1] != "-") = -1
  | _                                                                                 = 0

matching_angle : &[String] -> usize -> usize
matching_angle tokens open = 'done
  depth : i32 = 0
  i           = open
  loop
    | not (i < tokens.len!) =
      break 'done tokens.len!
    depth += nesting tokens i
    | depth == 0 =
      break 'done i
    i += 1

clause_end : &[String] -> usize -> usize
clause_end tokens start = 'done
  depth : i32 = 0
  i           = start
  loop
    | not (i < tokens.len!) or depth == 0 and (tokens[i] == "{{" or tokens[i] == ";") =
      break 'done i
    depth += nesting tokens i
    i += 1

split_tokens : &[String] -> &str -> Vec (Vec String)
split_tokens tokens separator =
  parts : Vec (Vec String) = Vec.new!
  current : Vec String = Vec.new!
  depth : i32 = 0
  i = 0
  loop
    | not (i < tokens.len!) =
      break

    | depth == 0 and tokens[i] == separator =
      | not current.is_empty! = parts.push current.clone!
      current = Vec.new!
      i += 1
      ()
    | _                                     =
      depth += nesting tokens i
      current.push tokens[i].clone!
      i += 1
  | not current.is_empty! = parts.push current
  parts

colon_at : &[String] -> Option usize
colon_at tokens = 'done
  depth : i32 = 0
  i           = 0
  loop
    | not (i < tokens.len!) =
      break 'done None
    lone = tokens[i] == ":" and (i == 0 or tokens[i - 1] != ":") and (i + 1 >= tokens.len! or tokens[i + 1] != ":")
    | depth == 0 and lone =
      break 'done Some i
    depth += nesting tokens i
    i += 1

bounds_of : &[String] -> &[String] -> Vec String
bounds_of name bounds =
  bound            = name.join " "
  out : Vec String = Vec.new!
  it = (split_tokens bounds "+").into_iter!
  loop
    Some one = it.next! else break
    written = one.join " "
    out.push $ format "{bound}:{written}"
  out
```

`apply` writes the migrated text over the file only when the gate passes.

```voltaic
pub apply : &Path -> &str -> Result Gate String
apply path migrated =
  shown    = path.display!.to_string!
  original = (std.fs.read_to_string path).map_err (e -> format "cannot read {shown}: {e}")
  verdict  = gate path (&original) migrated
  | not verdict.passed! = Ok verdict
  | _                   =
    ((std.fs.write path migrated).map_err (e -> format "cannot write {shown}: {e}"))?
    Ok verdict

test "recorded Rust forgives an inferred const fn and nothing else"
  recorded = "fn add(a: i32, b: i32) -> i32 {{\n    a + b\n}}\nconst fn kept() -> i32 {{\n    1\n}}\n"
  after    = "const fn add(a: i32, b: i32) -> i32 {{\n    a + b\n}}\nconst fn kept() -> i32 {{\n    1\n}}\n"
  assert_eq (recorded_view recorded after) recorded.to_string!
  changed = "const fn add(a: i32, b: i32) -> i32 {{\n    a - b\n}}\n"
  assert $ recorded_view recorded changed != recorded.to_string!

test "an unchanged file passes the gate"
  source = "twice : u64 -> u64\ntwice n = n + n\n"
  assert $ (gate (Path.new "probe.vlt") source source).passed!

test "a changed body fails the gate, and names the line"
  before = "twice : u64 -> u64\ntwice n = n + n\n"
  after  = "twice : u64 -> u64\ntwice n = n * 2\n"
  named =
    | gate (Path.new "probe.vlt") before after is Gate.Differs { line, .. } = line > 0
    | _                                                                     = false
  assert named

test "a spelling change with the same lowering passes"
  before = "pick : u64 -> u64\npick n = n.max 3\n"
  after  = "pick : u64 -> u64\npick n = .max 3 n\n"
  assert $ (gate (Path.new "probe.vlt") before after).passed!

test "the spelling the gate forgives stops at a string literal"
  assert_eq (normalised "f(a, b) {{ (x) }}") (normalised "f(a b) x")
  assert (normalised "println!(\"a {{{{n}}}}\");" != normalised "println!(\"a {{n}}\");") "a literal brace and a hole are two programs"
  assert $ normalised "say(\"a, b\");" != normalised "say(\"a b\");"
  assert_eq (normalised "g('\"', {{ 1 }})") (normalised "g('\"' 1)") "a quote in a character literal opens no string"
  assert_eq (normalised "h(\"a \\\" {{{{\", {{ 1 }})") (normalised "h(\"a \\\" {{{{\" 1)") "an escaped quote does not close one"

test "a recorded generation-one output stands in for an original the tree cannot read"
  source   = "twice : u64 -> u64\ntwice n = n + n\n"
  recorded = (transpile (Path.new "probe.vlt") source).expect "should transpile"
  assert $ (gate_recorded (Path.new "probe.vlt") (&recorded) source).passed!
  assert $ not (gate_recorded (Path.new "probe.vlt") "fn other() {{}}\n" source).passed!

test "only an unreadable original asks for the recorded output"
  before = "twice : u64 -> u64\ntwice n = n + n\n"
  assert $ (gate (Path.new "probe.vlt") "twice n = = =\n" before).original_unreadable!
  assert $ not (gate (Path.new "probe.vlt") before "twice n = = =\n").original_unreadable!

test "source the compiler cannot read is rejected, not compared"
  before = "twice : u64 -> u64\ntwice n = n + n\n"
  refused =
    | gate (Path.new "probe.vlt") before "twice n = = =\n" is Gate.Unreadable { side, .. } = side == Side.Migrated
    | _                                                                                    = false
  assert refused

test "a renamed local passes the alpha gate, and the same change fails the strict one"
  before  = "pick : u64 -> u64\npick n =\n  probe = n + 1\n  probe * 2\n"
  after   = "pick : u64 -> u64\npick n =\n  probe_renamed = n + 1\n  probe_renamed * 2\n"
  renames = [("probe".to_string!, "probe_renamed".to_string!)]
  assert $ (gate_alpha (&renames) (Path.new "probe.vlt") before after).passed!
  assert $ not (gate (Path.new "probe.vlt") before after).passed!

test "a use the rename missed fails the alpha gate"
  before  = "pick : u64 -> u64 -> u64\npick n probe =\n  probe_x = n + 1\n  probe_x * probe\n"
  after   = "pick : u64 -> u64 -> u64\npick n probe =\n  probe_y = n + 1\n  probe_x * probe\n"
  renames = [("probe_x".to_string!, "probe_y".to_string!)]
  assert $ not (gate_alpha (&renames) (Path.new "probe.vlt") before after).passed!

test "a rename onto a name the Rust already holds is refused before it is compared"
  before  = "pick : u64 -> u64 -> u64\npick n m =\n  k = n + 1\n  k * m\n"
  after   = "pick : u64 -> u64 -> u64\npick n m =\n  m = n + 1\n  m * m\n"
  renames = [("k".to_string!, "m".to_string!)]
  verdict = gate_alpha (&renames) (Path.new "probe.vlt") before after
  assert (verdict.explain!.contains "capture") "{verdict | ?}"

test "a rename map that is not one to one is refused"
  renames = [("a".to_string!, "c".to_string!), ("b".to_string!, "c".to_string!)]
  assert $ (alpha_identical (&renames) "let a = b;" "let c = c;").explain!.contains "one to one"

@cfg test
differs_at : Gate -> usize
differs_at verdict =
  | verdict is Gate.Differs { line, .. } = line
  | _                                    = 0

test "an undeclared difference fails the alpha gate at its line"
  renames = [("a".to_string!, "z".to_string!)]
  assert_eq (differs_at $ alpha_identical (&renames) "let a = 1;\nlet b = a;\n" "let z = 1;\nlet b = 2;\n") 2

@cfg test
wildcard_let : &str -> &str -> bool
wildcard_let was now = now.trim_start! == (format "let {was.trim_start!}")

test "a named difference passes where its predicate accepts the pair, and nowhere else"
  before = "fn f() {{\n    _ = g();\n    h();\n}}\n"
  after  = "fn f() {{\n    let _ = g();\n    h();\n}}\n"
  assert (named_difference wildcard_let before after).passed!
  changed = "fn f() {{\n    let _ = g();\n    k();\n}}\n"
  assert_eq (differs_at $ named_difference wildcard_let before changed) 3

test "the item set gate forgives order and nothing else"
  before = "struct A;\n\nimpl A {{\n    fn a() {{}}\n}}\n\nfn main() {{}}\n"
  after  = "struct A;\n\nfn main() {{}}\n\nimpl A {{\n    fn a() {{}}\n}}\n"
  assert $ (item_set before after).passed!
  changed = "struct A;\n\nfn main() {{}}\n\nimpl A {{\n    fn b() {{}}\n}}\n"
  assert $ not (item_set before changed).passed!
  assert $ not (item_set before "struct A;\n\nfn main() {{}}\n").passed!

test "bounds moved into the where clause read the same, and a changed bound does not"
  inline  = "fn f<T: Display + Clone, const N: usize>(x: T) -> String {{\n    x.to_string()\n}}\n"
  hoisted = "fn f<T, const N: usize>(x: T) -> String\nwhere\n    T: Clone,\n    T: Display,\n{{\n    x.to_string()\n}}\n"
  assert $ (bounds_hoisted inline hoisted).passed!
  assert $ not (compare inline hoisted).passed!
  weaker = "fn f<T, const N: usize>(x: T) -> String\nwhere\n    T: Display,\n{{\n    x.to_string()\n}}\n"
  assert $ not (bounds_hoisted inline weaker).passed!
  arrow   = "fn g<F: Fn(u8) -> u8>(f: F) -> u8 {{\n    f(1)\n}}\n"
  arrowed = "fn g<F>(f: F) -> u8\nwhere\n    F: Fn(u8) -> u8,\n{{\n    f(1)\n}}\n"
  assert (bounds_hoisted arrow arrowed).passed!
```
