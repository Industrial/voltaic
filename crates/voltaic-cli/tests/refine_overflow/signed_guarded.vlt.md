# signed_guarded

The guarded form of `signed.vlt.md`: the row also requires `n < 1000`, so `n + 1` cannot overflow and the call is discharged.

```voltaic
positive : i32 -> i32
positive (n where n > 0) = n

bump : i32 -> i32
bump n =
  | n > 0 and n < 1000 = positive $ n + 1
  | _                  = 1
```
