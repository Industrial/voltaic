# A chain in a method and a function

Iterator chains collected into a `Vec`, in a `gaps` method and in `doubled`, among chains the lowering must leave alone. `verifiable.rs` checks that the collected ones become a loop pushing into `__vlt_out` and the others are kept as written.

```voltaic
pub data Table
  rows (Vec (Option u32))

  pub gaps : Vec usize
  gaps = ((rows.iter ().enumerate ().filter (\pair -> pair.1.is_none ())).map (\pair -> pair.0 + 1)).collect ()

pub doubled : &[u32] -> Vec u32
doubled numbers =
  twice : Vec u32 = (numbers.iter ().map (\n -> n * 2)).collect ()
  twice

pub lengths : &[&str] -> Vec (Option usize)
lengths words = (words.iter ().map (\w -> Some (w.len ().checked_sub 1)?)).collect ()

double : &u32 -> u32
double n = n * 2

pub by_name : &[u32] -> Vec u32
by_name numbers = (numbers.iter ().map double).collect ()

pub initials : &[&str] -> String
initials words =
  joined : String = (words.iter ().map (\w -> w.chars ().next ().unwrap_or '?')).collect ()
  joined
```
