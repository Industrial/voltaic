# Inside bodies

A program for `rows.rs`, which solves it with Lattice and checks the case its name gives: inside bodies. The test concerns the effect rows Lattice infers from a program ([doc 93](<../../../../docs/93 - 95 - Effect Rows.md>)).

```voltaic
in_for : Vec String -> ()
in_for paths =
  mut it = paths.iter ()
  loop
    Some path = it.next () else break
    println! \-> "{path}"
  ()

in_while : bool -> ()
in_while go =
  loop
    | !go =
      break
    println! \-> "tick"
  ()

in_loop : ()
in_loop =
  loop
    println! \-> "once"
    break
  ()

in_condition : u8
in_condition =
  | (std::env::var "HOME").is_ok () = 1
  | _                               = 0

in_case : Option u8 -> u8
in_case held =
  | held is Some n =
    println! \-> "{n}"
    n
  | held is None   = 0

in_comprehension : Vec String -> Vec bool
in_comprehension paths = [(std::fs::read_to_string p).is_ok () | p in paths]

in_binding : bool
in_binding =
  text = std::fs::read_to_string "/etc/hostname"
  text.is_ok ()

in_tuple : (bool, u8)
in_tuple = ((std::env::var "HOME").is_ok (), 1)

in_lambda : Vec String -> usize
in_lambda names = (names.iter ().filter (\n -> (std::fs::read_to_string n).is_ok ())).count ()

breaks_out : Vec u64 -> u64
breaks_out xs =
  mut it = xs.iter ()
  loop
    Some x = it.next () else break
    | *x == 3 =
      break
  0
```
