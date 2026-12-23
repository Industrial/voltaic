```voltaic
import std::collections::BTreeMap

import serde::{Deserialize, Serialize}
```

The contract of the round trip: serde encodes and decodes these through the Rust `voltaic build` emits, and the guards `voltaic ts` prints read the same JSON. The page opens with a code block, not a heading and an introduction, because `tests/roundtrip.rs` `include!`s the generated Rust and an inner doc comment cannot be included.

```voltaic
pub type Pair = (u32, String)

@derive Debug Clone PartialEq Serialize Deserialize
pub data Point
  pub x f64
  pub y f64

@derive Debug Clone Copy PartialEq Eq Serialize Deserialize
pub data Meters u64

@derive Debug Clone Copy PartialEq Eq Serialize Deserialize
pub data Marker = Marker

@derive Debug Clone Copy PartialEq Eq Serialize Deserialize
pub data Percent = 0..=100

@derive Debug Clone Copy PartialEq Eq Serialize Deserialize
pub data Level
  = Low
  | Mid
  | High

@derive Debug Clone PartialEq Serialize Deserialize
pub data Shape
  = Dot
  | Circle f64
  | Segment Point Point
  | Rect
    wide f64
    tall f64

@derive Debug Clone PartialEq Serialize Deserialize
pub data Tree
  = Leaf
  | Node (Box Tree) (Box Tree)

@derive Debug Clone PartialEq Serialize Deserialize
pub data Page
  pub items (Vec a)
  pub next  (Option u32)
  pub label b

@derive Debug Clone PartialEq Serialize Deserialize
pub data Outcome
  = Done a
  | Failed
    code   u16
    detail e
  | Pending

pub type Row a = Page a String

@derive Debug Clone PartialEq Serialize Deserialize
pub data Order
  pub id      u32
  pub level   Level
  pub length  Meters
  pub done    Percent
  pub marker  Marker
  pub note    (Option String)
  pub tags    (Vec String)
  pub stock   (BTreeMap String i64)
  pub pair    Pair
  pub initial char
  pub shipped bool
  pub shape   Shape
  pub tree    Tree
  pub nothing ()
  pub rows    (Row Point)
  pub result  (Outcome (Vec Level) String)
```
