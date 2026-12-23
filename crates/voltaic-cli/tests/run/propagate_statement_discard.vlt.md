# propagate_statement_discard

Under `#![voltaic::propagate]` a known-fallible call in statement position, its value discarded, is never propagated. `walk` and `peek` call `parse` and `head` for effect, under `@allow unused_must_use`, add no early return, and carry on to their own result even after the call failed.


```voltaic
@!voltaic::propagate

parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

head : &str -> Option u32
head text =
  | text == "a" = Some 7
  | _           = None

walk : &str -> Result i32 String
walk a =
  @allow unused_must_use
  parse a
  Ok 5

peek : &str -> Option u32
peek a =
  @allow unused_must_use
  head a
  Some 9

main : ()
main =
  println! \-> "{(walk "1" else 0)} {(walk "x" else 0)}"
  println! \-> "{(peek "a" else 0)} {(peek "x" else 0)}"
  ()
```
