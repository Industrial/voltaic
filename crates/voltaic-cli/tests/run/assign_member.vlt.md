# assign_member

#511, run (doc 140 §5.1). In a member, a bare name that is a field of the receiver assigns
to the field: `count = count + 1` is `self.count = self.count + 1;`. #516 is what makes it
unambiguous, since no binder in a member may take a field's name.

```voltaic
data Counter
  count u64

  bump : &mut Self -> ()
  bump =
    count = count + 1

main =
  c = Counter {
    count = 1,
  }
  c.bump!
  c.bump!
  print "{c.count}"
```
