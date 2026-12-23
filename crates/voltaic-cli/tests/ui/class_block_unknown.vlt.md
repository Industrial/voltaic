# A class block for an unknown class

A class block names the class that implements it: a name that is no class, and a member
the named class does not have, are both refused.

```voltaic
class Tally
  total : &Self -> i32

data Counter
  value i32

  Tally
    total : &Self -> i32
    total = value * 2

    bump : &Self -> i32
    bump = value

  Missing
    label : &Self -> i32
    label = 7

main : ()
main = ()
```
