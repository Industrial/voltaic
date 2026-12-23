# Deep chain

A program for `rows.rs`, which solves it with Lattice and checks the case its name gives: deep chain. The test concerns the effect rows Lattice infers from a program ([doc 93](<../../../../docs/93 - 95 - Effect Rows.md>)).

```voltaic
level_1 : String
level_1 = level_2

level_2 : String
level_2 = level_3

level_3 : String
level_3 = level_4

level_4 : String
level_4 = level_5

level_5 : String
level_5 = level_6

level_6 : String
level_6 = level_7

level_7 : String
level_7 = level_8

level_8 : String
level_8 = level_9

level_9 : String
level_9 = level_10

level_10 : String
level_10 = level_11

level_11 : String
level_11 = level_12

level_12 : String
level_12 = (std::fs::read_to_string "/etc/hostname").unwrap_or_default ()
```
