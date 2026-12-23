# `voltaic migrate --imports`

`imports_command` removes the import names a file no longer needs. A name is removed
only when the file still builds to the same Rust without it, which the driver's
migration gate decides, so the result is a file that means what it meant. Each file
reports how many names went and how many stayed, and a file that changed has its
sidecar rewritten when it has one. `--dry-run` writes nothing.

```voltaic
@!voltaic::propagate

import voltaic_driver::gate_with

import crate::migrate_command::replace

pub(crate) imports_command : &[PathBuf] -> bool -> Result () String
imports_command files dry_run =
  mut removed = 0
  mut kept    = 0
  mut it = files.iter ()
  loop
    Some path = it.next () else break
    shown  = path.display ().to_string ()
    source = (std::fs::read_to_string path).map_err (\e -> format! \-> "error: cannot read {shown}: {e}")
    result = thinned path $ &source
    removed += result.1
    kept += result.2
    gone = result.1
    held = result.2
    println! \-> "{shown}: {gone} import names removed, {held} kept"
    | !dry_run && result.1 > 0 =
      (replace path (&result.0))?
      | (crate::sig_command::sidecar_path path).exists () = crate::sig_command::write_sidecar path
  println! \-> "{removed} import names removed, {kept} kept"
  | dry_run = println! \-> "dry run: nothing was written"
  Ok ()
```

`thinned` walks a file's imports one at a time. For each name that begins with a capital
letter and is not spelled inside a `rust` block or a macro's arguments, it tries the
file without that name and keeps the removal when `tried` accepts it. `tried` parses and
formats the trial and runs the gate against the text before it.

```voltaic
pub(crate) thinned : &Path -> &str -> (String, usize, usize)
thinned path source =
  mut text    = source.to_string ()
  mut removed = 0
  mut kept    = 0
  mut nth     = 0
  loop
    Some line = nth_import (text.as_str ()) nth else break
    parts = split_import $ line.as_str ()
    | parts.1.is_empty () =
      kept += 1
      nth += 1
      continue
    mut left = parts.1.clone ()
    mut j    = 0
    loop
      | j >= left.len ()                                                                                =
        break
      | !first_upper (left[j].as_str ()) || spelled_in_opaque_text (text.as_str ()) (left[j].as_str ()) =
        kept += 1
        j += 1
        continue
      skip = j
      rest : Vec String = ((left.iter ().enumerate ().filter (\p -> p.0 != skip)).map (\p -> p.1.clone ())).collect ()
      trial = trial_text (text.as_str ()) nth (parts.0.as_str ()) (rest.as_slice ()) parts.2
      | tried path (text.as_str ()) (trial.as_str ()) is Some accepted =
        text := accepted
        left := rest
        removed += 1
        continue
      kept += 1
      j += 1
    | left.is_empty () =
      continue
    nth += 1
  (text, removed, kept)

tried : &Path -> &str -> &str -> Option String
tried path before trial =
  Ok program = voltaic_parser::parse_source trial else return None
  formatted = voltaic_fmt::format (&program) trial
  | (gate_with false path before (formatted.as_str ())).passed () =
    return Some formatted
  None
```

`spelled_in_opaque_text` is true when a name appears where the gate cannot see a use:
inside a `rust """` block or on a line with a macro call. `first_upper` picks the type
and constructor names that are candidates.

```voltaic
spelled_in_opaque_text : &str -> &str -> bool
spelled_in_opaque_text text name =
  mut inside = false
  mut it = text.lines ()
  loop
    Some line = it.next () else break
    | line.trim ().starts_with "rust \"\"\""                                                                                                                               =
      inside := true
      continue
    | inside && line.trim () == "\"\"\""                                                                                                                                   =
      inside := false
      continue
    | (inside || line.contains "!(" || line.contains "!{{" || line.contains "![") && (line.split (\c : char -> !(c.is_alphanumeric () || c == '_'))).any (\w -> w == name) =
      return true
  false

first_upper : &str -> bool
first_upper word = word.chars ().next ().is_some_and (\c -> c.is_ascii_uppercase ())
```

`nth_import`, `split_import`, `trial_text` and `import_line` read and rewrite the import
lines as text. `split_import` declines a glob, an alias, `self` or nested braces, so such
an import is kept as written.

```voltaic
nth_import : &str -> usize -> Option String
nth_import text n =
  found = (text.lines ().filter (\l -> l.starts_with "import ")).nth n
  found.map (\l -> l.to_string ())

split_import : &str -> (String, Vec String, bool)
split_import line =
  body = (line.trim_start_matches "import ").trim ()
  none : Vec String = Vec::new ()
  | body.contains '*' || body.contains " as " || body.contains "self" || (body.matches '{').count () > 1 =
    return (String::new (), none, false)
  | body.find '{' is Some open                                                                           =
    | !body.ends_with '}' =
      return (String::new (), none, false)
    inner = (body.split_at (open + 1)).1.trim_end_matches '}'
    entries : Vec String = (((inner.split ',').map (\e -> e.trim ().to_string ())).filter (\e -> !e.is_empty ())).collect ()
    return ((body.split_at open).0.to_string (), entries, true)
  | body.rsplit_once "::" is Some pair                                                                   =
    return (format! \-> "{pair.0}::", vec! \-> pair.1.to_string (), false)
  (String::new (), none, false)

trial_text : &str -> usize -> &str -> &[String] -> bool -> String
trial_text text nth prefix rest braced =
  mut out : Vec String = Vec::new ()
  mut seen             = 0
  mut it = text.lines ()
  loop
    Some line = it.next () else break
    | line.starts_with "import " =
      at = seen
      seen += 1
      | at == nth =
        | !rest.is_empty () = out.push $ import_line prefix rest braced
        continue
    out.push $ line.to_string ()
  joined = out.join "\n"
  format! \-> "{joined}\n"

import_line : &str -> &[String] -> bool -> String
import_line prefix rest braced =
  | braced =
    names = rest.join ", "
    return format! \-> "import {prefix}{{{names}}}"
  format! \-> "import {prefix}{rest[0]}"
```
