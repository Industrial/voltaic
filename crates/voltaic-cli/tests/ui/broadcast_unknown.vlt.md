# A broadcast over an unknown type

Lattice cannot tell what `xs` is, because nothing writes its type, and a broadcast's
lowering is chosen from its operands' types. Refused rather than guessed.

```voltaic
main : ()
main =
  scaled = \xs -> xs .* 2
  println! \-> "{(scaled 1)}"
  ()
```
