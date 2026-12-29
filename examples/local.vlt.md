# Declarations in a body

A function body can hold declarations, as a Rust `fn` body can hold items: an `import`,
a `data`, a `data` with messages, a `class` with an instance, a `const` and a `type`. Each is scoped
to the function. The program compiles with no rustc output, which shows that the
instance's `impl` and the constructor glob land inside the function with the type. `test`
is refused in a body with `VLT0112`, since rustc does not collect a nested `#[test]`, and a
bodiless `module` loads a file, which a block cannot do.

```voltaic
describe : i32 -> String
describe n =
  -- A local `import` scopes the name to this function, which is the one thing
  -- a module-scope `import` cannot do.
  import std.cmp.max

  -- `@derive` works unchanged, and the glob plan 53 added reaches the
  -- function body rather than the module — which is what lets `Deep` and
  -- `Pale` be written bare below.
  @derive Debug
  data Shade
    = Pale
    | Deep

  -- A local `data` with messages, with its `Display` impl and its variant
  -- glob. Three generated items from one declaration, all nested.
  data Bad
    = Negative u32 "negative: {0}"

  -- A `class` and an `instance` for it, which is the pair that proves the
  -- `impl` lands in the right place: an `impl` emitted at module scope for a
  -- type declared in a function body does not compile at all. It keeps the
  -- 3.x `instance` header: a block under `Shade` does not see a class
  -- declared in the same body (#786).
  class Named
    name : &Self -> &'static str

  instance Named Shade
    name : &Self -> &'static str
    name Deep = "deep"
    name _    = "pale"

  const LIMIT : i32 = 5

  type Level = i32

  -- And the alias is usable as a type immediately, in plan 52's `:`.
  lifted : Level = max n LIMIT

  shade =
    | lifted > LIMIT = Deep
    | _              = Pale

  "{.name shade} {LIMIT} {Negative 2} {shade | ?}"

main =
  print "{(describe 9)}"
  print "{(describe 1)}"
```
