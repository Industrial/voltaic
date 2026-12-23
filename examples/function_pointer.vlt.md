# Function pointers

Rust's function pointer type, `fn(A) -> B`, in a record field, a constructor's argument and
a signature, and a call through a field that holds one. `fn` is a keyword, so it is never
read as a type variable. In a field or a constructor the type is written unparenthesised,
since the arrow after `fn(…)` belongs to the pointer type.

`(op.f) x` calls the value in the field. Unparenthesised, `op.f x` is the method call
`op.f(x)`, so the parentheses say "the field", and the emitted Rust keeps them:
`(op.f)(x)`.

```voltaic
data Op
  f    fn(t) -> t
  seed t

data Strategy
  = Fold fn(i32, i32) -> i32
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

lifted : i32 -> (fn(i32) -> i32) -> i32
lifted x g = g x

main : ()
main =
  op = Op {
    f = twice,
    seed = 21,
  }
  println! \-> "{(applied op)}"
  println! \-> "{(folded (Fold add) 2 3)}"
  println! \-> "{(folded Keep 2 3)}"
  println! \-> "{(lifted 4 twice)}"
  ()
```
