# propagate_written_dollar_option

[#759](https://github.com/Industrial/voltaic/issues/759): a `?` written after a bracketed `f a $ &b`, where `f` returns an `Option`, applies to the whole call. Propagating, it once went on the partial application `f a` as well, giving `f(a)?(&b)?`, which rustc rejects; `report_site` now covers the callee of the outer call ([doc 140 §7.2](<../../../../docs/140 - 141 - What Is Implicit.md#72-the-lowering>)).

```voltaic
picked : usize -> &str -> Option char
picked at text = text.chars ().nth at

first_two : &str -> Option (char, char)
first_two text =
  owned = text.to_string ()
  a     = (picked 0 $ &owned)?
  b     = (picked 1 $ &owned)?
  Some (a, b)

main : ()
main =
  println! \-> "{(first_two "ab").is_some ()} {(first_two "a").is_some ()}"
  ()
```
