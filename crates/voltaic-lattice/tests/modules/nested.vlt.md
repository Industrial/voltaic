# Nested

A program for `modules.rs`, which solves it with Lattice and checks the case its name gives: nested. The test concerns how Lattice walks nested modules.

```voltaic
module db
  pub triple : u32 -> u32
  triple n = n * 3

  pub next n = triple n + 1

  pub module deep
    pub nine : u64
    nine = 9

    pub more n = n + nine

after n = db::next n + 2

further n = db::deep::more n

main : ()
main = println! \-> "{(after 1)} {(further 1)}"

module open
  pub shout s = s.to_uppercase ()
```
