# A source map across rustfmt

The generator that writes this compiler's own `src/` runs the emitted Rust through
rustfmt, which moves tokens to other lines and columns without changing them. The
source map was written for the Rust as emitted. `realign` takes the Rust before and
after, and the map, and returns the map for the formatted text. [doc 11, Source Map](<../../../docs/11 - 06 - Source Map.md>) describes the
map.

A `Mark` is one non-whitespace character with its line and column. `marks` lists a
text's marks in order.

```voltaic
@!voltaic::propagate

import voltaic_diag::SourceMap

const WINDOW : usize = 48
const AGREE : usize = 6

@derive Debug Clone Copy
data Mark
  ch   char
  line usize
  col  usize

marks : &str -> Vec Mark
marks text =
  mut found = Vec::new ()
  mut it = text.lines ().enumerate ()
  loop
    Some numbered = it.next () else break
    line = numbered.0 + 1
    mut it1 = numbered.1.chars ().enumerate ()
    loop
      Some indexed = it1.next () else break
      | !indexed.1.is_whitespace () = found.push (Mark {
        ch = indexed.1,
        line,
        col = indexed.0 + 1,
      })
  found
```

The two texts' marks are the same sequence except where the formatter added or
removed punctuation. `agree` tests whether the next few marks match at a pair of
positions, and `resync` searches a small window for the nearest pair where they do.

```voltaic
agree : &[Mark] -> usize -> &[Mark] -> usize -> bool
agree old i new j =
  mut k = 0
  loop
    | !(k < AGREE) =
      break

    | i + k >= old.len () || j + k >= new.len () =
      return i + k >= old.len () && j + k >= new.len ()

    | old[i + k].ch != new[j + k].ch =
      return false
    k += 1
  true

resync : &[Mark] -> usize -> &[Mark] -> usize -> Option (usize, usize)
resync old i new j =
  mut total = 1
  loop
    | !(total <= 2 * WINDOW) =
      break
    mut skip_old = 0
    loop
      | !(skip_old <= total) =
        break
      skip_new = total - skip_old
      | skip_old <= WINDOW && skip_new <= WINDOW && agree old (i + skip_old) new (j + skip_new) =
        return Some (skip_old, skip_new)
      skip_old += 1
    total += 1
  None
```

`shifted` gives a line of the new text its origin: the origin of the old line its
first mark came from, with the generated column moved by the distance that mark moved.

```voltaic
shifted : &SourceMap -> Option (usize, usize, usize) -> Option Origin
shifted map entry =
  aligned = entry?
  found   = (map.origin aligned.0)?
  gen_col =
    | aligned.2 + found.gen_col > aligned.1 = aligned.2 + found.gen_col - aligned.1
    | _                                     = 1
  Some (Origin {
    span = found.span,
    src_line = found.src_line,
    src_col = found.src_col,
    gen_col,
  })
```

`realign` walks both mark sequences together, recording for each line of the new text
its first mark's old line and both columns, and then builds one origin per new line
through `shifted`. It returns `None` when the map does not parse.

```voltaic
pub realign : &str -> &str -> &str -> Option String
realign before after map =
  parsed = (voltaic_diag::parse_map map).ok ()
  old = marks before
  new = marks after
  mut first : Vec (Option (usize, usize, usize)) = Vec::new ()
  mut i = 0
  mut j = 0
  loop
    | !(i < old.len () && j < new.len ()) =
      break

    | old[i].ch == new[j].ch =
      line = new[j].line
      | line > first.len () =
        loop
          | !(first.len () + 1 < line) =
            break
          first.push None
        first.push (Some (old[i].line, old[i].col, new[j].col))
      i += 1
      j += 1
    | _                      =
      | resync (&old) i (&new) j is Some skips =
        i += skips.0
        j += skips.1
      | resync (&old) i (&new) j is None       =
        i += 1
        j += 1
  lines = after.lines ().count ()
  loop
    | !(first.len () < lines) =
      break
    first.push None
  origins : Vec (Option Origin) = (first.into_iter ().map (\entry -> shifted (&parsed) entry)).collect ()
  Some $ voltaic_diag::render_map $ &SourceMap::new (parsed.source_path.clone ()) origins

@cfg test
sample_before : &'static str
sample_before = "fn f(a: u32, b: u32) -> u32 {{ a + b }}\nfn g() {{}}\n"

@cfg test
sample_after : &'static str
sample_after = "fn f(a: u32, b: u32) -> u32 {{\n    a + b\n}}\nfn g() {{}}\n"

@cfg test
sample_map : &'static str
sample_map = "voltaic-map 2 a.vlt\n1 1 1 1\n2 4 1 1\n"

test "a line split by the formatter keeps its source line"
  found  = .expect "the map parses" $ realign (sample_before ()) (sample_after ()) $ sample_map ()
  parsed = .expect "the result parses" $ voltaic_diag::parse_map $ &found
  assert_eq! \-> parsed.len () \-> 4
  assert_eq! \-> parsed.resolve 1 1 \-> Some (1, 1)
  assert_eq! \-> (parsed.origin 2).map (\o -> o.src_line) \-> Some 1
  assert_eq! \-> parsed.resolve 4 1 \-> Some (4, 1)

test "an unformatted text keeps its map"
  found = .expect "the map parses" $ realign (sample_before ()) (sample_before ()) $ sample_map ()
  assert_eq! \-> found \-> sample_map ()

test "a synthetic line stays synthetic"
  synthetic = "voltaic-map 1 a.vlt\n1 -\n2 4 1 1\n"
  found     = .expect "the map parses" $ realign (sample_before ()) (sample_after ()) synthetic
  parsed    = .expect "the result parses" $ voltaic_diag::parse_map $ &found
  assert_eq! \-> parsed.synthetic_lines () \-> vec! \-> 1 \-> 2 \-> 3

test "an inserted comma does not lose the alignment"
  old   = "f(a,\n  b)\ng()\n"
  new   = "f(a,\n  b,)\ng()\n"
  three = "voltaic-map 2 a.vlt\n1 1 1 1\n2 2 1 1\n3 3 1 1\n"
  found = .expect "the map parses" $ realign old new three
  assert_eq! \-> found \-> three

test "a map that does not parse is declined"
  assert_eq! \-> realign "a" "a" "nonsense" \-> None
```
