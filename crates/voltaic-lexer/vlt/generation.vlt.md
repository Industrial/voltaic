# Seed generations

The repository is bootstrapped by a seed compiler, and each crate's row in
`seed/GENERATION` names the generation that regenerates it. `GENERATIONS` lists the names
that exist, `ACCEPTS` is the generation this compiler's own source is written for, and
`is_generation` checks a name read from that list.
[Doc 101](<../../../docs/101 - 103 - The Generation Migrator.md>) is the design.
Since the g2 blob retired ([doc 142](<../../../docs/142 - 142 - The Turn to Voltaic 4.md>)
§7) there is one generation again, and a next turn adds its name here beside it.

```voltaic
pub ACCEPTS : &str = "g4"
pub GENERATIONS : &[&str] = &["g4"]

pub is_generation : &str -> bool
is_generation named = GENERATIONS.contains (&named)

test "the accepted generation is one of them"
  assert $ is_generation ACCEPTS

test "nothing else is a generation"
  assert $ not is_generation "g0"
  assert $ not is_generation ""
  assert $ not is_generation "G1"

test "there is exactly one generation, because a second is a decision"
  assert_eq GENERATIONS.len! 1

test "the accepted generation is the one the tree is written in"
  assert_eq ACCEPTS "g4"

test "g4 is a generation, and neither the retired g1 and g2 nor the never-built g3 is"
  assert $ is_generation "g4"
  assert $ not is_generation "g1"
  assert $ not is_generation "g2"
  assert $ not is_generation "g3"
```
