# binary_pattern_positions

#145, run. A binary pattern in each position that takes one, and each
lowering the run rule has: a field across a byte boundary, a 24-bit field
read through a four-byte integer, a run wider than 64 bits read through a
`u128`, a two-byte literal split into byte literals, an exact length with no
tail, a guard that reads a field, and an `is` test that does not fold into a
`match` because its rows test different things.

```voltaic
-- A binding with an `else` tail: the fields are `let`s after the let-else.
first_word : &[u8] -> u16
first_word bytes =
  <<word:16, ..>> = bytes else return 0
  word

-- A two-byte literal is two byte literals, and a 24-bit length is read as a
-- `u32`.
framed : &[u8] -> u32
framed bytes =
  | bytes is <<0xCAFE:16, length:24, ..>> = length
  | _                                     = 0

-- No tail: the slice must be exactly two bytes long.
pair : &[u8] -> u16
pair bytes =
  | bytes is <<high:8, low:8>> = high as u16 * 1000 + low as u16
  | _                          = 0

-- A run of 72 bits, read as a `u128`: the 64-bit field in the middle crosses
-- nine bytes.
middle : &[u8] -> u64
middle bytes =
  | bytes is <<_:4, wide:64, _:4, ..>> = wide
  | _                                  = 0

-- A guard that reads a field: the field is bound for the guard as well as for
-- the body.
small : &[u8] -> &'static str
small bytes =
  | bytes is <<kind:4, size:4, ..>> && size < 8 = match_kind kind
  | _                                           = "large or empty"

match_kind : u8 -> &'static str
match_kind kind =
  | kind == 1 = "small one"
  | _         = "small other"

-- Rows that test different things do not fold into one `match`, so the
-- pattern test is an `if let` and its fields join the let-chain.
chained : bool -> &[u8] -> u8
chained strict bytes =
  | strict                            = 0
  | bytes is <<tag:8, ..>> && tag > 3 = tag
  | _                                 = 1

main : ()
main =
  println! \-> "{(first_word (&[0x12, 0x34, 0x56]))} {(first_word (&[0x12]))}"
  println! \-> "{(framed (&[0xCA, 0xFE, 0x01, 0x00, 0x02]))} {(framed (&[0xCA, 0xFF, 0, 0, 1]))}"
  println! \-> "{(pair (&[7, 9]))} {(pair (&[7, 9, 1]))}"
  println! \-> "{(middle (&[0xF0, 0, 0, 0, 0, 0, 0, 0, 0x1F]))}"
  println! \-> "{(small (&[0x17]))} {(small (&[0x27]))} {(small (&[0x18]))} {(small (&[]))}"
  println! \-> "{(chained false (&[9]))} {(chained false (&[2]))} {(chained true (&[9]))}"
  ()
```
