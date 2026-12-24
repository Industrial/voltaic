# A rename that would capture

`probe_rename` would rename `probe_local` to a name this page already uses, so the alpha
gate refuses it and the page is left as it was.

```voltaic
pub pick : u64 -> u64 -> u64
pick n probe_renamed =
  probe_local = n + 1
  probe_local * probe_renamed
```
