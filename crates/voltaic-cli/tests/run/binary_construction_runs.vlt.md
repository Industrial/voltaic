# binary_construction_runs

#466, run. A binary construction in each run shape the packing has: a 24-bit
run of three fields written through a `u32`, a 72-bit run written through a
`u128`, a computed value masked to its width (a negative one included), a
`bool` field, a bracketed expression as a value, a construction as an
argument, and an empty tail.

```voltaic
-- Three fields share a 24-bit run, written through a `u32` and trimmed to its
-- last three bytes.
triple : u8 -> u16 -> u8 -> [u8; 3]
triple a b c = <<a:4, b:12, c:8>>

-- A run of 72 bits: the 64-bit field in the middle crosses nine bytes.
middle : u64 -> [u8; 9]
middle value = <<1:4, value:64, 0xF:4>>

-- Too-wide and negative values keep only their low bits.
masked : u32 -> i8 -> [u8; 1]
masked wide negative = <<wide:4, negative:4>>

flagged : bool -> u8 -> [u8; 1]
flagged on rest = <<on:1, (rest + 1):7>>

length : Vec u8 -> usize
length bytes = bytes.len ()

main : ()
main =
  println! \-> "{(triple 0xA 0xBCD 0xEF) | 02x?}"
  println! \-> "{(middle 0x0123456789ABCDEF) | 02x?}"
  println! \-> "{(masked 0x1234 (-1)) | 02x?}"
  println! \-> "{(flagged true 2) | 02x?}"
  println! \-> "{(length (<<7:8, (Vec::new ())>>))}"
  ()
```
