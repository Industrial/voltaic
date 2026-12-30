# The retired `unsafe`, `union`, `static` and `extern`

Voltaic 4 writes these in a `rust` block (#524). Each word is `VLT0118`, and
`voltaic migrate` moves the construct; `extern` stays in a signature, where it marks an
export.

```voltaic
static LIMIT : u32 = 10

union Word
  whole u32
  bytes [u8; 4]

read : &Word -> u32
read w = unsafe
  w.whole
```
