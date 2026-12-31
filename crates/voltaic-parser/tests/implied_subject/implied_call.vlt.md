# The implied subject called with `!`

A bare `len!` in a parameter's `where` is the no-argument call of a member, `xs.len!`, as a
bare `len` is the member itself. `implied_subject.rs` parses it and checks that both calls
are method calls on `xs`. There is no spelled-out twin, because `voltaic fmt` writes
`xs.len!` back as `len!`.

```voltaic
head : &[i64] -> i64
head (xs where len! > 0 and len! - 1 < limit) = xs[0]
```
