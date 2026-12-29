# work

The work tree of `diff_semantic.rs`'s scratch repository: `total` is relaid and its local
renamed, `step`'s body changed, `scale`'s type changed, `old_name` renamed, `dropped` removed
and `fresh` added.

```voltaic
pub total : u64 -> u64
total count = count + 1

pub step : u64 -> u64
step n = n + 20

pub scale : u32 -> u32
scale n = n * 3

new_name : u64 -> u64
new_name n = n * 4

pub fresh : u64 -> u64
fresh n = n * 6
```
