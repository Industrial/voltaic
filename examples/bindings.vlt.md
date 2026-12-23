# Module-scope values

A top-level binding with no parameters is a value, and its use site is the name alone:
`LIMIT`, never `LIMIT ()`. The case of the name and the shape of the body decide what Rust
item it becomes, and the use site looks the same either way, so the generated Rust and the
printed output are what tell the kinds apart.
[Doc 53](<../docs/53 - 59 - Value Bindings.md>) is the design.

A literal body under an upper-case name is a `const`, with no keyword written.

```voltaic
LIMIT : usize
LIMIT = 1024

GREETING : &'static str
GREETING = "hello"
```

An attribute makes it a function instead, since attributes such as `#[inline]` are
written for functions.

```voltaic
@allow non_snake_case
BANNER : &'static str
BANNER = "attributed"
```

A literal body under a lower-case name stays a function, which keeps rustc's
`non_upper_case_globals` lint quiet. The use site is still the bare name.

```voltaic
block : &'static str
block = "indented"
```

A body that does work is a function, and runs again at every use.

```voltaic
built : u32
built =
  println! \-> "built"
  7
```

A value inside an inline `module` is reached by its path. A module with no body is in
another file and contributes nothing here.

```voltaic
module inner
  pub depth : u32
  depth = 2 + 1
```

A bare name is the binding's value, so passing the function itself is written as a
nullary lambda. `f ()` keeps its parentheses, because `f` is a parameter, not a binding
this file declares.

```voltaic
twice : impl Fn() -> u32 -> u32
twice f = f () + f ()

main : ()
main =
  println! \-> "{LIMIT}"
  println! \-> "{GREETING}"
  println! \-> "{BANNER}"
  println! \-> "{block}"
  println! \-> "{inner::depth}"
  -- The case only a run catches. `built` prints once per call, so this prints
  -- `built` **twice** and then 14; a memoised binding would print it once.
  println! \-> "{(twice (\ -> built))}"
  ()
```
