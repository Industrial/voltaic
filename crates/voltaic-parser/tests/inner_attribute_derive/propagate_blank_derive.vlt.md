# A propagate attribute, a blank line, a derive

The same shape with `@!voltaic::propagate` and `@derive Debug Clone` on `data Q`. `inner_attribute_derive.rs` checks that the `data` declaration is still found.

```voltaic
@!voltaic::propagate

@derive Debug Clone
data Q u8
```
