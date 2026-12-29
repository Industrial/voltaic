# Declared operators

Operator declarations are removed in Voltaic 4 by #536's census (`docs/CONSTRUCT_CENSUS.md`):
nothing outside this example declared one. This program must fail, which it does at its
first `infixl` with `VLT0118`. The nearest form is the call the operator stood for,
`merge a b`, which `voltaic migrate` writes (`docs/DECLINED.md`).

What follows is the example the construct had.

`infixl 6 <+> = merge` gives a spelling and a fixity to a function that already exists. It
emits no item: `a <+> b` becomes `merge(a, b)`, so nothing is declared or renamed. `infixl`
and `infixr` associate left and right, and `infix` does not chain at all, so
`a <=> b <=> c` is `VLT0125`. Every declared operator binds more loosely than arithmetic.
[Doc 84](<../../docs/84 - 90 - Operator Declaration.md>) is the design.

`merge` extends one set with another. `union` is a Voltaic keyword, so the method is not
called by that name.

```voltaic
merge : BTreeSet u32 -> BTreeSet u32 -> BTreeSet u32
merge a b =
  -- Written out rather than piped through `.union`, because `union` is a Voltaic
  -- keyword (plan 45 gave it the `data` slot) and so has no method spelling.
  mut out = a
  out.extend b
  out

diff : u32 -> u32 -> u32
diff n m = n - m

set : &[u32] -> BTreeSet u32
set xs = xs.iter ().copied ().collect ()
```

`<+>` is `merge`, left-associative at precedence 6.

```voltaic
infixl 6 <+> = merge
```

`<->` is `diff`, right-associative at precedence 2.

```voltaic
infixr 2 <-> = diff
```

`<=>` is `u32::max`, and does not chain.

```voltaic
infix 4 <=> = u32::max
```

`a <+> b <+> c` left-associates to `merge(merge(a, b), c)`. `diff` is not associative, so
`9 <-> 4 <-> 2` prints 7 for the right-associative reading where the left would print 3.
`9 <-> 2 + 3` is `diff 9 (2 + 3)`.

```voltaic
pub main : ()
main =
  a      = set $ &[1, 2]
  b      = set $ &[2, 3]
  c      = set $ &[9]
  joined = a <+> b <+> c
  println! \-> "{joined | ?}"
  -- `9 <-> 4 <-> 2` right-associates to `diff 9 (diff 4 2)` = 7. The
  -- left-associative reading would be `diff (diff 9 4) 2` = 3.
  stepped = 9 <-> 4 <-> 2
  println! \-> "{stepped}"
  -- Every user operator binds looser than arithmetic — `Fixity::powers` has
  -- the interleave table — so this is `diff 9 (2 + 3)` = 4, not
  -- `diff 9 2 + 3` = 10.
  mixed = 9 <-> 2 + 3
  println! \-> "{mixed}"
  -- Non-associative, used once, which is legal.
  larger = 7 <=> 4
  println! \-> "{larger}"
  ()
```
