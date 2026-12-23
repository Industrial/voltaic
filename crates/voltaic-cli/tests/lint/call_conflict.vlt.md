# call_conflict

#645: VLT1004 for a call whose arguments disagree names the callee, prints no
raw type variable, and spans the call rather than the whole function.

```voltaic
add : i32 -> i32 -> i32
add a b = a + b

main : ()
main =
  x = add 1 "two"
  ()
```
