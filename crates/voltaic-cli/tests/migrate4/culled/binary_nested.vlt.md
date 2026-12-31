# A binary-pattern synonym inside another pattern

`<<…>>` stands only as the whole pattern of an `is` test, a binding or a synonym, so a
binary-pattern synonym used as an equation's parameter has no written-out form: `synonym`
refuses the file as manual, naming the line, and leaves it as it was.

```voltaic
pattern Ipv6 traffic = <<6:4, traffic:8, _:4, ..>>

traffic_of : &[u8] -> u8
traffic_of (Ipv6 traffic) = traffic
traffic_of _ = 0

main : ()
main =
  println! \-> "{(traffic_of (&[0x6b, 0x80]))}"
  ()
```
