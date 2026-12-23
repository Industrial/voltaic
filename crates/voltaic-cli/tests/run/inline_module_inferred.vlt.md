# inline_module_inferred

#603: a function inside an inline module has its signature inferred, as one
at the top level has, and the file around the module can call it.

```voltaic
module db
  pub triple : u32 -> u32
  triple n = n * 3

  pub next n = triple n + 1

  pub module deep
    pub nine : u64
    nine = 9

    pub more n = n + nine

after n = db::next n + 2

further n = db::deep::more n

main : ()
main = println! \-> "{(after 1)} {(further 1)}"
```
