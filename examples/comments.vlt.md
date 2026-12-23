# Comments

A comment is trivia, and trivia reaches the generated Rust: the inline comment and the
comment at the end of the file both appear in the `.vrs`, which is meant to be read.
[Doc 02 §10.1](<../docs/02 - Voltaic Update Blueprint.md>) is the rule.

```voltaic
main : ()
main =
  println! \-> "one"  -- an inline comment
  println! \-> "two"
  ()

-- A comment at end of file.
```
