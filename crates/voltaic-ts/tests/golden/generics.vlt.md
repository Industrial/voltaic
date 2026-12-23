# generics

Generic declarations: each type parameter becomes a TypeScript type parameter, and its guard takes one guard per parameter.

```voltaic
@derive Debug Clone PartialEq
pub data Wrapper a

@derive Debug Clone PartialEq
pub data Both a a

@derive Debug Clone PartialEq
pub data Page
  pub items (Vec a)
  pub next  (Option u32)
  pub label b

@derive Debug Clone PartialEq
pub data Outcome
  = Done a
  | Failed
    code   u16
    detail e
  | Pending

@derive Debug Clone PartialEq
pub data List
  = Nil
  | Cons a (Box (List a))

pub type Row a = Page a String
pub type Rows a b = Vec (Page a b)

@derive Debug Clone PartialEq
pub data Report
  pub id      (Wrapper u32)
  pub pages   (Rows u8 String)
  pub first   (Row bool)
  pub result  (Outcome (List i64) String)
  pub nested  (Wrapper (Wrapper (Option String)))
  pub entries (BTreeMap String (Both f64))
```
