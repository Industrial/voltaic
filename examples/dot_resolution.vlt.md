# Fields and methods behind one dot

`x.f` is a field read or a nullary method call, and nothing in the syntax separates them;
Lattice knows the receiver's type and chooses. `x.f y` is always a call, since a field
takes no arguments. [Doc 87 §2.2](<../docs/87 - Voltaic 2 Surface Design.md>) is the
design.

```voltaic
data Cursor
  pos usize

  pub depth : usize
  depth = pos

  pub doubled : usize
  doubled = pos * 2
```

`pos` is a declared field of `Cursor`, so `c.pos` emits a read.

```voltaic
held : &Cursor -> usize
held c = c.pos
```

`depth` is a method of `Cursor`, so `c.depth` emits the call `c.depth()`.

```voltaic
reached : &Cursor -> usize
reached c = c.depth
```

Both in one expression: the choice is made per access.

```voltaic
summed : &Cursor -> usize
summed c = c.pos + c.doubled
```

Where the compiler has no answer, `.name` stays a field read. That covers every type
from `std`, whose methods the compiler does not know, so a method on a `Vec` is called
with its arguments, `v.len ()`, or receiver last, `.len v`. A borrowed receiver inside a
member used to be a second such limit; since
[#743](https://github.com/Industrial/voltaic/issues/743) it binds `self` and is resolved
like any other. [Doc 97 §10.36](<../docs/97 - 99 - The Surface Contraction.md>) and
[doc 101 §10.8](<../docs/101 - 103 - The Generation Migrator.md>) record the limits as
they were.

```voltaic
counted : &Vec u64 -> usize
counted v = v.len ()

main : ()
main =
  c = Cursor {
    pos = 7,
  }
  println! \-> "{(held (&c))} {(reached (&c))} {(summed (&c))}"
  v : Vec u64 = Vec::new ()
  println! \-> "{(counted (&v))}"
  ()
```
