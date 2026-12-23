# A JSON Schema combinator outside the subset

VLT0182: `oneOf` is outside the subset the JSON Schema provider reads, and the refusal
names its line in the schema.

```voltaic
@voltaic::provide "schema/combinator.json"
module wire
  pub one : i32
  one = 1

main : ()
main = println! \-> "{(wire::one)}"
```
