# The retired `newtype`

A one-field type is a `data` in Voltaic 4 (#522): `@repr transparent` then
`data Meters f64`. `newtype` is `VLT0118`, and `voltaic migrate` respells it.

```voltaic
@repr transparent
data Meters f64
```
