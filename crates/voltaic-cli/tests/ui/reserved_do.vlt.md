# The reserved word `do`

`do` is a reserved word. An indented block is an expression with no keyword, and a
labelled block is `'name` alone, so `do` stands only in the named bind (`do .method`) and
in do-notation (`do` over a block, which the driver resolves; `unresolved_do.vlt.md`
covers that). Every other use is `VLT0114`. The first line below uses `do` as a binding's
name and the second is the retired labelled form `do 'search`; the identifier comes first
because recovery resumes on the line after the old construct's block.

```voltaic
main : ()
main =
  do = 2
  found = do 'search
    1
  println! \-> "{found}"
```
