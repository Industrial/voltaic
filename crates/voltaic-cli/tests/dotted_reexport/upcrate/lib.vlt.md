# The upstream crate's root

It re-exports `Thing` with a dotted single-name import and `Other` with `::`, from two modules so `voltaic fmt` keeps them as two lines (#702).

```voltaic
pub module inner
pub module outer

pub import inner.Thing
pub import outer::Other
```
