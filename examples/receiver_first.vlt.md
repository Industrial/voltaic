# Receiver-first calls

`x.f y` calls `f` with `x` as its first argument, so a call reads in the order it runs and
a chain reads left to right. `f x` is a free function and `x.f y` the same function with
the receiver first. `x.f ()` calls a method with no arguments; the `()` is what separates
it from the field read `x.f`.
[Doc 87 §1.2](<../docs/87 - Voltaic 2 Surface Design.md>) is the design.

`raised` passes one argument, juxtaposed, with no parentheses or commas.

```voltaic
raised : u64 -> u64
raised n = n.max 3
```

Two arguments after the receiver.

```voltaic
clamped : u64 -> u64
clamped n = n.clamp 2 8
```

A parenthesised argument is ordinary grouping: `s.find ("h")` and `s.find "h"` are the same
program.

```voltaic
located : &str -> Option usize
located s = ~s.find "h"
```

In a chain, each `.name` takes the expression to its left as its receiver. A link with
arguments is bracketed, or the next `.name` would attach to its last argument.

```voltaic
narrowed : u64 -> u64
narrowed n = (n.max 3).min 8
```

Links with no arguments chain with nothing between them.

```voltaic
bits_of : &str -> u32
bits_of s = s.len ().count_ones ()
```

A mixed chain: only the receiver of the link with arguments needs brackets.

```voltaic
trimmed_width : &str -> usize
trimmed_width s = (s.trim ().replacen "a" "bb" 1).len ()
```

A hole in an argument makes a closure with the receiver still first: `base.wrapping_add _`
is `|v| base.wrapping_add(v)`. The closure is bound to a name and then called, since a
hole closure in callee position miscompiles
([doc 79](<../docs/79 - 85 - The Application Hole.md>)).

```voltaic
bumped : u64
bumped =
  base : u64 = 10
  add        = base.wrapping_add _
  add 5

main : ()
main =
  println! \-> "{(raised 1)} {(raised 9)}"
  println! \-> "{(clamped 1)} {(clamped 5)} {(clamped 99)}"
  println! \-> "{(.unwrap_or 99 (located "high"))} {(.unwrap_or 99 (located "zzz"))}"
  println! \-> "{(narrowed 1)} {(narrowed 5)} {(narrowed 99)}"
  println! \-> "{(bits_of "abc")} {(bits_of "")}"
  println! \-> "{(trimmed_width "  a  ")} {(trimmed_width "xyz")}"
  println! \-> "{bumped}"
  ()
```
