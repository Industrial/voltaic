# A ladder whose rows test one call

The parser folds rows that test the same scrutinee into one `match`, and keeps only the
first row's spelling in the tree, so `migrate4/bang_call` must respell every row, or the
rows no longer agree and the `match` is lost.

```voltaic
data Op
  = Plus
  | Other

  rust_text : Self -> Option (&'static str)
  rust_text =
    | it is Plus = Some "+"
    | _            = None

  shown : Self -> &'static str
  shown =
    | it.rust_text () is Some text = text
    | it.rust_text () is None      = "?"

main : ()
main =
  println! \-> "{Plus.shown ()} {Other.shown ()}"
  ()
```
