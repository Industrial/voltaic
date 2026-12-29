# The removed pattern synonym

#536's census removed pattern synonyms (`docs/DECLINED.md`). A declaration still parses, so
`voltaic migrate` can read it and write the pattern out at each use, but anywhere else it
is `VLT0118`, once per declaration, whose help shows the substitution.

```voltaic
pattern Origin = (0, 0)

pattern Both a b = (Some a, Some b)

at_origin : (i32, i32) -> bool
at_origin Origin = true
at_origin _      = false
```
