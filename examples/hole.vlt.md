# The application hole

`_` in an argument position is a closure parameter: `add _ 1` is `|x| add(x, 1)`. The
hole works whatever the callee, so it reaches what partial application cannot: a Rust path,
a method, a `where` local, a lambda parameter and an imported name all have no known arity,
and `n` holes make an `n`-parameter closure without asking. A hole can stand in any
position, not only a suffix. [Doc 79](<../docs/79 - 85 - The Application Hole.md>) is the
design.

`_` has four jobs, and position decides between them: in an argument it is a hole, in a
pattern a wildcard, in a type Rust's inferred type, and as the target of `:=` Rust's
discard. `main` writes three of them.

```voltaic
import std::cmp::max
```

An ordinary two-argument function, for the holes to be taken out of.

```voltaic
add : i32 -> i32 -> i32
add a b = a + b
```

A function whose first parameter is a function, for the nested case.

```voltaic
twice : impl Fn(i32) -> i32 -> i32 -> i32
twice f x = f $ f x
```

A `_` in a parameter pattern discards, and its generated name begins with an underscore.

```voltaic
pick : i32 -> i32 -> i32
pick a _ = a
```

`main` takes holes out of a Rust path, `String::from _`; a method awaiting its receiver,
`.trim _`; a method's middle argument, `.insert "a" _ (&mut counts)`; two positions at
once, numbered left to right; an inner application, where the hole belongs to the nearest
callee on its left; and an imported name, `max _ 0`.

```voltaic
main : ()
main =
  -- 1. **A Rust path.** `String::from` has no Voltaic signature, so plan 56 §1.5
  -- records it as *"passable, not curryable"* — and §6 of that row flags the
  -- reader who expects otherwise. This is the spelling for them.
  -- Two statements rather than one: the emitter cannot break a method chain
  -- (plan 51 found that and plan 58 owns it), and rustfmt's `chain_width`
  -- breaks the one-liner — so a single pipeline here would be output rustfmt
  -- rewrites, which `generated_rust_is_rustfmt_clean` refuses.
  borrowed = ["a", "bb"]
  made = borrowed.into_iter ().map (String::from _)
  owned : Vec String = made.collect ()

  -- 2. **A method awaiting its receiver**, which was unwritable before this row
  -- and is the case worth the most. `(.trim)` is *not* it: a `.name` followed by
  -- `)` is the **selector**, so it emits `|x| x.trim` — a field access, which
  -- rustc answers with `E0615`, *"attempted to take value of method"*. The
  -- README's own table claims `.trim` is `|x| x.trim()` and that claim is
  -- false. With a hole it is true.
  trimmed : Vec (&str) = (owned.iter ().map (.trim _)).collect ()

  -- 3. **A method's middle argument.** The receiver is last (plan 57), the map
  -- is supplied, the key is supplied, and the *middle* argument is abstracted.
  -- No prefix-based mechanism can express this: currying takes a suffix.
  mut counts : HashMap (&str) i32 = HashMap::new ()
  -- `mut`, because the closure captures `&mut counts` and so is `FnMut` —
  -- rustc judging the capture, which is plan 56 §1.3s standing position.
  mut set_a = .insert "a" _ (&mut counts)
  set_a 10

  -- 4. **Two holes**, numbered left to right.
  both = add _ _

  -- 5. **Nesting.** The closure's extent is the **innermost enclosing
  -- application**, so the hole belongs to the inner `add` and not the outer
  -- one. A reader finds a hole's binder by looking left to the nearest callee.
  shifted = twice (add _ 1) 5

  -- 6. **An imported bare name.** `max` arrives through `import` and plan 56
  -- §11.1 lists exactly that as permanently unknown-arity.
  floor = max _ 0

  -- The `:=` discard, which is the one expression position where `_` keeps its
  -- old meaning. It emits Rust's own `_ = …`, and it is here so that the
  -- distinction is in the corpus rather than only in a comment.
  _ := pick 1 2

  println! \-> "{(.len owned)} {trimmed | ?} {(.get (&"a") (&counts)) | ?} {(both 3 4)} {shifted} {(floor (-3))}"
  ()
```
