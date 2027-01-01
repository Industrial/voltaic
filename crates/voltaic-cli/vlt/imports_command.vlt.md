# `voltaic migrate --imports`

`imports_command` removes the import names a file no longer needs. A name is removed
only when the file still builds to the same Rust without it, which the driver's
migration gate decides, so the result is a file that means what it meant. Each file
reports how many names went and how many stayed, and a file that changed has its
sidecar rewritten when it has one. `--dry-run` writes nothing.

```voltaic
import voltaic_driver.gate_with

import crate.migrate_command.replace

pub(crate) imports_command : &[PathBuf] -> bool -> Result () String
imports_command files dry_run =
  removed = 0
  kept    = 0
  it = files.iter!
  loop
    Some path = it.next! else break
    shown  = path.display!.to_string!
    source = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
    result = thinned path $ &source
    removed += result.1
    kept += result.2
    gone = result.1
    held = result.2
    print "{shown}: {gone} import names removed, {held} kept"
    | not dry_run and result.1 > 0 =
      (replace path (&result.0))?
      | (crate.sig_command.sidecar_path path).exists! = crate.sig_command.write_sidecar path
  print "{removed} import names removed, {kept} kept"
  | dry_run = print "dry run: nothing was written"
  Ok ()
```

`thinned` walks a file's imports one at a time. For each name that begins with a capital
letter and is not spelled inside a `rust` block or a macro's arguments, it tries the
file without that name and keeps the removal when `tried` accepts it. `tried` parses and
formats the trial and runs the gate against the text before it.

```voltaic
pub(crate) thinned : &Path -> &str -> (String, usize, usize)
thinned path source =
  text    = source.to_string!
  removed = 0
  kept    = 0
  nth     = 0
  loop
    Some line = nth_import text.as_str! nth else break
    parts = split_import $ line.as_str!
    | parts.1.is_empty! =
      kept += 1
      nth += 1
      ()
    | _                 =
      mut left = parts.1.clone!
      mut j    = 0
      loop
        | j >= left.len!                                                                         =
          break
        | not first_upper left[j].as_str! or spelled_in_opaque_text text.as_str! left[j].as_str! =
          kept += 1
          j += 1
          ()
        | _                                                                                      =
          skip = j
          rest : Vec String = ((left.iter!.enumerate!.filter (p -> p.0 != skip)).map (p -> p.1.clone!)).collect!
          trial = trial_text text.as_str! nth parts.0.as_str! rest.as_slice! parts.2
          | tried path text.as_str! trial.as_str! is Some accepted =
            text = accepted
            left = rest
            removed += 1
            ()
          | _                                                      =
            kept += 1
            j += 1
      | left.is_empty! = ()
      | _              =
        nth += 1
  (text, removed, kept)

tried : &Path -> &str -> &str -> Option String
tried path before trial =
  | voltaic_parser.parse_source trial is Ok program =
    formatted = voltaic_fmt.format (&program) trial
    | (gate_with false path before formatted.as_str!).passed! = Some formatted
    | _                                                       = None
  | _                                               = None
```

`spelled_in_opaque_text` is true when a name appears where the gate cannot see a use:
inside a `rust """` block or on a line with a macro call. `first_upper` picks the type
and constructor names that are candidates.

```voltaic
spelled_in_opaque_text : &str -> &str -> bool
spelled_in_opaque_text text name =
  inside = false
  found  = false
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.trim!.starts_with "rust \"\"\""                                                                                                                                   =
      inside = true
      ()
    | inside and line.trim! == "\"\"\""                                                                                                                                      =
      inside = false
      ()
    | (inside or line.contains "!(" or line.contains "!{{" or line.contains "![") and (line.split ((c : char) -> not (c.is_alphanumeric! or c == '_'))).any (w -> w == name) =
      found = true
      break
  found

first_upper : &str -> bool
first_upper word = word.chars!.next!.is_some_and (c -> c.is_ascii_uppercase!)
```

`nth_import`, `split_import`, `trial_text` and `import_line` read and rewrite the import
lines as text. `split_import` declines a glob, an alias, `self` or nested braces, so such
an import is kept as written.

```voltaic
nth_import : &str -> usize -> Option String
nth_import text n =
  found = (text.lines!.filter (l -> l.starts_with "import ")).nth n
  found.map (l -> l.to_string!)

split_import : &str -> (String, Vec String, bool)
split_import line =
  body = (line.trim_start_matches "import ").trim!
  none : Vec String = Vec.new!
  | body.contains '*' or body.contains " as " or body.contains "self" or (body.matches '{').count! > 1 = (String.new!, none, false)
  | body.find '{' is Some open                                                                         =
    | not body.ends_with '}' = (String.new!, none, false)
    | _                      =
      inner = (body.split_at (open + 1)).1.trim_end_matches '}'
      entries : Vec String = (((inner.split ',').map (e -> e.trim!.to_string!)).filter (e -> not e.is_empty!)).collect!
      ((body.split_at open).0.to_string!, entries, true)
  | body.rsplit_once "::" is Some pair                                                                 = (format "{pair.0}::", vec $ pair.1.to_string!, false)
  | _                                                                                                  = (String.new!, none, false)

trial_text : &str -> usize -> &str -> &[String] -> bool -> String
trial_text text nth prefix rest braced =
  out : Vec String = Vec.new!
  seen             = 0
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.starts_with "import " =
      at = seen
      seen += 1
      | at == nth and not rest.is_empty! = out.push $ import_line prefix rest braced
      | at == nth                        = ()
      | _                                = out.push $ line.to_string!
    | _                          = out.push $ line.to_string!
  joined = out.join "\n"
  format "{joined}\n"

import_line : &str -> &[String] -> bool -> String
import_line prefix rest braced =
  | braced =
    names = rest.join ", "
    format "import {prefix}{{{names}}}"
  | _      = format "import {prefix}{rest[0]}"
```
