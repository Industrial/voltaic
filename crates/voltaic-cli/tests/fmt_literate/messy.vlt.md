# Formatting a literate file

`voltaic fmt` formats the code in each `voltaic` block and leaves   this prose,
its    spacing and its    line breaks exactly as they are.

```voltaic
area : u32->u32
area   side =   side*side
```

A block marked `ignore` is prose, so it is left alone even though it is untidy:

```voltaic ignore
broken   =  (
```

```rust
fn   untouched ( ) { }
```

~~~vlt
main : ()
main =
  println!   "{(area 3)}"
  ()
~~~

The end.
