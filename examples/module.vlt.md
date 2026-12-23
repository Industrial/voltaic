# Imports and modules

`import` brings a path into scope, with `as` to rename and braces to group, and `::`
separates every path, so `.` always means a field or a method. `module name` with an
indented body is an inline module, whose members need `pub` to be reached from outside.
A `test` block lands in the test module of the module it is written in. A bodiless
`module name`, which loads a sibling file, is in `cargo-project/`.
[Doc 19](<../docs/19 - 14 - Paths, Imports and Modules.md>) is the design.

```voltaic
import std::collections::BTreeMap as Sorted
```

A grouped import with `self`.

```voltaic
import std::fmt::{self, Write}
```

An inline module. Modules nest, and the `test` inside `inner` lands in `inner`'s own test
module, beside the file's.

```voltaic
module inner
  pub hello : &'static str
  hello = "hi"

  -- Modules nest, because nothing in Rust stops them either.
  pub module deeper
    pub deep : u32
    deep = 1

  -- A `test` block inside a module body lands in **that** module's test
  -- module, not the file's. Both exist in the output below.
  test "inner sees its own module"
    assert! \-> hello () == "hi"
```

The imports are used, so rustc has nothing to report. Each map is bound by a `where` local
before `.len` reads it.

```voltaic
sizes : usize
sizes = a.len () + b.len ()
  where
    a = HashMap::new () : HashMap String u32
    b = Sorted::new () : Sorted String u32

write_ok : &mut String -> fmt::Result
write_ok s = s.write_str "ok"

main : ()
main =
  println! \-> "{sizes}"
  println! \-> "{inner::hello}"
  println! \-> "{inner::deeper::deep}"
  -- The `fmt` import is used by `write_ok`'s return type, and `write_ok` is
  -- called here so rustc has nothing to say about either.
  mut buffer = String::new () : String
  println! \-> "{(.is_ok (write_ok (&mut buffer)))}"
  ()

test "the file has its own test module"
  assert! \-> sizes == 0
```
