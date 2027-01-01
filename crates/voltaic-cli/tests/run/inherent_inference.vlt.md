# inherent_inference

An inherent `instance` member needs no signature.

`docs/57 - 63 - Instance Inference.md` §6 held that an inherent instance
could *not* elide one, and `tests/ui/elided_without_a_class.vlt` pinned the
refusal: an inherent instance names no class, so there is nothing for an
elided signature to be taken from.

That is true, and it is a fact about the **resolver**, which looks a
signature up. It says nothing about the **solver**, which computes one. The
receiver's type is fixed by the instance header, each parameter's type
follows from the body, and the mode on `self` is what `infer_mode` already
computes for every other parameter. Row 104 reads the signature off the
solver instead of refusing, so the refusal and its fixture are gone.

Nothing below writes a signature, and every part of each one is inferred:
the `&self` and `&mut self` receivers, `plus`'s `extra: u32`, all three
return types, and the move of the receiver to Rust's first position.

**This is in `tests/run/` and not in `examples/` for a reason that no longer
holds.** `voltaic-seed`'s examples comparison staged every example with a
golden and required the g2 blob to emit what the tree emits. That blob
predated this change and refused the file, and refreshing it was then judged
illegal, so the `examples/` witness waited for the next generation's seed. The
g2 blob is retired (#504) and the comparison now runs the g4 blob, so that
reason is gone; moving the witness is its own change.

One case is still wrong, and it is a Lattice bug rather than a limit: a
member that moves a non-`Copy` field out of `self` is emitted with `&self`
and rejected by rustc as `E0507`. It is caught rather than miscompiled,
which is why this file does not contain one.

```voltaic
data Counter
  value u32

  plus extra = value + extra

  current = value

  bump =
    value += 1

main =
  c = Counter value: 1
  (&mut c).bump!
  print "{.current (&c)}"
  print "{.plus 10 (&c)}"
```
