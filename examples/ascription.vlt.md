# Type ascription

`e : T` states the type of an expression where nothing else does, and lowers to a typed
`let` or a turbofish as Rust needs. The lowering spans several lines, and the example's
golden checks that it is rustfmt-clean.
[Doc 56](<../docs/56 - 62 - Ascription Completion.md>) is the design.

```voltaic
errors Oops
  Bad u32  "bad {0}"
```

A row's pattern takes no type, so the error type is pinned by a typed binding that opens
the row's body: `e : Oops = …` annotates the binder the pattern introduced, in the row
that handles it.

```voltaic
explain : Result i32 Oops -> String
explain parsed =
  | parsed is Ok v  = "ok {v}"
  | parsed is Err e =
    e : Oops = e
    "error: {e}"

parse_one : &str -> Result usize Oops
parse_one raw = Ok $ raw.len ()
```

A `try` whose `?`s widen through `From` leaves its error type open, which rustc reports as
`E0282`. A typed binding at the statement pins it.

```voltaic
widened_outcome : Result usize Oops
widened_outcome =
  n = (parse_one "ok")?
  Ok $ n + 1

widened : bool
widened = (&widened_outcome).is_ok ()

main : ()
main =
  -- `e : T` states a type without naming a path.
  n = 1 : u64
  println! \-> "{n}"
  -- Ascription is the loosest thing in an expression: the sum is ascribed,
  -- not the `2`.
  total = 1 + 2 : u64
  println! \-> "{total}"
  -- A tight `::` is still a path, which is the half that would break every
  -- existing program if it went wrong.
  println! \-> "{(i32::max 1 9)}"
  -- A generic type survives verbatim — doc 03 §14.1 — and the value is an
  -- application, because `Some 1` is juxtaposition like everything else.
  wide = Some 1 : Option u8
  -- `wide` is `Some` by construction two lines up, so the panic is
  -- unreachable — doc 03 §12.7's lint is suppressed rather than argued with,
  -- and the attribute is consumed, so the `.vrs` below carries no trace of it.
  @voltaic::allow unwrap
  println! \-> "{(.unwrap wide)}"
  -- A multi-line lowering as a macro argument: `println!` keeps the call on
  -- one line and lets the block hang, which is the form rustfmt writes.
  println! \-> "{(1 + 1 : u64)}"
  -- Leaf 3's arm, and leaf 4's ascribed `try` block.
  println! \-> "{(explain (Ok 1))}"
  println! \-> "{(explain (Err (Bad 2)))}"
  println! \-> "{widened}"
  ()
```
