# borrowed

Issue #620's other half: a `&String` passed where a `&str` is wanted is a
deref coercion rustc accepts, and Lattice does not model it. The obligation
stays undischarged and is not a contradiction; the note says Lattice cannot
tell whose it is, and no longer claims it for itself.

```voltaic
measure : &str -> usize
measure text = text.len ()

borrowed : &String -> usize
borrowed text = measure text
```
