# Output shaped like rustfmt's

The emitter writes two shapes the way rustfmt does. A method chain of two or more links is
one line only while the receiver and the links fit rustfmt's chain width of 60, and
otherwise one link per line; the chain in `counted` is 61 characters with its receiver. A
format macro whose arguments are all plain names, paths and fields puts the format string
on its own line and the arguments together on the next, when they do not all fit beside
the string. A root no longer than rustfmt's tab width keeps its first link on its line
when the chain starts the line, as it does for a function's tail.

```voltaic
counted : &Vec i32 -> usize
counted xs = ((xs.iter ().filter (\x -> matches!(x, &1 | &2))).map (\x -> x + 1)).count ()

main : ()
main =
  values        = vec![1, 2, 3]
  kept          = ((values.iter ().filter (\x -> matches!(x, &1 | &2))).map (\x -> x + 1)).count ()
  alpha_one     = 1
  bravo_two     = 2
  charlie_three = 3
  delta_four    = 4
  echo_five     = 5
  foxtrot_six   = 6
  println! \-> "{} {} {} {} {} {}" \-> alpha_one \-> bravo_two \-> charlie_three \-> delta_four \-> echo_five \-> foxtrot_six
  println! \-> "{kept} {(counted &values)}"
  ()
```
