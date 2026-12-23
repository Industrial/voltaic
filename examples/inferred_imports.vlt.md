# Imports the compiler infers

A page with no `import` of its own that names a std collection. The compiler adds the
`use` line, and it belongs below the page's `//!` module doc, since rustc rejects an
inner doc comment that follows an item (E0753). The program prints the count.

```voltaic
count : i32 -> usize
count n =
  mut m : HashMap i32 i32 = HashMap::new ()
  m.insert n n
  m.len ()

main : ()
main = println! \-> "{count 3}"
```
