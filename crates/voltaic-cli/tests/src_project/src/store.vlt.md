# store

The stock: items, and what can go wrong changing them. `add` and `remove` write no receiver: both change `items` through a method of `Vec`, so both are inferred `&mut Self` (#647).

```voltaic
import crate::app::money

pub data StoreError
  = Missing String "no such item: {0}"
  | Short u32 u32 "only {0} in stock, wanted {1}"

pub data Item
  pub name  String
  pub qty   u32
  pub cents u64

  pub value = qty as u64 * cents

pub data Inventory
  pub items (Vec Item)

  pub add : &str -> u32 -> u64 -> ()
  add name qty cents =
    items.push $ Item {
      name = name.to_string (),
      qty,
      cents,
    }
    ()

  pub remove : &str -> u32 -> Result u32 StoreError
  remove name qty =
    Some item = items.iter_mut ().find (\i -> i.name == name) else return Err $ Missing $ name.to_string ()
    | item.qty < qty =
      return Err $ Short item.qty qty
    item.qty -= qty
    Ok item.qty

  pub total = (items.iter ().map (\i -> i.value ())).sum () : u64

  pub report : String
  report =
    lines : Vec String = (items.iter ().map (\i -> "{i.name | <6} x{i.qty | <4} {money (i.value ())}")).collect ()
    lines.join "\n"

pub empty : Inventory
empty = Inventory {
  items = Vec::new (),
}
```
