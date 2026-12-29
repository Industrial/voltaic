# Literate source

A `.vlt.md` file is Markdown in which the fenced `voltaic` blocks are the program. This file
recognises the names and translates a page into the plain Voltaic every later stage reads.
The translation keeps every line where it is, so a span in the translated text is a span in
the page: a code line is kept, a fence line becomes empty, and prose becomes comments.
[Doc 110](<../../../docs/110 - 112 - Literate Source Files.md#2-the-translation>) is the
design.

`Role` is what a line of a page is: prose, the opening of an unlabelled fence inside prose,
a fence of a counted block, or code.

```voltaic
import std.path.{Path, PathBuf}

@derive Debug Clone Copy PartialEq Eq
pub(crate) data Role
  = Prose
  | Bare
  | Fence
  | Code
```

The path helpers below answer questions about names: whether a path is a page, any
Voltaic source, or a sidecar; the stem of a source or a sidecar under either suffix;
a path with its suffix replaced; the `.vlt.md` twin of a `.vlt`; and `clash`, which names
the problem when a `.vlt` and its page both exist.

```voltaic
pub is_literate : &Path -> bool
is_literate path = path.file_name!.is_some_and (n -> n.to_string_lossy!.ends_with ".vlt.md")

pub is_voltaic : &Path -> bool
is_voltaic path = path.extension!.is_some_and (x -> x == "vlt") or is_literate path

pub is_sidecar : &Path -> bool
is_sidecar path = path.file_name!.is_some_and (n -> n.to_string_lossy!.ends_with ".vlt.sig" or n.to_string_lossy!.ends_with ".vlt.md.sig")

pub sidecar_stem : &str -> String
sidecar_stem name =
  | name.strip_suffix ".vlt.md.sig" is Some stem = stem.to_string!
  | name.strip_suffix ".vlt.sig" is Some stem    = stem.to_string!
  | _                                            = name.to_string!

pub source_stem : &Path -> Option String
source_stem path =
  name  = path.file_name!?
  shown = name.to_string_lossy!.to_string!
  | shown.strip_suffix ".vlt.md" is Some stem = Some $ stem.to_string!
  | _                                         = path.file_stem!.map (s -> s.to_string_lossy!.to_string!)

pub replace_suffix : &Path -> &str -> PathBuf
replace_suffix path ext =
  | not is_literate path = path.with_extension ext
  | _                    =
    stem = (source_stem path).unwrap_or_default!
    path.with_file_name (format "{stem}.{ext}")

pub literate_twin : &Path -> Option PathBuf
literate_twin path =
  stem = source_stem path
  | not is_literate path and not path.extension!.is_some_and (x -> x == "vlt") = None
  | _                                                                          =
    twin =
      | is_literate path = path.with_file_name (format "{stem}.vlt")
      | _                = path.with_file_name (format "{stem}.vlt.md")
    | twin.is_file! = Some twin
    | _             = None

pub clash : &Path -> Option String
clash path =
  | not is_literate path = None
  | _                    =
    twin  = literate_twin path
    shown = path.display!
    other = twin.display!
    Some $ format "{shown} and {other} would both generate the same file; rename one of them"
```

`voltaic_text` is what every reader calls: it translates a page and passes a `.vlt` through.

```voltaic
pub voltaic_text : &Path -> String -> String
voltaic_text path text =
  | is_literate path = translate $ text
  | _                = text
```

`translate` walks the lines by role. A run of prose becomes comments with a marker chosen
by `marker_for`: `-- !` before the first block, where it is the module's documentation;
`-- |` when the next block opens with an item that can take documentation, so the prose
documents that item; and `--` otherwise. A `-- |` run is moved down to sit directly above
its item, with the blank lines it had moved above it.

```voltaic
pub translate : &str -> String
translate text =
  lines : Vec (&str) = (text.split '\n').collect!
  roles = roles_of $ lines.as_slice!
  out : Vec String = Vec.new!
  i = 0
  loop
    | not (i < lines.len!) =
      break

    | roles[i] == Role.Code  =
      out.push lines[i].to_string!
      i += 1
    | roles[i] == Role.Fence =
      out.push String.new!
      i += 1
    | _                      =
      end    = run_end roles.as_slice! i
      marker = marker_for lines.as_slice! roles.as_slice! i end
      run    = prose_run lines.as_slice! roles.as_slice! i end marker
      | marker == "-- |" =
        out.extend (flush run)
        i = end + 1
      | _                =
        out.extend run
        i = end
  out.join "\n"
```

`code_blocks` returns the line ranges of the counted blocks, for tools that need to edit
only the code.

```voltaic
pub code_blocks : &str -> Vec (usize, usize)
code_blocks text =
  lines : Vec (&str) = (text.split '\n').collect!
  roles = roles_of $ lines.as_slice!
  found = Vec.new!
  i = 0
  loop
    | not (i < roles.len!) =
      break
    start = i
    loop
      | not (i < roles.len!) or roles[i] != Role.Code =
        break
      i += 1
    | i == start =
      i += 1
      ()
    | _          = found.push (start, i)
  found
```

`roles_of` gives each line its role, tracking the open fence. A fence counts when its info
string begins with `voltaic` or `vlt` and does not say `ignore`
([doc 110 §4](<../../../docs/110 - 112 - Literate Source Files.md#4-which-fences-count>));
the inside of any other fence is prose. `fence_of` reads an opening fence of three or more
backticks or tildes indented at most three spaces, and `closes` a closing one at least as
long.

```voltaic
roles_of : &[&str] -> Vec Role
roles_of lines =
  roles = Vec.new!
  open : Option (char, usize, bool) = None
  it = lines.iter!
  loop
    Some line = it.next! else break
    trimmed = line.trim_start_matches ' '
    indent  = line.len! - trimmed.len!
    | open is Some fence and closes trimmed fence.0 fence.1 =
      open = None
      roles.push (inside fence.2 Role.Fence)
    | open is Some fence                                    = roles.push (inside fence.2 Role.Code)
    | fence_of trimmed indent is Some found                 =
      counted = counts $ &found.2
      open    = Some (found.0, found.1, counted)
      | counted           = roles.push Role.Fence
      | found.2.is_empty! = roles.push Role.Bare
      | _                 = roles.push Role.Prose
    | _                                                     = roles.push Role.Prose
  roles

inside : bool -> Role -> Role
inside counted role =
  | counted = role
  | _       = Role.Prose

fence_of : &str -> usize -> Option (char, usize, String)
fence_of trimmed indent =
  | indent > 3 = None
  | _          =
    mark = trimmed.chars!.next!
    | mark != '`' and mark != '~' = None
    | _                           =
      run = (trimmed.chars!.take_while (c -> *c == mark)).count!
      | run < 3 = None
      | _       =
        info = (trimmed.split_at run).1.trim!
        | mark == '`' and info.contains '`' = None
        | _                                 = Some (mark, run, info.to_string!)

closes : &str -> char -> usize -> bool
closes trimmed mark least =
  run = (trimmed.chars!.take_while (c -> *c == mark)).count!
  run >= least and (trimmed.split_at run).1.trim!.is_empty!

pub(crate) counts : &str -> bool
counts info =
  spaced             = info.replace ',' " "
  words : Vec (&str) = spaced.split_whitespace!.collect!
  words.first!.is_some_and (w -> *w == "voltaic" or *w == "vlt") and not words.contains (&"ignore")
```

`run_end` finds where a prose run stops, and `marker_for` picks its marker.
`opens_with_item` and `documentable` decide whether the next block starts with something a
doc comment can sit on: not an indented line, a comment, an inner attribute, an `import` or
a `test`.

```voltaic
run_end : &[Role] -> usize -> usize
run_end roles start =
  end = start
  loop
    | not (end < roles.len!) or roles[end] == Role.Code or roles[end] == Role.Fence =
      break
    end += 1
  end

marker_for : &[&str] -> &[Role] -> usize -> usize -> &'static str
marker_for lines roles start end =
  | (roles.iter!.position (r -> r == &Role.Fence)).is_none_or (at -> at >= start) = "-- !"
  | not (end < roles.len!)                                                        = "--"
  | opens_with_item lines roles $ end + 1                                         = "-- |"
  | _                                                                             = "--"

opens_with_item : &[&str] -> &[Role] -> usize -> bool
opens_with_item lines roles start =
  k = start
  'done
    loop
      | not (k < lines.len!) or roles[k] != Role.Code =
        break 'done false

      | not lines[k].trim!.is_empty! =
        break 'done ~documentable $ lines[k]
      k += 1

pub(crate) documentable : &str -> bool
documentable line =
  | line.starts_with char.is_whitespace or line.starts_with "--" or line.starts_with "@!" = false
  | _                                                                                     =
    word = line.split_whitespace!.next!.unwrap_or ""
    word != "import" and word != "test"
```

`prose_run` comments a run line by line, leaving its leading and trailing blank lines
empty. `flush` moves a doc run's trailing blank lines above it, so the doc comment touches
its item. `commented` writes one line: an unlabelled fence's opening is marked as text, and
a plain comment whose prose starts with `|` or `!` gets an extra space so it cannot read as
a doc comment. A bare carriage return inside a line becomes a space, since rustc rejects one in a
doc comment.

```voltaic
prose_run : &[&str] -> &[Role] -> usize -> usize -> &str -> Vec String
prose_run lines roles start end marker =
  first = start
  loop
    | not (first < end) or not lines[first].trim!.is_empty! =
      break
    first += 1
  last = end
  loop
    | not (last > first) or not lines[last - 1].trim!.is_empty! =
      break
    last -= 1
  out = Vec.new!
  k   = start
  loop
    | not (k < end) =
      break

    | k < first or k >= last = out.push String.new!
    | _                      = out.push (commented marker lines[k] $ roles[k] == Role.Bare)
    k += 1
  out

flush : Vec String -> Vec String
flush run =
  body             = run
  gap : Vec String = vec $ String.new!
  loop
    | not body.last!.is_some_and (l -> l.is_empty!) =
      break
    _dropped = body.pop!
    gap.push String.new!
  gap.extend body
  gap

commented : &str -> &str -> bool -> String
commented marker line bare =
  text = line.trim_end!.replace '\r' " "
  | text.is_empty!                                                    = marker.to_string!
  | bare                                                              = format "{marker} {text}text"
  | marker == "--" and (text.starts_with '|' or text.starts_with '!') = format "{marker}  {text}"
  | _                                                                 = format "{marker} {text}"

test "only voltaic and vlt fences count"
  assert $ counts "voltaic"
  assert $ counts "vlt"
  assert $ counts "voltaic title=main"
  assert $ not counts "voltaic ignore"
  assert $ not counts "vlt,ignore"
  assert $ not counts "rust"
  assert $ not counts ""

test "a fence needs three marks and a backtick fence no backtick in its info"
  assert_eq (fence_of "```voltaic" 0) (Some ('`', 3, "voltaic".to_string!))
  assert_eq (fence_of "~~~~ vlt" 0) (Some ('~', 4, "vlt".to_string!))
  assert_eq (fence_of "``voltaic" 0) None
  assert_eq (fence_of "``` a`b" 0) None
  assert_eq (fence_of "```voltaic" 4) None

test "a closing fence is at least as long as its opener"
  assert $ closes "```" '`' 3
  assert $ closes "`````  " '`' 3
  assert $ not closes "``" '`' 3
  assert $ not closes "~~~" '`' 3
  assert $ not closes "``` voltaic" '`' 3

test "imports and tests take no doc comment"
  assert $ documentable "main : ()"
  assert $ documentable "pub data Point"
  assert $ not documentable "import std::fmt"
  assert $ not documentable "test \"adds\""
  assert $ not documentable "-- a comment"
  assert $ not documentable "@!voltaic::propagate"
  assert $ not documentable "  indented"

test "an unlabelled fence in prose is marked as text"
  assert_eq (commented "-- |" "```" true) "-- | ```text"
  assert_eq (commented "-- |" "~~~" true) "-- | ~~~text"
  assert_eq (commented "-- |" "```" false) "-- | ```"

test "a doc run ends on the line above its item"
  run = vec String.new! "-- | a".to_string! String.new!
  assert_eq (flush run) (vec String.new! String.new! String.new! "-- | a".to_string!)

test "a plain comment cannot turn into a doc comment"
  assert_eq (commented "--" "| a | b |" false) "--  | a | b |"
  assert_eq (commented "--" "!" false) "--  !"
  assert_eq (commented "-- |" "| a |" false) "-- | | a |"
```

test "a bare carriage return in prose cannot reach a doc comment"
  assert_eq! \-> commented "-- |" "one\rtwo" false \-> "-- | one two"
