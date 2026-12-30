# Function pointers

Rust's function pointer type, `fn(A) -> B`, in a record field, a constructor's argument and
a signature, and a call through a field that holds one. A function type is a parenthesised
arrow, and its position decides the Rust type: in a field or a constructor's argument,
`(t -> t)` is the pointer `fn(T) -> T`; a parameter's arrow would be `impl Fn`, so in a
signature `fn (i32 -> i32)` asks for the pointer.

`(op.f) x` calls the value in the field. Unparenthesised, `op.f x` is the method call
`op.f(x)`, so the parentheses say "the field", and the emitted Rust keeps them:
`(op.f)(x)`.

```voltaic
data Op
  f    (t -> t)
  seed t

data Strategy
  = Fold (i32 -> i32 -> i32)
  | Keep

twice : i32 -> i32
twice n = n * 2

add : i32 -> i32 -> i32
add a b = a + b

applied : Op i32 -> i32
applied op = (op.f) op.seed

folded : Strategy -> i32 -> i32 -> i32
folded s a b =
  | s is Fold f = f a b
  | s is Keep   = a

lifted : i32 -> fn (i32 -> i32) -> i32
lifted x g = g x

main =
  op = Op f: twice seed: 21
  print "{(applied op)}"
  print "{(folded (Fold add) 2 3)}"
  print "{(folded Keep 2 3)}"
  print "{(lifted 4 twice)}"
```
