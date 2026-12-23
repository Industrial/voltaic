# Strings

A string literal interpolates: a `{…}` hole holds any expression, and a format
specification follows it after ` | `, in Rust's own mini-language. The program also has the
other literal kinds (raw strings, characters, bytes, byte strings and C strings) and the
`"""` block. It prints each one, so a dropped format specification, a swallowed hole or a
doubled brace prints the wrong text.
[Doc 25](<../docs/25 - 23 - Strings and Literals.md>) is the design.

A hole holds an expression, parsed by the ordinary expression parser, so arithmetic, field
access and application all work.

```voltaic
sum_line : i32 -> i32 -> String
sum_line a b = "{a} + {b} = {a + b}"
```

The specification after ` | ` is copied to Rust as written, and rustc reads it, so every
Rust specification works: `1.5` prints as `1.50`.

```voltaic
money : f64 -> String
money amount = "total: {amount | .2}"
```

Alignment and width, zero padding, and the alternate hexadecimal form.

```voltaic
shapes : i32 -> String
shapes n = "|{n | >5}|{n | 05}|{n | #x}|"
```

A literal brace is written doubled, beside a hole in the same string.

```voltaic
braces : i32 -> String
braces n = "{{}} is not a hole, but {n} is"
```

A hole may hold a string literal of its own.

```voltaic
nested : String
nested = "outer {String::from("inner")} done"
```

A raw string, `r"…"`, takes backslashes as written; a regular expression is an ordinary
crate call over one.

```voltaic
pattern_text : &'static str
pattern_text = r"^\d+\.\d+$"
```

A raw string with hashes, for a body containing a quote.

```voltaic
quoted : &'static str
quoted = r#"he said "yes""#
```

A character literal.

```voltaic
initial : char
initial = 'R'
```

Byte and byte-string literals. A byte string has no `Display`, so `main` prints its
length.

```voltaic
tag : u8
tag = b'x'

magic : &'static [u8; 4]
magic = b"\x7fELF"
```

A C string, for FFI.

```voltaic
ffi_name : &'static core::ffi::CStr
ffi_name = c"voltaic"
```

A `"""` block strips the common indentation and keeps the relative indentation. It becomes
one escaped Rust literal.

```voltaic
block : &'static str
block = """
  first
    indented
  last
  """

main : ()
main =
  println! \-> "{(sum_line 2 3)}"
  println! \-> "{(money 1.5)}"
  println! \-> "{(shapes 42)}"
  println! \-> "{(braces 7)}"
  println! \-> "{(nested ())}"
  println! \-> "{(pattern_text ())}"
  println! \-> "{(quoted ())}"
  println! \-> "{(initial ())}"
  println! \-> "{(tag ())}"
  println! \-> "{(.len (magic ()))}"
  println! \-> "{(.count_bytes (ffi_name ()))}"
  println! \-> "{block}"
  -- A string with no interpolation takes the path it always took.
  println! \-> "plain, unchanged"
  ()
```
