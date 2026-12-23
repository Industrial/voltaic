# Voltaic reference: 1.5 Patterns

Section `patterns` of the Voltaic language reference, `docs/GRAMMAR.md` §1.5 Patterns. `voltaic_reference` with no `section` lists every section. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

A grade of `PASSTHROUGH` means the Rust construct is written unchanged; `SUGARED` means it is reached through a different spelling, given in the note.

## Constructs that work

| Construct | Grade | Evidence and note |
|---|---|---|
| Literal and wildcard patterns | `PASSTHROUGH` | `examples/case.vlt.md` |
| Identifier and binding patterns | `SUGARED` | `examples/destructuring.vlt.md` |
| `@` bindings | `PASSTHROUGH` | `examples/case.vlt.md` |
| Pattern synonyms | `SUGARED` | `examples/synonym.vlt.md` — plan 87. **Rust has no pattern abstraction at all**: a pattern cannot be named, reused or parameterised, and `macro_rules!` does not reach the ergonomics, which is why the RFC has stood unaccepted for years. The lowering is **textual substitution at emit time**, so rustc performs every check it would have on the written-out form — exhaustiveness, field names, types, binding modes — and doc 03 §2's corollary holds both ways. Reaches an equation head, a pattern row and a position **nested inside another pattern**. Parameters are *formal*, so every binder is written at the use site, which is the one property separating this from `docs/DECLINED.md`'s refusal of `RecordWildCards`; `VLT0121` refuses a body that binds anything else. `pattern` is Voltaic's **second contextual keyword** after `from` — reserving it was tried and reverted, because it is a field name in four of this compiler's own declarations |
| A bare constructor as a clause's whole pattern | `SUGARED` | `examples/synonym.vlt.md`'s `describe` — `describe Origin = …`. Graded 2026-11-11 by plan 87, which **fixed it**: an upper-case `Binding` is a constructor and not a binder, and `signature_from` was lending its name to the parameter — so `pick None = 0` emitted `fn pick(None: Option<i32>)`, a refutable pattern in argument position that rustc answers with `E0005`. Pre-existing, and no corpus file had one, because every existing clause pattern is an `Apply` or a `Record`. The parameter now takes `__vlt_a0` and the constructor moves into the `match` |
| Parameter names of a multi-equation function | `SUGARED` | `examples/guards.vlt.md` — leaf v5 (gap G4). Position *i* takes the first lower-case binder from **any** equation, so `fib 0 = 0; fib n = …` is `fn fib(n: u64)`, but only when every other equation binds that name in that position or never mentions it; otherwise, and for a name bound in two positions (`pick`), it is `__vlt_aN`. `crates/voltaic-cli/tests/check/clause_scope.vlt.md` is the program that proves an arm cannot read a name it did not bind. A required class member has no equation and keeps `__vlt_aN` by design. Doc 87 §2.2 |
| Struct and record patterns | `SUGARED` | `examples/destructuring.vlt.md` |
| Tuple patterns | `PASSTHROUGH` | `examples/destructuring.vlt.md` |
| Slice patterns, with `..` | `PASSTHROUGH` | `examples/destructuring.vlt.md` |
| Binary patterns | `SUGARED` | `examples/binary_pattern.vlt.md` — #145, Erlang's bit syntax over a `&[u8]`, pattern position only. Lowers to a **slice pattern** with one element per byte, so rows on one slice still fold into a `match` and rustc checks its coverage; each field becomes a `let` that shifts and masks the bytes it covers. Fields are read in **runs** whose widths sum to whole bytes, each run big-endian into the smallest unsigned integer that holds it (up to `u128`), so a field may cross a byte boundary and the whole IPv4 header is one pattern. A field is 1 to 64 bits and binds the smallest of `u8`/`u16`/`u32`/`u64` holding it; the tail `rest @ ..` binds `&[u8]`, and with no tail the length is exact. A **literal** field lowers only to a pattern — whole bytes to byte literals, the high bits of a byte to a range (`4:4` is `0x40..=0x4F`) — and never to a guard, which is what kept view patterns declined. Big-endian is the default; `length:16/le` is a **little-endian** field (#467, `examples/binary_little_endian.vlt.md`, doc 130), read with `from_le_bytes` over its own bytes, so it is whole bytes on a byte boundary, and `/be` is accepted and never required. A little-endian literal is the same byte literals in file order (`0x4D42:16/le` is `0x42, 0x4D`). The whole pattern of an `is` test (folded into a `match` or left as an `if let` chain), a binding with an `else` tail, or a `pattern` synonym (`examples/binary_pattern.vlt.md`'s `Ipv6`), and never nested inside another pattern or an `or`. A run ending inside a byte, a literal needing a guard, a field bound twice, a nested pattern, an `or` alternative, a little-endian field that is not whole bytes on a byte boundary and a byte order other than `le` or `be` are each `VLT0138` (`crates/voltaic-cli/tests/ui/binary_pattern_unaligned.vlt.md` and its `binary_pattern_` neighbours, `binary_pattern_little.vlt` and `binary_pattern_order.vlt` among them); the other positions are `crates/voltaic-cli/tests/run/binary_pattern_positions.vlt.md` |
| Binary construction | `SUGARED` | `examples/binary_construction.vlt.md` — #466, the inverse of #145's binary patterns: `<<version:4, ihl:4, total:16, rest>>` in **expression** position builds bytes from fields. The fields are packed in the same **runs** a binary pattern reads (`voltaic_ast::bit_runs`, shared): widths summing to whole bytes, each run big-endian, a field 1 to 64 bits and a run at most 128. It lowers to a block that fills a zeroed `[u8; N]` — `__vlt_out[i] = …` and `|=` for a one-byte run, and `copy_from_slice(&run.to_be_bytes())` through the smallest unsigned integer holding a wider run — so every field is evaluated once, left to right. With no tail the result is `[u8; N]` (every width is a literal, so `N` is known); a last element with no width is the **tail**, appended with `extend_from_slice`, and the result is `Vec<u8>`. A **computed** value is cast to the run's integer and **masked** to its width, as the reading side masks; a **literal** too wide for its field is refused (`VLT0164`). A field written `n:16/le` (#467) is packed **little-endian**, with `to_le_bytes`, under the pattern's rule: whole bytes on a byte boundary, else `VLT0163` (`crates/voltaic-cli/tests/ui/binary_construction_little.vlt.md`). A field's value is an operand — a name, a literal, a field or a bracketed expression — since `>>` closes the construction; `<<` opens one only where an operand is expected, so `x << 2` is still a shift, and `(<<a:8>>)` is a construction rather than a section because a `:` follows its first operand. A run ending inside a byte, a width out of range, a missing width before the last element and an empty construction are `VLT0163` (`crates/voltaic-cli/tests/ui/binary_construction_unaligned.vlt.md`, `binary_construction_tail.vlt`); a pattern spelling — `_`, `..` or `rest @ ..` — is `VLT0165` (`binary_construction_pattern.vlt`); the run shapes are `crates/voltaic-cli/tests/run/binary_construction_runs.vlt.md`, and `benchmarks/pairs/binary_construction` compiles to the same optimised IR as a hand-written `to_be_bytes` builder |
| Range patterns | `PASSTHROUGH` | `examples/case.vlt.md` |
| `ref` and `ref mut` | `PASSTHROUGH` | `crates/voltaic-cli/tests/run/ref_pattern.vlt.md` — Industrial/voltaic#289 wave 9 (shipped in 3.0). `ref` stays an ordinary word: a pattern that starts with `ref` followed by a name (or `mut` and a name) is a `ref` binder, as in `(ref a, _) = pair` and `(ref mut a, _) = t`, and `ref in` and a lone `ref` read as before. Emitted verbatim. Additive: no existing program changes its generated Rust |
| `\|` or-patterns | `PASSTHROUGH` | `crates/voltaic-cli/tests/run/or_pattern.vlt` — Industrial/voltaic#289 wave 9 (shipped in 3.0). A `|` that follows a pattern on the same line joins alternatives (`| n is 1 \| 2 \| 3 = true`, `(1 \| 2, _)`); a `|` at the start of a line still opens a ladder row, so the two never meet. `or` keeps working and the spellings mix. Lowers to Rust's `|`. Additive: no existing program changes its generated Rust |

## Examples

One program per construct, as cited by the rows above first.

### `examples/case.vlt.md`

```voltaic
label : u32 -> &'static str
label age =
  | age is n && n > 65    = "senior"
  @allow unreachable_patterns
  | age is 18..=64        = "adult"  -- the working years
  | age is 13 or 14 or 15 = "young"
  | age is 0..13          = "child"
  | _                     = "teen"

describe : char -> &'static str
describe c =
  kind =
    | c is 'a' or 'e' or 'i' or 'o' or 'u' = "vowel"
    | _                                    = "consonant"
  kind

grade : u32 -> &'static str
grade score =
  | score is 0      =
    base = "none"
    base
  | score is 1..=59 = "fail"
  | _               = "pass"

evens : u32 -> u32
evens limit =
  mut count = 0
  mut it = (1..limit).into_iter ()
  loop
    Some n = it.next () else break
    | n % 2 is 0 =
      count += 1
    | _          = ()
  count

main : ()
main =
  println! \-> "{(label 80)}"
  println! \-> "{(label 30)}"
  println! \-> "{(label 14)}"
  println! \-> "{(label 5)}"
  println! \-> "{(label 17)}"
  println! \-> "{(describe 'e')}"
  println! \-> "{(describe 'z')}"
  println! \-> "{(grade 0)}"
  println! \-> "{(grade 10)}"
  println! \-> "{(grade 90)}"
  println! \-> "{(evens 10)}"
  ()
```

### `examples/synonym.vlt.md`

```voltaic
pattern Origin = (0, 0)

pattern Both a b = (Some a, Some b)

describe : (i32, i32) -> &'static str
describe Origin = "the origin"
describe _      = "elsewhere"

added : (Option i32, Option i32) -> i32
added (Both l r) = l + r
added _          = 0

holds_origin : Option (i32, i32) -> bool
holds_origin (Some Origin) = true
holds_origin _             = false

main : ()
main =
  println! \-> "{(describe (0, 0))}"
  println! \-> "{(describe (1, 2))}"
  println! \-> "{(added (Some 3, Some 4))}"
  println! \-> "{(added (None, Some 4))}"
  println! \-> "{(holds_origin (Some (0, 0)))}"
  ()
```

### `examples/guards.vlt.md`

```voltaic
tier : u64 -> &'static str
tier spend
  | spend > 10_000 = "platinum"
  | spend > 1_000  = "gold"
  | _              = "basic"

fib : u64 -> u64
fib 0 = 0
fib 1 = 1
fib n = fib (n - 1) + fib (n - 2)

step : u64 -> u64
step 0 = 0
@allow unused_variables
step n
  | n > 100 = 100
  | _       = n

pick : u64 -> u64 -> u64
pick a 0 = a
pick 0 a = a
pick _ _ = 0

main : ()
main =
  println! \-> "{(tier 50_000)}"
  println! \-> "{(tier 5_000)}"
  println! \-> "{(tier 10)}"
  println! \-> "{(fib 10)}"
  println! \-> "{(step 0)}"
  println! \-> "{(step 500)}"
  println! \-> "{(step 7)}"
  println! \-> "{(pick 3 0)}"
  println! \-> "{(pick 0 4)}"
  ()
```

### `examples/binary_pattern.vlt.md`

```voltaic
pattern Ipv6 traffic = <<6:4, traffic:8, _:4, ..>>

show : &[u8] -> ()
show bytes =
  | bytes is <<4:4, ihl:4, _:8, total:16, _:16, flags:3, fragment:13, ttl:8, protocol:8, _:16, source:32, destination:32, options @ ..>> =
    println! \-> "IPv4, header of {ihl} words, {total} bytes in all"
    println! \-> "flags {flags}, fragment offset {fragment}"
    println! \-> "ttl {ttl}, protocol {protocol}"
    println! \-> "from {(dotted source)} to {(dotted destination)}"
    println! \-> "{(options.len ())} bytes after the header"
  | bytes is Ipv6 traffic                                                                                                                = println! \-> "IPv6, traffic class {traffic}"
  | bytes is <<version:4, _:4, ..>>                                                                                                      = println! \-> "not IP: version {version}"
  | _                                                                                                                                    = println! \-> "empty"

dotted : u32 -> String
dotted address =
  octets = address.to_be_bytes ()
  format! \-> "{(octets[0])}.{(octets[1])}.{(octets[2])}.{(octets[3])}"

main : ()
main =
  mut packet : Vec u8 = Vec::new ()
  packet.extend ([0x45, 0x00, 0x00, 0x54, 0x1c, 0x46, 0x40, 0x00])
  packet.extend ([0x40, 0x01, 0xb1, 0xe6, 0xc0, 0xa8, 0x00, 0x01])
  packet.extend ([0xc0, 0xa8, 0x00, 0xc7, 0xde, 0xad])
  show $ &packet
  show $ &[0x6b, 0x80, 0x00, 0x00]
  show $ &[0x20]
  show $ &[]
  ()
```

### `examples/binary_construction.vlt.md`

```voltaic
header : u8 -> u16 -> u16 -> [u8; 8]
header ihl total fragment = <<4:4, ihl:4, 0:8, total:16, 0x1C46:16, 2:3, fragment:13>>

framed : u8 -> &[u8] -> Vec u8
framed kind payload = <<kind:8, (payload.len ()):24, payload>>

show : &[u8] -> ()
show bytes =
  | bytes is <<version:4, ihl:4, _:8, total:16, ..>> = println! \-> "version {version}, {ihl} words, {total} bytes"
  | _                                                = println! \-> "too short"
  | bytes is <<_:48, flags:3, fragment:13, ..>> = println! \-> "flags {flags}, fragment {fragment}"
  | _                                           = println! \-> "too short"
  ()

main : ()
main =
  built = header 0x15 84 0x1ABC
  println! \-> "{built | 02x?}"
  show $ &built
  frame = framed 7 $ &[0xde, 0xad, 0xbe, 0xef]
  println! \-> "{frame | 02x?}"
  | frame.as_slice () is <<kind:8, size:24, body @ ..>> = println! \-> "kind {kind}, {size} bytes: {body | 02x?}"
  | _                                                   = println! \-> "no frame"
  ()
```

Also cited above, and shown in the section that cites it first: `examples/destructuring.vlt.md` (section `types`).
