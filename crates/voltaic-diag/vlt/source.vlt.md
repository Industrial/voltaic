# The source map

A source map says, for every line of a generated `.vrs`, which line and column of the `.vlt`
it came from, or that the line is synthetic and came from nowhere. `voltaic check` uses it
to report rustc's findings against the `.vlt`, and the debugger uses it to step through the
source. The map is written beside the `.vrs` in a small text format, read back by
`parse_map`. [Doc 11](<../../../docs/11 - 06 - Source Map.md>) is the design.

`Span` is a byte range in a source file, start inclusive and end exclusive; every node of
the syntax tree carries one. `VERSION` is the map format this compiler writes.

```voltaic
@!voltaic::propagate

pub type Span = (usize, usize)

pub const VERSION : u32 = 2
```

`Origin` records where one generated line came from: the span, the source line and column,
and the generated column the source column lines up with. `map_col` carries a later
generated column on the same line across by the same shift.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Origin
  pub span     Span
  pub src_line usize
  pub src_col  usize
  pub gen_col  usize

  pub map_col : usize -> usize
  map_col gen_col_local =
    shift = gen_col_local.saturating_sub gen_col
    src_col.saturating_add shift
```

`SourceMap` holds the path of the source and one slot per generated line, `None` for a
synthetic line. `origin` and `resolve` take a 1-based generated line, and
`synthetic_lines` lists the lines that came from nowhere.

```voltaic
@derive Debug Clone Default PartialEq Eq
pub data SourceMap
  pub source_path String
  origins         (Vec (Option Origin))

  pub len : usize
  len = origins.len ()

  pub is_empty : bool
  is_empty = origins.is_empty ()

  pub origin : usize -> Option (&Origin)
  origin gen_line =
    at   = gen_line.checked_sub 1
    slot = origins.get at
    slot.as_ref ()

  pub resolve : usize -> usize -> Option (usize, usize)
  resolve gen_line gen_col = do .map
    found <- ~it.origin gen_line
    (found.src_line, found.map_col gen_col)

  pub synthetic_lines : Vec usize
  synthetic_lines = ((origins.iter ().enumerate ().filter (\pair -> pair.1.is_none ())).map (\pair -> pair.0 + 1)).collect ()

pub SourceMap::new : impl Into String -> Vec (Option Origin) -> Self
SourceMap::new source_path origins = SourceMap {
  source_path = source_path.into (),
  origins,
}
```

`render_map` writes the text format: a header `voltaic-map <version> <path>`, then one
record per generated line, either `n src_line src_col gen_col` or `n -`. The path is
escaped by `escape_path` so a newline in it cannot break the header; `unescape_path`
reverses it and refuses an escape it does not know.

```voltaic
pub render_map : &SourceMap -> String
render_map map =
  rows : Vec String = ((1..=map.len ()).map (\n ->
    | map.origin n is Some o = format! \-> "{n} {o.src_line} {o.src_col} {o.gen_col}\n"
    | map.origin n is None   = format! \-> "{n} -\n")).collect ()
  format! \-> "voltaic-map {VERSION} {(escape_path (&map.source_path))}\n{(.concat rows)}"

escape_path : &str -> String
escape_path path =
  mut out = String::with_capacity $ path.len ()
  mut it = path.chars ()
  loop
    Some ch = it.next () else break
    | ch is '\\'  = out.push_str "\\\\"
    | ch is '\n'  = out.push_str "\\n"
    | ch is '\r'  = out.push_str "\\r"
    | ch is other = out.push other
  out

unescape_path : &str -> Option String
unescape_path written =
  mut out   = String::with_capacity $ written.len ()
  mut chars = written.chars ()
  loop
    Some ch = chars.next () else break
    | ch != '\\' =
      out.push ch
      continue

    | chars.next () is Some '\\' = out.push '\\'
    | chars.next () is Some 'n'  = out.push '\n'
    | chars.next () is Some 'r'  = out.push '\r'
    | _                          =
      return None
  Some out
```

`parse_map` reads the format back. It accepts version 1, whose path was not escaped, and
the current version, and refuses records out of order, with gaps, with a zero line or
column, or with the wrong number of fields, each with a message naming the record.

```voltaic
pub parse_map : &str -> Result SourceMap String
parse_map text =
  mut lines = text.lines ()
  header    = lines.next ().ok_or "the map is empty"
  mut parts = header.split ' '
  | parts.next () != Some "voltaic-map" =
    return Err $ "not a Voltaic source map: the header does not begin `voltaic-map`".to_string ()
  raw = parts.next ().ok_or "the map header has no version"
  parsed_version : Result u32 _ = ~raw.parse ()
  version = parsed_version.map_err (\_ -> "the map header's version is not a number".to_string ())
  | version != 1 && version != VERSION =
    return Err $ format! \-> "this map is version {version}; this Voltaic reads versions 1 to {VERSION}"
  collected : Vec (&str) = parts.collect ()
  written = collected.join " "
  | written.is_empty () =
    return Err $ "the map header names no source file".to_string ()
  source_path =
    | version == 1 = written
    | _            = (unescape_path $ &written).ok_or "the map header's source file has a malformed escape"
  mut origins : Vec (Option Origin) = Vec::new ()
  mut it = lines.into_iter ()
  loop
    Some line = it.next () else break
    | line.is_empty () =
      continue
    fields : Vec (&str) = (line.split ' ').collect ()
    expected            = origins.len () + 1
    gen_line : usize    = (fields.first ().and_then (\f -> f.parse ().ok ())).ok_or (format! \-> "record {expected} does not begin with a line number")
    | gen_line != expected =
      return Err $ format! \-> "record {expected} claims to be line {gen_line}; the records must be in order with no gaps"

    | fields.as_slice () is [_, "-"]                        = origins.push None
    | fields.as_slice () is [_, src_line, src_col, gen_col] =
      parsed_src_line : Result usize _ = ~src_line.parse ()
      parsed_src_col : Result usize _  = ~src_col.parse ()
      parsed_gen_col : Result usize _  = ~gen_col.parse ()
      origin = Origin {
        span = (0, 0),
        src_line = parsed_src_line.map_err (\_ -> format! \-> "record {expected}'s source line is not a number"),
        src_col = parsed_src_col.map_err (\_ -> format! \-> "record {expected}'s source column is not a number"),
        gen_col = parsed_gen_col.map_err (\_ -> format! \-> "record {expected}'s generated column is not a number"),
      }
      | origin.src_line == 0 || origin.src_col == 0 || origin.gen_col == 0 =
        return Err $ format! \-> "record {expected} has a zero line or column; both are 1-based"
      origins.push (Some origin)
    | _                                                     =
      return Err $ format! \-> "record {expected} has {(.len fields)} fields; expected 2 (`n -`) or 4 (`n src_line src_col gen_col`)"
  Ok $ SourceMap::new source_path origins
```

The samples below are the maps the tests round trip.

```voltaic
@cfg test
sample_origin : Origin
sample_origin = Origin {
  span = (10, 15),
  src_line = 2,
  src_col = 3,
  gen_col = 5,
}

@cfg test
sample_map : SourceMap
sample_map = SourceMap::new "a.vlt" (vec! \-> Some (Origin {
  span = (0, 5),
  src_line = 1,
  src_col = 1,
  gen_col = 1,
}) \-> None \-> Some (Origin {
  span = (10, 15),
  src_line = 2,
  src_col = 3,
  gen_col = 5,
}))

@cfg test
sample : SourceMap
sample = SourceMap::new "examples/phase1.vlt" (vec! \-> Some (Origin {
  span = (0, 0),
  src_line = 1,
  src_col = 1,
  gen_col = 4,
}) \-> None \-> Some (Origin {
  span = (0, 0),
  src_line = 2,
  src_col = 3,
  gen_col = 5,
}))

test "shifts a column by the indentation difference"
  assert_eq! \-> (sample_origin ()).map_col 5 \-> 3 \-> "the first character"
  assert_eq! \-> (sample_origin ()).map_col 9 \-> 7 \-> "four characters in"

test "floors at the construct's first column"
  assert_eq! \-> (sample_origin ()).map_col 1 \-> 3
  assert_eq! \-> (sample_origin ()).map_col 4 \-> 3

test "saturates a column that would overflow"
  origin = Origin {
    span = (0, 0),
    src_line = 1,
    src_col = usize::MAX,
    gen_col = 1,
  }
  assert_eq! \-> origin.map_col 2 \-> usize::MAX

test "resolves a mapped line"
  assert_eq! \-> (sample_map ()).resolve 3 7 \-> Some (2, 5)

test "declines a synthetic line"
  assert_eq! \-> (sample_map ()).resolve 2 1 \-> None

test "declines a line past the end"
  assert_eq! \-> (sample_map ()).resolve 99 1 \-> None

test "declines line zero"
  assert_eq! \-> (sample_map ()).resolve 0 1 \-> None

test "reports its synthetic lines"
  assert_eq! \-> (sample_map ()).synthetic_lines () \-> vec! \-> 2
  assert_eq! \-> (sample_map ()).len () \-> 3

test "round trips"
  text = render_map $ &sample ()
  assert_eq! \-> (parse_map $ &text).expect "should parse" \-> sample ()

test "rejects a foreign file"
  err = .expect_err "should fail" $ parse_map "{{\"version\":3}}\n"
  assert! \-> err.contains "does not begin" \-> "{err}"

test "rejects a future version"
  err = .expect_err "should fail" $ parse_map "voltaic-map 99 a.vlt\n"
  assert! \-> err.contains "version 99" \-> "{err}"

test "rejects a header with no source"
  err = .expect_err "should fail" $ parse_map "voltaic-map 1\n"
  assert! \-> err.contains "names no source" \-> "{err}"

test "rejects records out of order"
  err = .expect_err "should fail" $ parse_map "voltaic-map 1 a.vlt\n1 1 1 1\n3 2 1 1\n"
  assert! \-> err.contains "must be in order" \-> "{err}"

test "rejects a malformed record"
  err = .expect_err "should fail" $ parse_map "voltaic-map 1 a.vlt\n1 2 3\n"
  assert! \-> err.contains "3 fields" \-> "{err}"

test "rejects a zero column"
  err = .expect_err "should fail" $ parse_map "voltaic-map 1 a.vlt\n1 1 0 1\n"
  assert! \-> err.contains "1-based" \-> "{err}"

test "parses a map with no records"
  map = .expect "should parse" $ parse_map "voltaic-map 1 a.vlt\n"
  assert! \-> map.is_empty ()
  assert_eq! \-> map.source_path \-> "a.vlt"
```
