# A guard in a const comprehension

A guard leaves the length of the array a const comprehension fills unknown until it runs,
so a const comprehension takes none.

```voltaic
const ODD : [u32; 5] = [n | n in 0..10, n % 2 == 1]

main : ()
main =
  println! \-> "{ODD | ?}"
  ()
```
