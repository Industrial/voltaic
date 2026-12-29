# Pattern synonyms

Pattern synonyms are removed in Voltaic 4 by #536's census (`docs/CONSTRUCT_CENSUS.md`):
nothing outside this example declared one. This program must fail, which it does at its
first `pattern` with `VLT0118`. The nearest form is the pattern written out where it is
used, which `voltaic migrate` substitutes (`docs/DECLINED.md`).

What follows is the example the construct had.

`pattern Name params = pattern` gives a pattern a name. A use is replaced by the pattern
when the Rust is emitted, so rustc checks the written-out form as it would any other:
exhaustiveness, field names, types and binding modes. `pattern` is a keyword only when an
upper-case name follows it, so it can still be a field name.
[Doc 81](<../../docs/81 - 87 - Pattern Abstraction.md>) is the design.

`Origin` has no parameters. `Both a b` has formal parameters: a use writes its own binders
and they are substituted by position, so no name appears that the author did not write.

```voltaic
pattern Origin = (0, 0)

pattern Both a b = (Some a, Some b)
```

A synonym as an equation's pattern. The parameter takes a generated name, since an
upper-case name is a constructor, not a binder.

```voltaic
describe : (i32, i32) -> &'static str
describe Origin = "the origin"
describe _      = "elsewhere"
```

`Both l r` substitutes `l` and `r` into `(Some a, Some b)`, giving `(Some(l), Some(r))`,
and binds them here.

```voltaic
added : (Option i32, Option i32) -> i32
added (Both l r) = l + r
added _          = 0
```

A synonym nested inside another pattern.

```voltaic
holds_origin : Option (i32, i32) -> bool
holds_origin (Some Origin) = true
holds_origin _             = false

main : ()
main =
  println! \-> "{(describe (0, 0))}"
  println! \-> "{(describe (1, 2))}"
  println! \-> "{(added (Some 3, Some 4))}"
  println! \-> "{(added (None, Some 4))}"
  println! \-> "{(holds_origin (Some (0, 0)))}"
  ()
```
