# The retired `@!voltaic::propagate`

Errors propagate by default in Voltaic 4 (#513), so the attribute that turned it on says
nothing. `VLT0118`, after the file's analysis, and
`voltaic migrate --only propagate_default` deletes it.

```voltaic
@!voltaic::propagate

parsed : &str -> Result u32 std.num.ParseIntError
parsed text = Ok $ text.parse!
```
