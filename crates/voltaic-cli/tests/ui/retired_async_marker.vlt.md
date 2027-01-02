# The retired written `async`

`async` is inferred from what a function awaits (#520), so a written marker after the
signature's `:` is `VLT0118`, awaiting or not: `quadruple` awaits `double` and needs
nothing, and `double`, which awaits nothing, takes `@async` above its signature. An
`async` that opens a block stays, as the owner ruled on 2027-01-01.

```voltaic
double : async i32 -> i32
double n = n * 2

quadruple : async i32 -> i32
quadruple n =
  once <- double n
  twice <- double once
  twice

@async
later : i32
later =
  work = async move
    n <- double 7
    n + 1
  n <- work
  n
```
