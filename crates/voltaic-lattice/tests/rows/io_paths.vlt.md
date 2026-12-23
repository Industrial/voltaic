# Io paths

A program for `rows.rs`, which solves it with Lattice and checks the case its name gives: io paths. The test concerns the effect rows Lattice infers from a program ([doc 93](<../../../../docs/93 - 95 - Effect Rows.md>)).

```voltaic
reads : String
reads = (std::fs::read_to_string "/etc/hostname").unwrap_or_default ()

shells : bool
shells = (std::process::Command::new "true").status ().is_ok ()

prints : ()
prints =
  println! \-> "x"
  ()

stamps : std::time::SystemTime
stamps = std::time::SystemTime::now ()

home : bool
home = (std::env::var "HOME").is_ok ()

rooted : bool
rooted = (std::fs::File::open "/").is_ok ()

hostname : String
hostname = reads

twice : u64 -> u64
twice n = n + n

larger : u64
larger = std::cmp::max 1 2
```
