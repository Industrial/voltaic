# declined

Everything outside the fragment is listed with a reason, and nothing that depends on it is printed.

```voltaic
pub data Borrowed
  pub text &'a str

data Unit u => Tagged u
  pub count u32

pub data Applied
  pub inner (f String)

pub data Short
  pub kept (Pair u32)

pub data Pair
  pub left  a
  pub right b

pub data Bare
  pub pair Pair

pub data Handle
  pub cursor (Option (Option u32))

pub data Holder
  pub handle Handle

pub data Kept
  pub count u32

pub const DOUBLED : u32 = 2 * 3
pub const default : u32 = 1
pub const isKept : bool = true

pub twice : u32 -> u32
twice n = n * 2

@derive Debug
@serde rename_all "camelCase"
pub data Renamed
  pub first_name String
```
