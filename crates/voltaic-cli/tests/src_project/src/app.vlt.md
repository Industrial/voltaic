# app

The program: fill an inventory and report on it. `empty` is a function of `store.vlt` that takes nothing, so its bare name is a call here as it is there, and `remove` is a member declared there whose `Result` this file's `else` discharges (#647).

```voltaic
import crate::store::{Inventory, empty}

pub money : u64 -> String
money cents = "${cents / 100}.{cents % 100 | 02}"

stocked : Inventory
stocked =
  mut inv = empty
  inv.add "bolt" 100 5
  inv.add "gear" 4 1250
  inv.add "nut" 250 2
  inv

pub run : String
run =
  mut inv = stocked
  sold    = (inv.remove "gear" 3 else 0)
  problem = (inv.remove "gear" 3).map_err (\e -> e.to_string ())
  missing = (inv.remove "cog" 1).map_err (\e -> e.to_string ())
  "{inv.report ()}\ntotal {money (inv.total ())}\n{sold} gear left; {problem | ?}; {missing | ?}"
```
