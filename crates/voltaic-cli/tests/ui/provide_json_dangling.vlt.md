# A dangling `$ref`

VLT0183: a `$ref` to a schema the file does not define has no type.

```voltaic
@voltaic::provide "schema/dangling.json"
module wire
  pub one : i32
  one = 1

main : ()
main = println! \-> "{(wire::one)}"
```
