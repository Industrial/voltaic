# The cursor

`Cursor` is a byte position over the source text, with the small moves every scanner is
built from. `peek` and `peek_at` look ahead by characters without moving; `bump` moves past
one character, stepping by its UTF-8 width; `eat` moves past an exact string only if it is
there; `eat_while` moves past a run of characters and returns its span; `eat_spaces` counts
the spaces it moves past. `mark` and `reset_to` save and restore a position, which is how a
scanner backs out of a guess. `column` is the byte distance from the start of the current
line, and `slice` reads a span back. Every read past the end answers empty rather than
panicking.

```voltaic
@!voltaic::propagate

import crate::Span

pub(crate) data Cursor
  src &'a str
  pos usize

  pub(crate) column : &Self -> usize
  column =
    before     = (src.get (0..it.pos)).unwrap_or ""
    line_start = (before.rfind '\n').map (\i -> i + 1)
    before.len () - line_start.unwrap_or 0

  pub(crate) pos : &Self -> usize
  pos = it.pos

  pub(crate) is_eof : &Self -> bool
  is_eof = pos >= src.len ()

  pub(crate) peek : &Self -> Option char
  peek = ~((src.get (pos..it.src.len ())).unwrap_or "").chars ().next ()

  pub(crate) peek_at : &Self -> usize -> Option char
  peek_at n = ((src.get (pos..it.src.len ())).unwrap_or "").chars ().nth n

  pub(crate) starts_with : &Self -> &str -> bool
  starts_with s = ((src.get (pos..it.src.len ())).unwrap_or "").starts_with s

  pub(crate) rest : &Self -> &'a str
  rest = (src.get (pos..it.src.len ())).unwrap_or ""

  pub(crate) bump : &mut Self -> Option char
  bump =
    ch = it.peek ()
    pos += ch.len_utf8 ()
    Some ch

  pub(crate) eat : &mut Self -> &str -> bool
  eat s =
    | !it.starts_with s =
      return false
    mut each = (0..s.chars ().count ()).into_iter ()
    loop
      Some _step = each.next () else break
      it.bump ()
    true

  pub(crate) eat_while : &mut Self -> (impl Fn(char) -> bool) -> Span
  eat_while pred =
    start = pos
    loop
      | !it.peek ().is_some_and (&pred) =
        break
      it.bump ()
    (start, pos)

  pub(crate) eat_spaces : &mut Self -> usize
  eat_spaces =
    mut n = 0
    loop
      | !(it.peek () == Some ' ') =
        break
      it.bump ()
      n += 1
    n

  pub(crate) slice : &Self -> Span -> &'a str
  slice span = (src.get (span.0..span.1)).unwrap_or ""

  pub(crate) reset_to : &mut Self -> usize -> ()
  reset_to at =
    pos := at
    ()

  pub(crate) mark : &Self -> usize
  mark = pos
```

`Cursor::new` starts at the first byte.

```voltaic
pub(crate) Cursor::new : &'a str -> Self
Cursor::new src = Cursor {
  src,
  pos = 0,
}

test "eat matches only an exact prefix"
  mut c = Cursor::new "...x"
  assert! \-> !c.eat "..="
  assert! \-> c.eat "..."
  assert_eq! \-> c.peek () \-> Some 'x'

test "eat while returns the consumed span"
  mut c = Cursor::new "abc123"
  span  = c.eat_while (\ch -> ch.is_ascii_alphabetic ())
  assert_eq! \-> span \-> (0, 3)
  assert_eq! \-> c.slice span \-> "abc"

test "mark and reset restore the position"
  mut c = Cursor::new "a\nb"
  mark  = c.mark ()
  c.bump ()
  c.bump ()
  assert_eq! \-> c.pos () \-> 2
  c.reset_to mark
  assert_eq! \-> c.pos () \-> 0

test "bump advances by the encoded width"
  mut c = Cursor::new "é x"
  assert_eq! \-> c.bump () \-> Some 'é'
  assert_eq! \-> c.pos () \-> 2
```
