# `over`

`over (.a.b) f x` applied `f` to the field at the path `.a.b` of `x`, in place. It is
removed in Voltaic 4 by #536's census (`docs/CONSTRUCT_CENSUS.md`): nothing outside its
own example used it. This program must fail, which it does at its `over` with `VLT0118`.
The nearest form is the assignment it lowered to, `target.addr.code = doubled
target.addr.code`, which `voltaic migrate` writes (`docs/DECLINED.md`).

```voltaic
@derive Debug Clone Copy
data Address
  code u32

@derive Debug Clone Copy
data Person
  addr Address

doubled : u32 -> u32
doubled n = n * 2

main : ()
main =
  mut target = Person {
    addr = Address {
      code = 21,
    },
  }
  over (.addr.code) doubled target
  println! \-> "{target.addr.code}"
  ()
```
