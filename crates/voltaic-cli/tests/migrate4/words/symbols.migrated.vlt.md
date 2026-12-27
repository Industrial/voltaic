# Boolean symbols become words

Step 3 of the `words` rewrite: `&&`, `||` and prefix `!` are written `and`, `or` and `not`,
token for token, so the Rust is byte-identical. `!!x` gains a space in each `not`, and an
interpolation is rewritten in place.

```voltaic
ready : bool -> bool -> bool -> bool
ready loaded stale forced = loaded and not stale or forced

bucket : Option u8 -> u8
bucket o =
  | o is Some n and n > 5 = 1
  | _                     = 0

main : ()
main =
  yes = true
  no  = false
  print "{(ready yes no no)} {not not yes} {not (yes and no)} {(bucket (Some 7))}"
  ()
```
