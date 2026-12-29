# `voltaic migrate --propagate`

`propagate_command` moves a file to implicit error propagation. Under
`@!voltaic::propagate` a fallible call propagates its error without a written `?`, and a
call whose `Result` is the value wanted is marked with `~` instead. The pass marks the
calls that need `~`, drops the `?` that became redundant, and adds the attribute when it
drops any, each step kept only when the file still builds to the same Rust. It is one
of the migrator's passes ([`docs/MIGRATION.md` §3.11](<../../../docs/MIGRATION.md#311-voltaic-2--3-289-321>)).
Its input is 3.x, so it builds every file under `PropagationReading`, the reading in which
only a file carrying the attribute propagates, since from 4.0 every file does.

```voltaic
import voltaic_driver.gate_with

import crate.migrate_command.replace

pub(crate) propagate_command : &[PathBuf] -> bool -> Result () String
propagate_command files dry_run =
  _reading = voltaic_lattice.PropagationReading.enter!
  added    = 0
  kept     = 0
  dropped  = 0
  stayed   = 0
  it = files.iter!
  loop
    Some path = it.next! else break
    shown  = path.display!.to_string!
    source = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
    result = reified path $ &source
    added += result.1
    kept += result.2
    dropped += result.3
    stayed += result.4
    gone    = result.1
    held    = result.2
    removed = result.3
    left    = result.4
    print "{shown}: {gone} calls reified with `~`, {held} kept, {removed} `?` dropped, {left} `?` kept"
    | not dry_run and result.1 + result.3 > 0 =
      (replace path (&result.0))?
      | (crate.sig_command.sidecar_path path).exists! = crate.sig_command.write_sidecar path
  print "{added} calls reified with `~`, {kept} kept, {dropped} `?` dropped, {stayed} `?` kept"
  | dry_run = print "dry run: nothing was written"
  Ok ()
```

`reified` drives one file. It asks the driver which calls need marking and which `?`
can go. A file that is already armed and has no chained `?` left is not marked again.
In an unarmed file, dropping `?` adds the attribute only when every call that needs `~` has it; otherwise the drops are undone
rather than leave the file half migrated. `chained` recognises a call whose error is
converted before it propagates, which keeps its marking.

```voltaic
pub(crate) reified : &Path -> &str -> (String, usize, usize, usize, usize)
reified path source =
  | voltaic_parser.parse_source source is Ok program =
    edits   = voltaic_driver.propagation_edits (&program) path
    armed   = source.lines!.any (l -> l.trim! == "@!voltaic::propagate" or l.trim! == "#![voltaic::propagate]")
    settled = armed and not edits.drops.iter!.any (s -> s.1 > s.0 and chained (&source[s.0..s.1]))
    marked =
      | settled = (source.to_string!, 0)
      | _       = marking path source edits.marks armed
    result = dropping path marked.0.as_str! marked.1
    | not armed and result.3 > 0 and result.2 == 0 = (format "@!voltaic::propagate\n\n{result.0}", result.1, result.2, result.3, result.4)
    | not armed and result.3 > 0                   = (marked.0, marked.1, result.2, 0, result.4 + result.3)
    | _                                            = result
  | _                                                = (source.to_string!, 0, 0, 0, 0)

chained : &str -> bool
chained text = text.starts_with "std::fs::" or text.contains ".map_err" or text.contains ".ok_or" or text.contains ".ok ()"
```

`marking` writes `~` at every site at once and keeps the result when the gate passes;
otherwise it tries each site alone, bare and then parenthesised. `dropping` does the
same for each trailing `?`, against the file with the attribute added, and `cut` and
`spelled` are the two text edits.

```voltaic
marking : &Path -> &str -> Vec (usize, usize) -> bool -> (String, usize)
marking path source found armed =
  sites : Vec (usize, usize) = found
  | armed =
    sites = (sites.iter!.filter (s -> chained $ &source[s.0..s.1])).copied!.collect!
  sites.reverse!
  | sites.is_empty! = (source.to_string!, 0)
  | _               =
    all = source.to_string!
    it = sites.iter!
    loop
      Some site = it.next! else break
      all = spelled all.as_str! site.0 site.1 false
    | armed                                          = (all, sites.len!)
    | tried path source all.as_str! is Some accepted = (accepted, sites.len!)
    | _                                              =
      text  = source.to_string!
      added = 0
      walk = sites.iter!
      loop
        Some site = walk.next! else break
        plain   = spelled text.as_str! site.0 site.1 false
        wrapped = spelled text.as_str! site.0 site.1 true
        | (tried path text.as_str! $ plain.as_str!).is_some!   =
          text = plain
          added += 1
          ()
        | (tried path text.as_str! $ wrapped.as_str!).is_some! =
          text = wrapped
          added += 1
          ()
      (text, added)

dropping : &Path -> &str -> usize -> (String, usize, usize, usize, usize)
dropping path text added =
  | voltaic_parser.parse_source text is Ok program =
    edits = voltaic_driver.propagation_edits (&program) path
    sites : Vec (usize, usize) = (edits.drops.iter!.filter (s -> s.1 > s.0 and &text[s.1 - 1..s.1] == "?")).copied!.collect!
    sites.sort_by_key (s -> s.1)
    sites.reverse!
    uncovered = edits.marks.len!
    | sites.is_empty! = (text.to_string!, added, uncovered, 0, 0)
    | _               =
      all = text.to_string!
      it = sites.iter!
      loop
        Some site = it.next! else break
        all = cut all.as_str! site.0 site.1 true
      | tried_on path text all.as_str! is Some accepted = (accepted, added, uncovered, sites.len!, 0)
      | _                                               =
        now     = text.to_string!
        dropped = 0
        stayed  = 0
        walk = sites.iter!
        loop
          Some site = walk.next! else break
          bare  = cut now.as_str! site.0 site.1 true
          plain = cut now.as_str! site.0 site.1 false
          | (tried_on path text $ bare.as_str!).is_some!  =
            now = bare
            dropped += 1
            ()
          | (tried_on path text $ plain.as_str!).is_some! =
            now = plain
            dropped += 1
            ()
          | _                                             =
            stayed += 1
        (now, added, uncovered, dropped, stayed)
  | _                                              = (text.to_string!, added, 0, 0, 0)

cut : &str -> usize -> usize -> bool -> String
cut text start end unwrap =
  | unwrap and &text[start..start + 1] == "(" and &text[end - 2..end - 1] == ")" =
    head  = &text[0..start]
    inner = &text[start + 1..end - 2]
    tail  = &text[end..text.len!]
    format "{head}{inner}{tail}"
  | _                                                                            =
    head = &text[0..end - 1]
    tail = &text[end..text.len!]
    format "{head}{tail}"

spelled : &str -> usize -> usize -> bool -> String
spelled text start end wrapped =
  head = &text[0..start]
  call = &text[start..end]
  tail = &text[end..text.len!]
  | wrapped = format "{head}~({call}){tail}"
  | _       = format "{head}~{call}{tail}"
```

`tried` and `tried_on` format a trial and run the migration gate on it, the second with
the attribute prepended.

```voltaic
tried : &Path -> &str -> &str -> Option String
tried path before trial =
  | voltaic_parser.parse_source trial is Ok program =
    formatted = voltaic_fmt.format (&program) trial
    | (gate_with false path before formatted.as_str!).passed! = Some formatted
    | _                                                       = None
  | _                                               = None

tried_on : &Path -> &str -> &str -> Option String
tried_on path before trial =
  | voltaic_parser.parse_source trial is Ok program =
    formatted = voltaic_fmt.format (&program) trial
    armed     = format "@!voltaic::propagate\n{trial}"
    | (gate_with false path before armed.as_str!).passed! = Some formatted
    | _                                                   = None
  | _                                               = None
```
