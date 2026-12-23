# shapes

Every shape `voltaic ts` prints, each in serde's default externally tagged JSON.

```voltaic
pub type Pair = (u32, String)

pub const LIMIT : u32 = 100
pub const GREETING : &str = "hello, \"world\"\n"
pub const RATIO : f64 = -0.5

@derive Debug Clone PartialEq
pub data Point
  pub x f64
  pub y f64

@derive Debug Clone Copy PartialEq Eq
pub data Meters u64

@derive Debug Clone Copy PartialEq Eq
pub data Marker = Marker

data Percent = 0..=100

@derive Debug Clone Copy PartialEq Eq
pub data Level
  = Low
  | Mid
  | High

@derive Debug Clone PartialEq
pub data Shape
  = Dot
  | Circle f64
  | Segment Point Point
  | Rect
    wide f64
    tall f64

@derive Debug Clone PartialEq
pub data Tree
  = Leaf
  | Node (Box Tree) (Box Tree)

@derive Debug Clone PartialEq
pub data Order
  pub id      u32
  pub level   Level
  pub done    Percent
  pub note    (Option String)
  pub tags    (Vec String)
  pub stock   (BTreeMap String i64)
  pub pair    Pair
  pub initial char
  pub shipped bool
  pub shape   Shape
  pub nothing ()
```
