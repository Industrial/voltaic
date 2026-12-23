# prefix_after_callee

#15 Q1, on the owner's ruling: `callee -b` and `callee *b` keep their binary
reading, and `VLT1005` says so when the left operand is a function or a method
that still wants an argument, with the spelling that passes it.

The three warnings below are `scale -b`, `y.push *b` and `y.max -z`. The
silent cases are the ones that are plainly arithmetic: a space on both sides,
a parenthesised argument, and a name that is not a function.

```voltaic
scale : i32 -> i32 -> i32
scale a b = a * b

negated : i32 -> i32
negated b = scale -b

pushed : Vec i32 -> i32 -> Vec i32
pushed y b =
  y.push *b
  y

larger : i32 -> i32 -> i32
larger x z = x.max -z

spaced : i32 -> i32
spaced b = scale - b

passed : i32 -> i32
passed b = scale (-b)

plain : i32 -> i32 -> i32
plain n m = n -m
```
