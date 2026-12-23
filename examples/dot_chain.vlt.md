# Method chains across lines

A line that begins with `.` and is indented deeper than the statement above continues that
expression, so a method chain can break across lines. The formatter joins a chain that
fits back onto one line, as in `shout` and `count` here.

```voltaic
shout : &str -> String
shout s = s.trim ().to_uppercase ()

count : &str -> usize
count s = s.trim ().to_string ().len ()

main : ()
main =
  v     = vec![3, 1, 2]
  mut w = v.clone ()
  w.sort ()
  println! \-> "{shout " hi "} {count " abc "} {w.len ()}"
  ()
```
