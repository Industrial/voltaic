# The retired written `const` on a module-scope value

A module-scope value `NAME : T = v` is a `const` without the keyword (#521), so a written
`const` on one is `VLT0118`, by the owner's ruling of 2027-01-02. An associated constant,
which names its type, and a local `const` keep the keyword, and neither is refused here.

```voltaic
const LIMIT : u32 = 10

pub const OPEN : u32 = 1

data Square = Square

const CORNERS Square : u32 = 4

main =
  const LOCAL : u32 = 2
  print "{LIMIT} {OPEN} {LOCAL}"
```
