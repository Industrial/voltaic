# Voltaic reference: 1.5 Patterns

Section `patterns` of the Voltaic language reference, `docs/GRAMMAR.md` §1.5 Patterns. `voltaic_reference` with no `section` lists every section. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

A grade of `PASSTHROUGH` means the Rust construct is written unchanged; `SUGARED` means it is reached through a different spelling, given in the note.

## Constructs that work

| Construct | Grade | Evidence and note |
|---|---|---|
| Literal and wildcard patterns | `PASSTHROUGH` | `examples/case.vlt` |
| Identifier and binding patterns | `SUGARED` | `examples/destructuring.vlt` |
| `@` bindings | `PASSTHROUGH` | `examples/case.vlt` |
| Pattern synonyms | `SUGARED` | `examples/synonym.vlt` — plan 87. **Rust has no pattern abstraction at all**: a pattern cannot be named, reused or parameterised, and `macro_rules!` does not reach the ergonomics, which is why the RFC has stood unaccepted for years. The lowering is **textual substitution at emit time**, so rustc performs every check it would have on the written-out form — exhaustiveness, field names, types, binding modes — and doc 03 §2's corollary holds both ways. Reaches an equation head, a pattern row and a position **nested inside another pattern**. Parameters are *formal*, so every binder is written at the use site, which is the one property separating this from `docs/DECLINED.md`'s refusal of `RecordWildCards`; `VLT0121` refuses a body that binds anything else. `pattern` is Voltaic's **second contextual keyword** after `from` — reserving it was tried and reverted, because it is a field name in four of this compiler's own declarations |
| A bare constructor as a clause's whole pattern | `SUGARED` | `examples/synonym.vlt`'s `describe` — `describe Origin = …`. Graded 2026-11-11 by plan 87, which **fixed it**: an upper-case `Binding` is a constructor and not a binder, and `signature_from` was lending its name to the parameter — so `pick None = 0` emitted `fn pick(None: Option<i32>)`, a refutable pattern in argument position that rustc answers with `E0005`. Pre-existing, and no corpus file had one, because every existing clause pattern is an `Apply` or a `Record`. The parameter now takes `__vlt_a0` and the constructor moves into the `match` |
| Parameter names of a multi-equation function | `SUGARED` | `examples/guards.vlt` — leaf v5 (gap G4). Position *i* takes the first lower-case binder from **any** equation, so `fib 0 = 0; fib n = …` is `fn fib(n: u64)`, but only when every other equation binds that name in that position or never mentions it; otherwise, and for a name bound in two positions (`pick`), it is `__vlt_aN`. `crates/voltaic-cli/tests/check/clause_scope.vlt` is the program that proves an arm cannot read a name it did not bind. A required class member has no equation and keeps `__vlt_aN` by design. Doc 87 §2.2 |
| Struct and record patterns | `SUGARED` | `examples/destructuring.vlt` |
| Tuple patterns | `PASSTHROUGH` | `examples/destructuring.vlt` |
| Slice patterns, with `..` | `PASSTHROUGH` | `examples/destructuring.vlt` |
| Binary patterns | `SUGARED` | `examples/binary_pattern.vlt` — #145, Erlang's bit syntax over a `&[u8]`, pattern position only. Lowers to a **slice pattern** with one element per byte, so rows on one slice still fold into a `match` and rustc checks its coverage; each field becomes a `let` that shifts and masks the bytes it covers. Fields are read in **runs** whose widths sum to whole bytes, each run big-endian into the smallest unsigned integer that holds it (up to `u128`), so a field may cross a byte boundary and the whole IPv4 header is one pattern. A field is 1 to 64 bits and binds the smallest of `u8`/`u16`/`u32`/`u64` holding it; the tail `rest @ ..` binds `&[u8]`, and with no tail the length is exact. A **literal** field lowers only to a pattern — whole bytes to byte literals, the high bits of a byte to a range (`4:4` is `0x40..=0x4F`) — and never to a guard, which is what kept view patterns declined. Big-endian only. The whole pattern of an `is` test (folded into a `match` or left as an `if let` chain), a binding with an `else` tail, or a `pattern` synonym (`examples/binary_pattern.vlt`'s `Ipv6`), and never nested inside another pattern or an `or`. A run ending inside a byte, a literal needing a guard, a field bound twice, a nested pattern and an `or` alternative are each `VLT0138` (`crates/voltaic-cli/tests/ui/binary_pattern_unaligned.vlt` and its four `binary_pattern_` neighbours); the other positions are `crates/voltaic-cli/tests/run/binary_pattern_positions.vlt` |
| Range patterns | `PASSTHROUGH` | `examples/case.vlt` |
| `ref` and `ref mut` | `PASSTHROUGH` | `crates/voltaic-cli/tests/run/ref_pattern.vlt` — Industrial/voltaic#289 wave 9. `ref` stays an ordinary word: a pattern that starts with `ref` followed by a name (or `mut` and a name) is a `ref` binder, as in `(ref a, _) = pair` and `(ref mut a, _) = t`, and `ref in` and a lone `ref` read as before. Emitted verbatim. Additive: no existing program changes its generated Rust |
| `\|` or-patterns | `PASSTHROUGH` | `crates/voltaic-cli/tests/run/or_pattern.vlt` — Industrial/voltaic#289 wave 9. A `|` that follows a pattern on the same line joins alternatives (`| n is 1 \| 2 \| 3 = true`, `(1 \| 2, _)`); a `|` at the start of a line still opens a ladder row, so the two never meet. `or` keeps working and the spellings mix. Lowers to Rust's `|`. Additive: no existing program changes its generated Rust |

## Examples

One program per construct, as cited by the rows above first.

### `examples/case.vlt`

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

### `examples/synonym.vlt`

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

### `examples/guards.vlt`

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

### `examples/binary_pattern.vlt`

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

Also cited above, and shown in the section that cites it first: `examples/destructuring.vlt` (section `types`).
