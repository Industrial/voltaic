# Composed selectors

`(.a.b.c)` is a closure that selects a path of fields, `|p| p.a.b.c`. A selector is a path
of field accesses and nothing else, so it names nothing outside the source and inserts no
clone; a setter that returns a new value would need one, and is declined. `over`, which
applied a function through such a path, is removed in Voltaic 4
(`tests/unreachable/over.vlt.md`): an update is the assignment, `p.addr.zip.code = doubled
p.addr.zip.code`.
[Doc 82](<../docs/82 - 88 - Optics Without Copies.md>) is the design.

```voltaic
@derive Debug Clone Copy
data Zip
  code u32

@derive Debug Clone Copy
data Address
  zip Zip

@derive Debug Clone Copy
data Person
  age  u32
  addr Address
```

A selector one field deep.

```voltaic
ages : &[Person] -> Vec u32
ages people = (people.iter ().map (.age)).collect ()
```

Two fields deep.

```voltaic
zips : &[Person] -> Vec Zip
zips people = (people.iter ().map (.addr.zip)).collect ()
```

Three fields deep.

```voltaic
codes : &[Person] -> Vec u32
codes people = (people.iter ().map (.addr.zip.code)).collect ()
```

`doubled` is what `main` applies through a path. It uses a selector as a sort key, where
the adaptor's argument gives the closure its type, and updates a nested field by assigning
through the place, which moves and clones nothing.

```voltaic
doubled : u32 -> u32
doubled n = n * 2

main : ()
main =
  one = Person {
    age = 36,
    addr = Address {
      zip = Zip {
        code = 22,
      },
    },
  }
  two = Person {
    age = 24,
    addr = Address {
      zip = Zip {
        code = 11,
      },
    },
  }
  -- An array collected rather than a `vec!`: plan 84 §10.8 records that
  -- `vec! \-> x` emits `vec!(x)` where rustfmt writes `vec![x]`, so
  -- `generated_rust_is_rustfmt_clean` refuses it. Pre-existing, owed to a row
  -- that owns macro emission, and met here for the second time.
  mut all : Vec Person = [one, two].into_iter ().collect ()
  println! \-> "{(ages (&all)) | ?}"
  println! \-> "{(codes (&all)) | ?}"
  println! \-> "{(.len (zips (&all)))}"
  -- A selector as a **sort key**, which is the position the construct is
  -- actually for: an adaptor hands the closure its argument, so the type is
  -- known and the selector needs no annotation of its own. Directly applying
  -- one — `(.addr.zip.code) p` — is `E0282` instead, because a bare closure
  -- call has nothing to infer its parameter from; that is pre-existing and
  -- true of `(.name)` too.
  (&mut all).sort_by_key (.addr.zip.code)
  println! \-> "{(codes (&all)) | ?}"
  mut target = one
  target.addr.zip.code = doubled target.addr.zip.code
  println! \-> "{target.addr.zip.code}"
  ()
```
