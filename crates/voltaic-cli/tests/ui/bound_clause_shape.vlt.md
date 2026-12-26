# A malformed bound clause

A `=>` on a signature line that is not a bound clause. A clause entry is a trait, its
arguments and the variable it bounds, the variable last: `Into String t =>`
([doc 141 §4.1](<../../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)).
A bound between two lifetimes is not one: it goes in the signature's `where`, as
`where 'b: 'a`, and the help says so rather than reporting the token.

```voltaic
pick : 'b: 'a => &'a str -> &'b str -> usize
pick a b = a.len () + b.len ()

main : ()
main =
  println! \-> "{(pick "a" "bc")}"
  ()
```
