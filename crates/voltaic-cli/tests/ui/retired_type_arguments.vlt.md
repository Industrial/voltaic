# Type arguments in angle brackets

`VLT0118` — type arguments in `<…>` are retired.

`Vec<i32>` is written `Vec i32`. The refusal names the juxtaposed spelling. The kept forms
(`kept_type_arguments` in `tests/run/`) are untouched.

```voltaic
first : &Vec<i32> -> i32
first xs = 0

main : ()
main = ()
```
