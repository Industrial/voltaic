# The retired `name! \->` macro call

Voltaic 4 calls a macro like a function, `assert_eq a b` (#510). `name! \->` is
`VLT0118`, and `voltaic migrate` respells it.

```voltaic
listed : Vec i32
listed = vec! \-> 1 \-> 2
```
