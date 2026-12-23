# A binding the evaluator takes long over

`slow` is a constant. The fake evaluator in `evaluate/voltaic.sh` sleeps when asked for it, so `evaluate.rs` can check that a batch past its wall clock is cancelled and that a new save replaces a running one.

```voltaic
slow : i32
slow = 1
```
