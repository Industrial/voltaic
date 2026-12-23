# Interpolated

A program for `query.rs`, which solves it with Lattice and checks the case its name gives: interpolated. The test concerns the query layer over Lattice's solved judgements ([doc 109](<../../../../docs/109 - 111 - The Query Layer.md>)).

```voltaic
shown : usize -> String
shown count =
  label = "items"
  "{label}: {count}"

printed : usize -> ()
printed count =
  doubled = count * 2
  println! \-> "{doubled} of {count}"
  assert! \-> doubled >= count \-> "{count} grew"
  ()

nested : usize -> String
nested count =
  width = count + 1
  "{(width.to_string ())}"
```
