# 130 — Plan 132: Little-endian binary fields

Industrial/voltaic#467, the follow-up #145 left open. A field of a binary pattern or a
binary construction may be little-endian, for the formats that store integers that way:
most x86 file formats, USB descriptors, many media containers.

## 1. The owner's ruling (2026-12-20)

| | Ruling | Where it lands |
|---|---|---|
| 1 | **Spelling.** `len:16/le`: the field's size, then `/le`, as Erlang writes it | §2 |
| 2 | **Big-endian stays the default**, so no existing program changes its generated Rust | §2 |
| 3 | **`/be` is accepted** and never required | §2 |

## 2. The surface

```voltaic
show bytes =
  | bytes is <<0x4D42:16/le, size:32/le, _:32, offset:32/le, ..>> = …

bmp size offset = <<0x4D42:16/le, size:32/le, 0:32, offset:32/le>>
```

After a field's width, `/` is followed by `le` or `be`. Both are ordinary identifiers, read
only in that position, so neither is a keyword. Erlang's other type specifiers (`little`,
`signed`, `unit:`) are not read; anything but `le` or `be` after the `/` is `VLT0138` in a
pattern and `VLT0163` in a construction. The formatter prints what was written: a field with
no order stays bare, and a written `/be` is kept.

## 3. The rule for a little-endian field

A little-endian field is **whole bytes, starting on a byte boundary**. This answers the
ticket's second question the natural way: `from_le_bytes` reads exactly the field's own
bytes, and a field that shares a byte with a neighbour has no little-endian reading that is
not a guess about which bits move. Anything else is refused where it is written, with the
codes the shape of the pattern or construction already uses:

| | Code | Fixture |
|---|---|---|
| pattern | `VLT0138` | `crates/voltaic-cli/tests/ui/binary_pattern_little.vlt.md` |
| construction | `VLT0163` | `crates/voltaic-cli/tests/ui/binary_construction_little.vlt.md` |
| an order other than `le` or `be` | `VLT0138` / `VLT0163` | `crates/voltaic-cli/tests/ui/binary_pattern_order.vlt.md` |

No code is added. The rule also keeps #145's runs intact: a run ends wherever the widths so
far sum to whole bytes, so a field that is whole bytes on a boundary is always a run of its
own, and its order never has to be reconciled with a neighbour's.

## 4. What it lowers to

`voltaic_ast::BitField` and `BitValue` gain `order : ByteOrder` (`Unwritten`, `Big`,
`Little`), and `voltaic_ast::little_refusal` is the one statement of §3, shared by the
pattern's lowering and the construction's check.

- **A bound field** reads `T::from_le_bytes([…])` over its bytes, where the big-endian
  reading is `from_be_bytes`. A width between two integer sizes is padded at the **high**
  end, which for little-endian is after the field's bytes: 24 bits are
  `u32::from_le_bytes([*b1, *b2, *b3, 0])`.
- **A literal field** stays a pattern and never becomes a guard (the ticket's third
  question): `0x4D42:16/le` is the byte literals `0x42, 0x4D`, in file order, so rustc still
  sees the test when it checks the rows' coverage.
- **A constructed field** is `copy_from_slice(&value.to_le_bytes())`, and for a padded width
  the low bytes, `to_le_bytes()[..3]`.
- A one-byte field has one reading, so `n:8/le` emits what `n:8` emits.

`examples/binary_little_endian.vlt.md` reads and builds a BMP header and a frame that mixes
both orders, and its golden is the text above.

## 5. Tooling

`tree-sitter-voltaic/grammar.js` gains `byte_order`, optional after a `bit_field`'s and a
`bit_value`'s width, with a corpus case in `test/corpus/binary_patterns.txt`. `docs/GRAMMAR.md`'s
*Binary patterns* and *Binary construction* rows carry the surface.

## 6. What is not in this slice

- A marker on the whole pattern. Mixed formats are common (a little-endian container around
  big-endian network fields), and a per-field order says which is which where it is read.
- Signed fields and Erlang's remaining specifiers: no ticket asks for them.
