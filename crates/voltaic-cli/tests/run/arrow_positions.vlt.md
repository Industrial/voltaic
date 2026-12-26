# arrow_positions

#525 (doc 141 §6.1): a function type is a parenthesised arrow, and its position decides the
Rust type. A parameter's arrow is `impl Fn`, curried arrows uncurried; a result's arrow is
`impl Fn`; a field's, a type argument's and anything else's is a `fn` pointer. A
contextual prefix overrides the default: `fn (…)` is the pointer wherever it stands,
`dyn (…)` is `dyn Fn`, and `impl FnOnce (…)` names its trait. An arrow nested in a
parameter's own arrow is a pointer too.

```voltaic
apply : (i32 -> i32) -> i32 -> i32
apply f x = f x

both : (i32 -> i32 -> i32) -> i32
both f = f 1 2

adder : i32 -> (i32 -> i32)
adder n = move \x -> x + n

data Op
  f    (t -> t)
  seed t

lifted : i32 -> fn (i32 -> i32) -> i32
lifted x g = g x

boxed : Box (dyn (u8 -> u8)) -> u8
boxed b = b 3

once : impl FnOnce (u8 -> u8) -> u8
once g = g 4

table : Vec (u8 -> u8) -> usize
table fs = fs.len ()

lifts : ((u8 -> u8) -> u8) -> u8
lifts f = f bump

bump : u8 -> u8
bump n = n + 1

double : i32 -> i32
double x = x * 2

main =
  op = Op
    f: double
    seed: 5
  added = adder 2
  print "{apply double 3} {both (\a b -> a + b)} {added 5} {lifted 4 double}"
  print "{(op.f) op.seed} {boxed (Box::new (\x -> x + 1))} {once (\x -> x)}"
  print "{table (Vec::new ())} {lifts (\g -> g 9)}"
```
