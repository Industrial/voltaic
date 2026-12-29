# Unsafe Rust and FFI

Unsafe Rust and the foreign function interface are reachable. An `extern` block, a `union`,
`unsafe` blocks and functions are written in `rust` blocks as the Rust they are, at item
and expression position, and raw pointers, raw identifiers and the values those blocks
work on stay Voltaic. The program compiles and runs, which shows the generated Rust is
valid.
[Doc 39](<../docs/39 - 45 - Reachability Residue.md>) is the design.

An `extern "C"` block declares foreign functions. It is a `rust` item, and is written
`unsafe extern`, which edition 2024 requires.

```voltaic
rust """
  unsafe extern "C" {{
      fn abs(__vlt_a0: i32) -> i32;
  }}
"""
```

A `union` declares a struct whose fields share storage; Voltaic builds one with labels.

```voltaic
rust """
  union Word {{
      whole: u32,
      halves: u16,
  }}
"""
```

An `unsafe` block is a `rust` expression with `unsafe { … }` as its indented body. Reading
a union field needs one, since nothing says which field was last written.

```voltaic
low_half : u32 -> u16
low_half n =
  w = Word whole: n
  rust
    unsafe { w.halves }
```

A raw pointer is a type like any other. A reference coerces to it at the call; reading
through it is unsafe.

```voltaic
read_through : *mut u8 -> u8
read_through p = rust
  unsafe { *p }
```

An unsafe function is a `rust` item. Its qualifiers are Rust's own, written in Rust's
order.

```voltaic
rust """
  unsafe fn unsafe_double(n: u32) -> u32 {{
      n * 2
  }}
"""
```

A raw identifier: `type` is a Rust keyword, and `r#type` uses it as a name.

```voltaic
r#type : &'static str
r#type = "a name that is a Rust keyword"
```

A raw string still lexes as a raw string. Below it, a `rust """…"""` item is inline Rust,
emitted as written and not decoded, so its `\n` stays two characters inside the Rust
literal.

```voltaic
raw_pattern : &'static str
raw_pattern = r#"back\slash"#

rust """
  pub fn escaped() -> String {{
      String::from("two\nlines")
  }}
"""

main =
  print "{(low_half 65537)}"
  n = rust
    unsafe { unsafe_double(21) }
  print "{n}"
  print "{(read_through (&mut 200))}"
  print "{(r#type!)}"
  print "{(raw_pattern!)}"
  -- `escaped ().len ()` used to read as `escaped(().len())`: the argument of
  -- a parenless call extends as far as it can. Plan 57 §1.1 counts that among
  -- the four defects a receiver-last method deletes — there is no `()` left in
  -- the spelling to be ambiguous about.
  print "{(.len (escaped ()))}"
  d = rust
    unsafe { abs(-7) }
  print "{d}"
```
