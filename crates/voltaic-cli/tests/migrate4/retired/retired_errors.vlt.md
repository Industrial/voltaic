# The retired `errors` declaration

An error type is a `data` whose variants end in their message in Voltaic 4 (#522).
`errors` is `VLT0118`, and `voltaic migrate` respells it.

```voltaic
errors ConfigError
  Missing String  "missing key: {0}"
```
