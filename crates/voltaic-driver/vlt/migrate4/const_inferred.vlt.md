# Deleting the written `const`

[#521](<../../../../docs/140 - 141 - What Is Implicit.md#104-the-migrator>) infers `const fn`
for a private, pure, total function, so a `const` marker on such a function's signature
says nothing the compiler does not already know. This rewrite deletes it where the Rust
stays the same, which is exactly where inference agrees
([doc 140 §10.4](<../../../../docs/140 - 141 - What Is Implicit.md#104-the-migrator>)). A
marker inference does not reproduce stays, and so does every marker on a published
function, whose Rust would lose `const` under Q15. The value half is the same edit: a
module-scope `const NAME : T = v` becomes `NAME : T = v`, which is a `const` too, so the
Rust stays the same; one of an interior-mutable type is refused by `VLT0150` once
unmarked, so the gate keeps its keyword. A visibility ahead of the keyword stays where it
is, `pub(crate) const LIMIT : u32 = 3` becoming `pub(crate) LIMIT : u32 = 3` (#521). A
constant that fills a class's associated constant, `const SIDES Square : u32 = 4`, becomes
`SIDES Square = 4`, its type the class's; an inherent one, `const CORNERS Square : u32 = 4`,
has no type to take once unmarked and keeps its keyword, as does a class's requirement
`const SIDES : u32`, which unmarked would be a method. Only a line that starts with the
keyword or a visibility, or a signature's ` : const `, is read, so a raw borrow in a body,
`&raw const n`, is never touched.

`CONST_INFERRED` is the registry's entry, gated `Identical`, and `const_rewrite` its run.
`const_marked` lists the private signatures written `name : const T` and the lines written
`const NAME : T = v` or `const NAME Type : T = v`, each after any visibility
(`visibility`); `kept_deletions` deletes the keyword from all of them at once when
that keeps the Rust, and otherwise one at a time.

```voltaic
import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate.migrate.transpile

pub CONST_INFERRED : Rewrite = Rewrite
  name: "const"
  ticket: 521
  reads: Reads.Row
  gate: GateShape.Identical
  admits: &[]
  run: const_rewrite

const_rewrite : &Path -> &str -> Result Rewritten Refusal
const_rewrite path text = 'done
  Ok was = transpile path text else break 'done Err (Refusal
    line: None
    reason: "the file does not build, so no deletion can be held to its Rust".to_string!)
  lines : Vec String = ((text.split '\n').map (l -> l.to_string!)).collect!
  found = const_marked $ lines.as_slice!
  Ok (Rewritten
    text: kept_deletions path lines.as_slice! found.as_slice! $ &was
    renames: Vec.new!
    dropped: Vec.new!
    manual: Vec.new!)

kept_deletions : &Path -> &[String] -> &[usize] -> &String -> String
kept_deletions path lines found was =
  all = unmarked lines found
  | same path all was = all
  | _                 =
    kept : Vec usize = Vec.new!
    it = found.iter!
    loop
      Some at = it.next! else break
      mut trial = kept.clone!
      trial.push (*at)
      | same path (&unmarked lines trial.as_slice!) was =
        kept = trial
    unmarked lines $ kept.as_slice!

same : &Path -> &str -> &String -> bool
same path text was = (transpile path text).is_ok_and (built -> &built == was)

unmarked : &[String] -> &[usize] -> String
unmarked lines at =
  out : Vec String = Vec.new!
  it = lines.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | at.contains (&pair.0) = out.push (unconst $ pair.1.as_str!)
    | _                     = out.push pair.1.clone!
  out.join "\n"

unconst : &str -> String
unconst line =
  shown = visibility line
  rest  = &line[shown.len!..line.len!]
  | rest.strip_prefix "const " is Some after =
    | receiver_value after is Some (head, value) = format "{shown}{head} = {value}"
    | _                                          = format "{shown}{after}"
  | _                                        = line.replacen " : const " " : " 1

visibility : &str -> &str
visibility line = 'done
  | not line.starts_with "pub" = ""
  | line.starts_with "pub "    = &line[0..4]
  | line.starts_with "pub("    =
    Some close = line.find ") " else break 'done ""
    &line[0..close + 2]
  | _                          = ""

named : &str -> bool
named text = not text.is_empty! and text.chars!.all (c -> c.is_alphanumeric! or c == '_')

receiver_value : &str -> Option (&str, &str)
receiver_value after = 'done
  Some halves = after.split_once " : " else break 'done None
  Some words = halves.0.split_once ' ' else break 'done None
  Some value = halves.1.split_once " = " else break 'done None
  | named words.0 and named words.1 and words.1.chars!.next!.is_some_and (c -> c.is_uppercase!) = Some (halves.0, value.1)
  | _                                                                                           = None

written_value : &str -> bool
written_value line = 'done
  Some rest = line[(visibility line).len!..line.len!].strip_prefix "const " else break 'done false
  | (receiver_value rest).is_some!       = true
  | rest.split_once " : " is Some halves = named halves.0 and halves.1.contains " = "
  | _                                    = false

const_marked : &[String] -> Vec usize
const_marked lines =
  found : Vec usize = Vec.new!
  it = lines.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | written_value $ pair.1.as_str!               = found.push pair.0
    | pair.1.split_once " : const " is Some halves =
      head = &halves.0[(visibility halves.0).len!..halves.0.len!]
      | named head and head.chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_') = found.push pair.0
  found
```
