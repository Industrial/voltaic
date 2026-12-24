# Every shape a page holds

The input `migrate4.rs` runs the 4.0 framework over, with each Markdown shape a page can
hold, by [doc 142 §2.6](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#26-tests-batch-2-a-adds>).
The probe rewrite renames `probe_local` on code lines only, so this prose keeps the name.

`twice` doubles its argument through a local, and this paragraph documents it.

```voltaic
@!voltaic::propagate

pub twice : u64 -> u64
twice n =
  probe_local = n + n
  probe_local
```

A Rust sample, which is prose to the migrator:

```rust
let probe_local = 1;
```

A block the compiler does not read:

```voltaic ignore
probe_local = 2
```

````voltaic
pub fence : &'static str
fence = "```"
````

This paragraph sits above a test, which takes no documentation.

```voltaic
test "twice doubles"
  twice 2 == 4
```

And this one has no item after it at all.
