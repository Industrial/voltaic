# class_block_multi

#523 (doc 141 §4.1): two impls of one multi-parameter class for one type are two blocks
under the type, each headed by the class with its arguments: the 3.x head
`instance Scale f64 Meters` without its last name, which is the type the block sits under.
This works under a tuple `data` as under a record.

```voltaic
class Scale t
  times : &Self -> t -> f64

data Meters f64

  Scale f64
    times : &Self -> f64 -> f64
    times k = it.0 * k

  Scale u32
    times : &Self -> u32 -> f64
    times k = it.0 * f64::from k

main =
  m = Meters 2.0
  print "{m.times 1.5} {m.times 3u32}"
```
