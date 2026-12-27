# Seed generations

The repository is bootstrapped by a seed compiler, and each crate's row in
`seed/GENERATION` names the generation that regenerates it. `GENERATIONS` lists the names
that exist, `ACCEPTS` is the generation this compiler's own source is written for, and
`is_generation` checks a name read from that list.
[Doc 101](<../../../docs/101 - 103 - The Generation Migrator.md>) is the design.

```voltaic
pub const ACCEPTS : &str = "g2"
pub const GENERATIONS : &[&str] = &["g2", "g4"]

pub is_generation : &str -> bool
is_generation named = GENERATIONS.contains (&named)

test "the accepted generation is one of the two"
  assert! \-> is_generation ACCEPTS

test "nothing else is a generation"
  assert! \-> !is_generation "g0"
  assert! \-> !is_generation ""
  assert! \-> !is_generation "G1"

test "there are exactly two generations, because a third is a decision"
  assert_eq! \-> GENERATIONS.len () \-> 2

test "the accepted generation is the one the tree is written in"
  assert_eq! \-> ACCEPTS \-> "g2"

test "g4 is a generation, and neither the retired g1 nor the never-built g3 is"
  assert! \-> is_generation "g4"
  assert! \-> !is_generation "g1"
  assert! \-> !is_generation "g3"
```
