# Rust's newline-less `print!`

`print! \-> "…"` is the one macro call `macro_call` never takes: `print` lowers to
`println!` and `std.print` to `std::print!`, so neither keeps the Rust. Its `\->` is still
in the file, and `lambda` refuses it as manual, by name.

```voltaic
main : ()
main =
  print! \-> "no newline"
  ()
```
