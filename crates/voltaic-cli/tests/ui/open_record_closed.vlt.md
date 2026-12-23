# An open record without `..`

An open record ends in `..`. Without it the record type would be closed, and a closed
record is a `data` declaration.

```voltaic
label : &{ name String } -> String
label r = r.name.clone ()

main : ()
main = ()
```
