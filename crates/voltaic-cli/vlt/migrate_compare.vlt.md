# The readings a migration's Rust is compared under

[`compared`](migrate_command.vlt.md) passes a rewrite whose generated Rust differs from the
original's in one of three harmless ways, and these are the readings that make them equal.
`compounded` rewrites each `x = x op v` to `x op= v`, through `compound_line` and
`compound_with`, which leave a line alone when the operator would bind differently;
`compounded_alike` and `recorded_alike` compare two sources, or a recorded Rust and a source,
under it. `regrouped` sorts the lines inside `impl` blocks, so two blocks for one target read
as one, and `uncommented` drops comment lines.

```voltaic
import std.path.Path

pub(crate) compounded_alike : &Path -> &str -> &str -> bool
compounded_alike path original migrated =
  | voltaic_driver.transpile path original is Ok before =
    | voltaic_driver.transpile path migrated is Ok after = compounded (&before) == compounded (&after)
    | _                                                  = false
  | _                                                   = false

pub(crate) recorded_alike : &Path -> &str -> &str -> bool
recorded_alike path recorded migrated =
  | voltaic_driver.transpile path migrated is Ok after = compounded recorded == compounded (&after)
  | _                                                  = false

pub(crate) compounded : &str -> String
compounded text =
  lines : Vec String = (text.lines!.map compound_line).collect!
  lines.join "\n"

compound_line : &str -> String
compound_line line =
  trimmed = line.trim_start!
  indent  = (line.split_at (line.len! - trimmed.len!)).0
  | trimmed.split_once " = " is Some pair =
    place = pair.0
    rest  = pair.1
    | place.contains ' ' = line.to_string!
    | _                  =
      ops   = ["+", "-", "*", "/", "%", "^", "&", "|", "<<", ">>"]
      found = ops.iter!.find_map (op -> compound_with indent place rest op)
      found.unwrap_or line.to_string!
  | _                                     = line.to_string!

compound_with : &str -> &str -> &str -> &str -> Option String
compound_with indent place rest op =
  prefix = format "{place} {op} "
  weak   = [" + ", " - ", " << ", " >> ", " & ", " | ", " ^ ", " == ", " != ", " < ", " > ", " <= ", " >= ", " && ", " || ", " as "]
  strong = [" * ", " / ", " % "]
  | rest.strip_prefix prefix.as_str! is Some tail =
    | weak.iter!.any (bar -> tail.contains bar) or (op == "*" or op == "/" or op == "%") and strong.iter!.any (bar -> tail.contains bar) = None
    | _                                                                                                                                  = Some $ format "{indent}{place} {op}= {tail}"
  | _                                             = None

pub(crate) regrouped : &str -> Vec String
regrouped text =
  kept : Vec String = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.trim!.is_empty! or line.trim_start!.starts_with "//" or line == "}}" or line.starts_with "impl " and line.ends_with '{' = ()
    | _                                                                                                                            =
      kept.push line.to_string!
      ()
  kept.sort!
  kept

pub(crate) uncommented : &str -> String
uncommented text =
  kept : Vec (&str) = (text.lines!.filter (line -> not line.trim_start!.starts_with "//")).collect!
  kept.join "\n"
```
