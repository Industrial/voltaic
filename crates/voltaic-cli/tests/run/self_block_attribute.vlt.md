# self_block_attribute

#523 (doc 141 §4.1, Q14): an attribute on an inherent impl, 3.x's `@cfg test instance Dir`,
goes on a `Self` block under the type: the inherent impl as a block of its own, for the
case where the impl itself takes an attribute. Its members keep their own attributes.

```voltaic
data Counter
  count u32

  @allow dead_code
  Self
    @must_use
    pub fresh : Self
    fresh = Counter
      count: 0

    bumped : &Self -> u32
    bumped = count + 1

main =
  c = Counter::fresh ()
  print "{c.bumped ()}"
```
