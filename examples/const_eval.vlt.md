# Compile-time evaluation

A `const` is evaluated by rustc while it compiles, so a comprehension or a fold in a
const's value runs at compile time: Voltaic writes it as index loops in a block, which is
what a const may run. Voltaic evaluates nothing itself; it checks that the value stays
inside what a `const fn` allows and refuses the rest with `VLT0145` before rustc runs.

`step` is one step of the reflected CRC-32 polynomial. A ladder is an `if`, which a
`const fn` may run.

```voltaic
step : const u32 -> u32
step c =
  | c & 1 == 1 = 0xEDB88320 ^ c >> 1
  | _          = c >> 1
```

`CRC_TABLE` is the table every CRC-32 implementation carries, computed by rustc: a
comprehension over a range, each element a fold of eight steps.

```voltaic
const CRC_TABLE : [u32; 256] = [(0..8).fold (i as u32) (\c _ -> step c) | i in 0..256]
const MESSAGE : &[u8; 9] = b"123456789"
```

`CHECK` folds over an array, reading the table, to the check value of CRC-32.

```voltaic
const CHECK : u32 = MESSAGE.fold 0xFFFFFFFF (\c b -> CRC_TABLE[((c ^ b as u32) & 0xFF) as usize] ^ c >> 8) ^ 0xFFFFFFFF
const PRIMES : [u32; 5] = [2, 3, 5, 7, 11]
```

A comprehension over an array.

```voltaic
const SQUARES : [u32; 5] = [p * p | p in PRIMES]
```

Two generators fill the array row by row.

```voltaic
const GRID : [u32; 6] = [r * 10 + c | r in 0..2, c in 0..3]
```

An inclusive range, folded.

```voltaic
const TRIANGLE : u32 = (1..=10).fold 0 (\total n -> total + n)
```

Pattern rows in a `const fn`, called from a comprehension.

```voltaic
parity : const u32 -> u8
parity n =
  | n % 2 is 0 = 0
  | _          = 1

const PARITIES : [u8; 5] = [parity p | p in PRIMES]

main : ()
main =
  println! \-> "{(CRC_TABLE[1]) | 08x}"
  println! \-> "{(CRC_TABLE[255]) | 08x}"
  println! \-> "{CHECK | 08x}"
  println! \-> "{SQUARES | ?}"
  println! \-> "{GRID | ?}"
  println! \-> "{TRIANGLE}"
  println! \-> "{PARITIES | ?}"
  ()
```
