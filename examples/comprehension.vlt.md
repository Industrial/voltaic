# Comprehensions

`[e | x in xs, guard]` builds a collection from generators and guards, and shares its
brackets with the list literal. Square brackets collect into a `Vec` and braces into a
`BTreeSet`, and an ascription chooses another container. A generator reads `in`, since
`<-` is the bind arrow. The program prints counts, so a guard applied to the wrong binder,
or generators nested the wrong way round, prints the wrong number.
[Doc 18 §3.2](<../docs/18 - Haskell.md>) specifies comprehensions, and
[doc 30](<../docs/30 - Bind.md>) the generator word.

```voltaic
main : ()
main =
  -- A list literal is Rust's array literal, unchanged.
  xs = [1, 2, 3, 4]
  println! \-> "{(.len xs)}"

  -- An ascribed list literal is doc 18 §6's third lowering: the container is
  -- named in the ascription, so the value is `C::from([…])`.
  owned = [1, 2, 3] : Vec i32
  println! \-> "{(.len owned)}"

  -- One generator. The brackets choose the container (#314): an unascribed
  -- `[..]` bound to a name collects into a `Vec`, so no ascription is needed.
  doubled = [n * 2 | n in xs]
  println! \-> "{((doubled.iter ()).sum () : i32)}"

  -- A guard. `filter_map` hands the closure the *value*, so the guard reads
  -- as written — §3.2's own lowering uses `filter`, whose closure receives a
  -- reference and so needs a `*` Voltaic cannot know to insert.
  odd = [n | n in xs, n % 2 == 1]
  println! \-> "{(.len odd)}"

  -- Two generators and a guard, which is §3.2's own example. The source is a
  -- range, so the receiver needs its parentheses: `1..3.into_iter()` would
  -- be `1..(3.into_iter())`. An ascription is still legal and still wins.
  pairs = [x * y | x in 1..4, y in 1..4, x != y] : Vec i32
  println! \-> "{(.len pairs)}"

  -- Braces collect into a `BTreeSet`; an ascription overrides that default,
  -- here to a hashed set.
  seen = {c | c in xs} : std::collections::HashSet i32
  println! \-> "{(.len seen)}"
  ordered = {c | c in xs}
  println! \-> "{(.len ordered)}"
  ()
```
