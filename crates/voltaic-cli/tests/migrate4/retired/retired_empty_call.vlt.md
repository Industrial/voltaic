# The retired `()` argument list

Voltaic 4 calls a function or method with no arguments as `f!` (#509). A `()` written as
the empty argument list is `VLT0118`, and `voltaic migrate` respells it; `Ok ()` passes
the unit value to a constructor and is unchanged.

```voltaic
count : Vec i32 -> usize
count xs = xs.len ()

done : Result () String
done = Ok ()
```
