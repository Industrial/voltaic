# The application hole

The application hole against the closure written by hand. The hole abstracts over a middle
argument, so the closure cannot be a reordering of a suffix, and the pair shows it costs
nothing. [Doc 79](<../../docs/79 - 85 - The Application Hole.md>) is the design.

```voltaic
shifted : Vec i32 -> i32
shifted xs = (xs.into_iter ().map (sub 100 _)).sum () : i32

sub : i32 -> i32 -> i32
sub a b = a - b
```
