# Binary patterns

`<<version:4, ihl:4, rest @ ..>>` matches a `&[u8]` and binds bit fields, as Erlang's bit
syntax does. It lowers to a Rust slice pattern, one element per byte, and the fields
become `let`s that shift and mask those bytes, so the `match` stays a real `match` and
rustc checks that the rows cover every slice.

Fields are grouped into runs whose widths add up to whole bytes. A run is read big-endian
into the smallest unsigned integer that holds it, and each field is shifted and masked out
of that, so a field may cross a byte boundary: IPv4's 3-bit flags and 13-bit fragment
offset share two bytes. A field binds the smallest unsigned type that holds its width, and
the tail binds the rest of the slice.

A literal field is a pattern, never a guard: `4:4` is the range `0x40..=0x4F` on the first
byte, so the row tests the version inside rustc's coverage check.

`Ipv6` is a pattern synonym, which names a layout: the version nibble is a literal, and the
traffic class crosses from the first byte into the second.

```voltaic
pattern Ipv6 traffic = <<6:4, traffic:8, _:4, ..>>
```

`show` matches the whole IPv4 header in one pattern, twenty bytes and the options after
them. Its second row uses `Ipv6`.

```voltaic
show : &[u8] -> ()
show bytes =
  | bytes is <<4:4, ihl:4, _:8, total:16, _:16, flags:3, fragment:13, ttl:8, protocol:8, _:16, source:32, destination:32, options @ ..>> =
    println! \-> "IPv4, header of {ihl} words, {total} bytes in all"
    println! \-> "flags {flags}, fragment offset {fragment}"
    println! \-> "ttl {ttl}, protocol {protocol}"
    println! \-> "from {(dotted source)} to {(dotted destination)}"
    println! \-> "{(options.len ())} bytes after the header"
  | bytes is Ipv6 traffic                                                                                                                = println! \-> "IPv6, traffic class {traffic}"
  | bytes is <<version:4, _:4, ..>>                                                                                                      = println! \-> "not IP: version {version}"
  | _                                                                                                                                    = println! \-> "empty"

dotted : u32 -> String
dotted address =
  octets = address.to_be_bytes ()
  format! \-> "{(octets[0])}.{(octets[1])}.{(octets[2])}.{(octets[3])}"

main : ()
main =
  mut packet : Vec u8 = Vec::new ()
  packet.extend ([0x45, 0x00, 0x00, 0x54, 0x1c, 0x46, 0x40, 0x00])
  packet.extend ([0x40, 0x01, 0xb1, 0xe6, 0xc0, 0xa8, 0x00, 0x01])
  packet.extend ([0xc0, 0xa8, 0x00, 0xc7, 0xde, 0xad])
  show $ &packet
  show $ &[0x6b, 0x80, 0x00, 0x00]
  show $ &[0x20]
  show $ &[]
  ()
```
