# Unsafe Rust and FFI

Unsafe Rust and the foreign function interface are reachable: an `extern` block, a
`union`, `unsafe` blocks and functions, raw pointers, raw identifiers and inline Rust. The
program compiles and runs, which shows the generated Rust is valid.
[Doc 39](<../../../../../docs/39 - 45 - Reachability Residue.md>) is the design.

An `extern "C"` block declares foreign functions as signatures with no equation. The
emitter writes `unsafe extern`, which edition 2024 requires.

```voltaic
extern "C"
  abs : i32 -> i32
```

`union` declares a struct whose fields share storage.

```voltaic
union Word
  whole  u32
  halves u16
```

`unsafe` with an indented block is an unsafe block. Reading a union field needs one,
since nothing says which field was last written.

```voltaic
low_half : u32 -> u16
low_half n =
  w = Word {
    whole = n,
  }
  unsafe
    w.halves
```

A raw pointer is a type like any other. A reference coerces to it at the call; reading
through it is unsafe.

```voltaic
read_through : *mut u8 -> u8
read_through p = unsafe
  *p
```

`unsafe` after the `:` marks an unsafe function. Markers are emitted in the order of Rust's
function qualifiers, so several together stay valid.

```voltaic
unsafe_double : unsafe u32 -> u32
unsafe_double n = n * 2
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

main : ()
main =
  println! \-> "{(low_half 65537)}"
  n = unsafe
    unsafe_double 21
  println! \-> "{n}"
  println! \-> "{(read_through (&mut 200))}"
  println! \-> "{(r#type ())}"
  println! \-> "{(raw_pattern ())}"
  -- `escaped ().len ()` used to read as `escaped(().len())`: the argument of
  -- a parenless call extends as far as it can. Plan 57 §1.1 counts that among
  -- the four defects a receiver-last method deletes — there is no `()` left in
  -- the spelling to be ambiguous about.
  println! \-> "{(.len (escaped ()))}"
  d = unsafe
    abs $ -7
  println! \-> "{d}"
  ()
```
