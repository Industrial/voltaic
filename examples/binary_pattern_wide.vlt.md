# A wide binary pattern

A binary pattern of eight or nine bytes lowers to a slice pattern whose elements are wider
than rustfmt's `array_width` of sixty characters. rustfmt writes such a pattern one
element per line even when it would fit, so the emitter does the same and the output is
rustfmt-clean.

```voltaic
wide : &[u8] -> u32
wide bytes =
  | bytes is <<first_byte:8, second_byte:8, third_byte:8, fourth_byte:8, fifth_byte:8, sixth_byte:8, seventh_byte:8, eighth_byte:8>> = first_byte as u32 + eighth_byte as u32
  | _                                                                                                                                = 0

wider : &[u8] -> u32
wider bytes =
  | bytes is <<one:8, two:8, three:8, four:8, five:8, six:8, seven:8, eight:8, nine:8>> = one as u32 + nine as u32
  | _                                                                                   = 0

main : ()
main =
  println! \-> "{(wide (&[1, 2, 3, 4, 5, 6, 7, 8]))}"
  println! \-> "{(wider (&[1, 2, 3, 4, 5, 6, 7, 8, 9]))}"
  ()
```
