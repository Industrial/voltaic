# The migration gate

`voltaic migrate` rewrites source text, and a rewrite is accepted only if the program
still means the same. The test is the generated Rust: the file before and the file
after must build to the same text. [doc 101, The Generation Migrator](<../../../docs/101 - 103 - The Generation Migrator.md>) is the design.

`transpile` builds one source to Rust for the comparison. It accepts the retired
receiver spelling and ignores the refusal for a retired `instance` header, since the
file before the migration is expected to have both.

```voltaic
@!voltaic::propagate

import std::path::Path

import crate::check::diagnose

pub transpile : &Path -> &str -> Result String (Vec Diagnostic)
transpile path text =
  mut program = (voltaic_parser::parse_source_accepting_self text).map_err (\failure -> diagnose path text (&failure))
  analysis = crate::annotate::analyse_at (&mut program) path
  mut open : Vec crate::annotate::Unresolved = Vec::new ()
  mut it = analysis.open.iter ()
  loop
    Some one = it.next () else break
    | one.name != crate::annotate::RETIRED_HEADER || one.code != voltaic_diag::Code::RetiredSpelling = open.push (one.clone ())
  | !open.is_empty () =
    return Err $ crate::annotate::refusals path text (open.as_slice ())
  shown   = path.display ().to_string ()
  scope   = voltaic_emit::MethodScope::enter $ voltaic_emit::MethodTable::from_spans $ analysis.methods.as_slice ()
  emitted = voltaic_emit::emit_with_map (&program) text (&shown)
  drop scope
  Ok emitted.0
```

A `Gate` is the verdict: identical, different at a line, or one side does not compile.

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
  | transpile path migrated is Ok after     = compare_with strict recorded $ &after
```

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
```
