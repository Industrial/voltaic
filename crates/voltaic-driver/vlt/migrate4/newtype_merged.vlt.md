# `newtype` and `errors` become `data`

[#522](<../../../../docs/141 - Names, Records and Declarations.md#35-the-migrator-rewrite>)
merges both declarations into `data`. A `newtype` is a one-field `data` with the layout
promise written as Rust's own attribute: `newtype Meters = Meters f64` becomes
`@repr transparent` above `data Meters f64`, after any attributes already there, with its
`pub` and field visibility kept. An `errors` block is a `data` whose variants end in their
message: the header's word changes, the first variant gains `=` and the rest `|`, and a
conversion row `from T as V "m"` is written `V from T "m"`. Both are syntactic, and the Rust
is unchanged, so the gate is `Identical`. The sidecar is not quite: a `data` publishes its
variants' fields, `Oops.0 field`, where an `errors` block published none, so the rewrite
names each merged `errors` type in `dropped`, and [`page`](page.vlt.md)'s sidecar gate
forgives exactly those field rows appearing after (`without_gained`).

`NEWTYPE` is the registry's entry and `newtype_rewrite` its run, which reads lines.
`newtype_line` rewrites one `newtype` declaration, which must fit its line; one whose
constructor is not named for its type, `newtype A = B T`, is refused as manual, because
`data A = B T` is an enum. `errors_block` rewrites an `errors` header and the rows indented
under it, and `error_row` one row; the alignment before a row's message closes up to one
space, which is the formatter's to lay out again.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub NEWTYPE : Rewrite = Rewrite
  name: "newtype"
  ticket: 522
  reads: Reads.Syntax
  gate: GateShape.Identical
  admits: &[]
  run: newtype_rewrite

newtype_rewrite : &Path -> &str -> Result Rewritten Refusal
newtype_rewrite _path text =
  lines : Vec (&str) = (text.split '\n').collect!
  out : Vec String = Vec.new!
  merged : Vec String = Vec.new!
  at = 0
  loop
    | not (at < lines.len!) =
      break
    line = lines[at]
    | newtype_line line at is Some written =
      out.extend written?
      at += 1
      ()
    | _                                    =
      | declares line "errors" is Some head =
        named = (head.rsplit ' ').next!.unwrap_or ""
        merged.push named.to_string!
        out.push head
        at = errors_block lines.as_slice! (at + 1) (indent_of line) $ out
        ()
      | _                                   =
        out.push line.to_string!
        at += 1
  Ok (Rewritten text: (out.join "\n") renames: Vec.new! dropped: merged manual: Vec.new!)

indent_of : &str -> usize
indent_of line = line.len! - line.trim_start!.len!

declares : &str -> &str -> Option String
declares line word =
  margin  = &line[0..indent_of line]
  trimmed = line.trim_start!
  shape   = visibility_of trimmed
  rest    = &trimmed[shape.len!..trimmed.len!]
  name    = rest.strip_prefix (&format "{word} ")
  | not name.chars!.next!.is_some_and char.is_uppercase or name.trim!.contains ' ' = None
  | _                                                                              = Some $ format "{margin}{shape}data {(name.trim!)}"

visibility_of : &str -> String
visibility_of trimmed =
  | trimmed.starts_with "pub(" = (trimmed.find ") ").map_or String.new! (close -> trimmed[0..close + 2].to_string!)
  | trimmed.starts_with "pub " = "pub ".to_string!
  | _                          = String.new!

newtype_line : &str -> usize -> Option (Result (Vec String) Refusal)
newtype_line line at = 'done
  margin   = &line[0..indent_of line]
  trimmed  = line.trim_start!
  shape    = visibility_of trimmed
  rest     = &trimmed[shape.len!..trimmed.len!]
  declared = rest.strip_prefix "newtype "
  Some pair = declared.split_once " = " else break 'done Some $ Err (Refusal
    line: Some $ at + 1
    reason: "manual: this `newtype` does not fit its line, so the rewrite cannot read its constructor".to_string!)
  name  = pair.0.split_whitespace!.next!.unwrap_or ""
  right = pair.1.trim!
  ctor  = right.split_whitespace!.next!.unwrap_or ""
  | ctor != name = Some $ Err (Refusal
    line: Some $ at + 1
    reason: format "manual: `newtype {name} = {ctor} …` names its constructor `{ctor}`, and `data {name} = {ctor} …` would be an enum; rename the constructor to `{name}`, or keep the enum on purpose")
  | _            =
    fields = right[ctor.len!..right.len!].trim!
    Some $ Ok $ [format "{margin}@repr transparent", format "{margin}{shape}data {name} {fields}"].to_vec!

errors_block : &[&str] -> usize -> usize -> &mut Vec String -> usize
errors_block lines from margin out =
  at    = from
  first = true
  loop
    | not (at < lines.len!) =
      break
    line    = lines[at]
    trimmed = line.trim!
    | trimmed.is_empty! or trimmed.starts_with "--" =
      out.push line.to_string!
      at += 1
      ()
    | _                                             =
      | indent_of line <= margin =
        break
      mark =
        | first = "="
        | _     = "|"
      out.push $ format "{(&line[0..indent_of line])}{mark} {(error_row trimmed)}"
      first = false
      at += 1
  at

error_row : &str -> String
error_row row =
  | row.find '"' is Some quote =
    head = row[0..quote].trim!
    message = &row[quote..row.len!]
    words : Vec (&str) = head.split_whitespace!.collect!
    spelled =
      | head.strip_prefix "from " is Some rest and rest.rfind " as " is Some split =
        ty      = rest[0..split].trim!
        variant = rest[split + 4..rest.len!].trim!
        format "{variant} from {ty}"
      | _                                                                          = words.join " "
    format "{spelled} {message}"
  | _                          = row.to_string!
```
