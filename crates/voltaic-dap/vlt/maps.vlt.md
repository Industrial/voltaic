# Source maps for a session

Every translation the proxy makes is a question about a source map: which generated
line holds this Voltaic line, and which Voltaic line does this generated line come
from. This module finds the map for a file, in either direction, and answers those
questions. The maps themselves are the per-line `.vrs.map` and `.rs.map` files that
`voltaic build` and `voltaic gen` write, read with `voltaic_diag::parse_map`.

Where a map is looked for, and which of several candidates wins, is
[doc 127 §4.5](<../../../docs/127 - 129 - Source Debugging.md#45-finding-the-maps>).

```voltaic
import std.collections.HashMap
import std.path.{Component, Path, PathBuf}
import std.time.SystemTime

import voltaic_diag.{SourceMap, parse_map}
```

A search below a root stops eight directories down.

```voltaic
pub MAX_DEPTH : usize = 8
```

A `Mapped` is one Voltaic file paired with the Rust generated from it and the map
between them. Its three members are the line questions:

- `placed` takes a Voltaic line and gives the generated line to break on, with the
  Voltaic line that breakpoint really lands on. A line with no code of its own moves
  to the next line that has some
  ([§4.1](<../../../docs/127 - 129 - Source Debugging.md#41-breakpoints>));
- `line_of` takes a generated line and gives its Voltaic line, falling back to the
  nearest mapped line above, which is where a closing brace belongs;
- `lines_between` lists the Voltaic lines in a range that have code, for
  `breakpointLocations`.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Mapped
  pub source    PathBuf
  pub generated PathBuf
  pub map       SourceMap

  pub placed : &Self -> usize -> Option (usize, usize)
  placed line =
    best : Option (usize, usize) = None
    each = (1..=map.len!).into_iter!
    loop
      Some n = each.next! else break
      | map.origin n is Some o and o.src_line >= line and best.is_none_or (b -> o.src_line < b.1) =
        best = Some (n, o.src_line)
    best

  pub line_of : &Self -> usize -> Option usize
  line_of generated_line =
    n = generated_line.min map.len!
    loop
      | n == 0                      =
        break None
      | map.origin n is Some o =
        break Some o.src_line
      n -= 1

  pub lines_between : &Self -> usize -> usize -> Vec usize
  lines_between first last =
    found : Vec usize = Vec.new!
    each = (1..=map.len!).into_iter!
    loop
      Some n = each.next! else break
      | map.origin n is Some o and o.src_line >= first and o.src_line <= last and not found.contains (&o.src_line) = found.push o.src_line
    found.sort!
    found
```

`Maps` is the session's cache. `for_source` starts from a Voltaic path, which is what
a breakpoint request names, and `for_generated` starts from a generated path, which
is what a stack frame names. A generated file's map is the file's own name with
`.map` added, so that direction is a single read, and a miss is remembered too.

Finding the map of a Voltaic file takes a search, in `find_source`: first beside the
file, then below every root added with `add_root`. The newest map that `describes`
the file wins, since an old build can leave a stale one behind.

```voltaic
@derive Debug Clone Default
pub data Maps
  roots     (Vec PathBuf)
  sources   (HashMap PathBuf PathBuf)
  generated (HashMap PathBuf (Option Mapped))

  pub add_root : &mut Self -> &Path -> ()
  add_root root =
    owned = canonical root
    | not roots.contains (&owned) = roots.push owned

  pub for_source : &mut Self -> &Path -> Option Mapped
  for_source path =
    wanted = canonical path
    | sources.get (&wanted) is Some known and known.is_file! =
      cached = known.clone!
      ~load (&cached) $ &wanted
    | _                                                           =
      found = it.find_source (&wanted)
      sources.insert wanted.clone! found.clone!
      ~load (&found) $ &wanted

  pub for_generated : &mut Self -> &Path -> Option Mapped
  for_generated path =
    | generated.get path is Some known = known.clone!
    | _                                     =
      found = ~it.load_generated path
      generated.insert path.to_path_buf! found.clone!
      found

  load_generated : &Self -> &Path -> Option Mapped
  load_generated path =
    map_path = with_suffix path ".map"
    text     = (std.fs.read_to_string $ &map_path).ok!
    map      = (parse_map $ &text).ok!
    written  = PathBuf.from $ &map.source_path
    base     = map_path.parent!?
    source   = it.resolve (&written) base
    Some (Mapped source: source generated: path.to_path_buf! map: map)

  resolve : &Self -> &Path -> &Path -> PathBuf
  resolve written base = 'done
    | written.is_absolute! = canonical written
    | _                    =
      bases : Vec PathBuf = vec $ base.to_path_buf!
      bases.extend (roots.iter!.cloned!)
      each = bases.into_iter!
      loop
        Some dir = each.next! else break
        joined = dir.join written
        | joined.is_file! =
          break 'done canonical $ &joined
      canonical written

  find_source : &Self -> &Path -> Option PathBuf
  find_source wanted = 'done
    file            = wanted.file_name!?
    name            = file.to_str!?
    stem            = ((name.strip_suffix ".vlt.md").or_else (-> name.strip_suffix ".vlt"))?
    emitted         = format "{stem}.vrs.map"
    generated_local = format "{stem}.rs.map"
    names           = vec emitted generated_local
    dir             = wanted.parent!?
    siblings = names.iter!
    loop
      Some one = siblings.next! else break
      beside = dir.join one
      | describes (&beside) wanted =
        break 'done Some beside
    mut found : Vec PathBuf = Vec.new!
    each = roots.iter!
    loop
      Some root = each.next! else break
      walk root names.as_slice! found 0
    best : Option (SystemTime, PathBuf) = None
    candidates = found.into_iter!
    loop
      Some candidate = candidates.next! else break
      | not describes (&candidate) wanted = ()
      | _                                 =
        stamp = modified $ &candidate
        | best.as_ref!.is_none_or (b -> stamp > b.0) =
          best = Some (stamp, candidate)
    best.map (b -> b.1)
```

The rest are the helpers those members use. `load` reads a map found from the source
side. `describes` decides whether a map belongs to a source by the path in the map's
header line: the same file once resolved, or a relative path the source's own path
ends with, which is how a build script's map under `target/` is matched. `walk`
gathers candidate maps below a root.

```voltaic
pub Maps.new : Self
Maps.new = Maps.default!

load : &Path -> &Path -> Option Mapped
load map_path source =
  text      = (std.fs.read_to_string map_path).ok!
  map       = (parse_map $ &text).ok!
  as_string = map_path.to_string_lossy!
  trimmed   = as_string.strip_suffix ".map"
  generated = PathBuf.from trimmed
  Some (Mapped source: source.to_path_buf! generated: generated map: map)

describes : &Path -> &Path -> bool
describes map_path source =
  | std.fs.read_to_string map_path is Ok text =
    | text.lines!.next! is Some header =
      | (header.splitn 3 ' ').nth 2 is Some written =
        named = PathBuf.from written
        | named.is_absolute! = canonical (&named) == source
        | _                  =
          relative : PathBuf = (named.components!.filter (c -> *c != Component.CurDir)).collect!
          | source.ends_with (&relative) = true
          | _                            = map_path.parent!.is_some_and (dir -> canonical (&dir.join (&relative)) == source)
      | _                                           = false
    | _                                = false
  | _                                         = false

walk : &Path -> &[String] -> &mut Vec PathBuf -> usize -> ()
walk dir names found depth =
  | depth > MAX_DEPTH = ()
  | _                 =
    | std.fs.read_dir dir is Ok entries =
      it = entries.flatten!
      loop
        Some one = it.next! else break
        path  = one.path!
        label = one.file_name!.to_string_lossy!.to_string!
        | label.starts_with '.' or label == "node_modules" = ()
        | path.is_dir!                                     = walk (&path) names found $ depth + 1
        | names.contains (&label)                          = found.push path
      ()
    | _                                 = ()
    ()

modified : &Path -> SystemTime
modified path = ((std.fs.metadata path).and_then (m -> m.modified!)).unwrap_or SystemTime.UNIX_EPOCH

pub canonical : &Path -> PathBuf
canonical path = (std.fs.canonicalize path).unwrap_or_else (_ -> path.to_path_buf!)

with_suffix : &Path -> &str -> PathBuf
with_suffix path suffix =
  mut text = path.as_os_str!.to_os_string!
  text.push suffix
  PathBuf.from text
```
