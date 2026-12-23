# Consumed values

A program for `rows.rs`, which solves it with Lattice and checks the case its name gives: consumed values. The test concerns the effect rows Lattice infers from a program ([doc 93](<../../../../docs/93 - 95 - Effect Rows.md>)).

```voltaic
pub lookup : &str -> Option (String, String)
lookup written =
  | written.is_empty () =
    return None
  Some (written.to_string (), written.to_string ())

pub probed : &str -> usize
probed path =
  | (lookup path).is_some () =
    width = path.len ()
    width + 1
  | _                        = 0

pub extended : &str -> Vec (String, String)
extended path =
  mut found = Vec::new ()
  | path.find '{' is Some open =
    prefix = path[0..open].trim_end_matches "::"
    found.extend (lookup prefix)
  found

pub matched : &str -> usize
matched path =
  | lookup path is Some pair =
    width = pair.0.len ()
    width + 1
  | _                        = 0

pub forwarded : &str -> Option (String, String)
forwarded path = lookup path
```
