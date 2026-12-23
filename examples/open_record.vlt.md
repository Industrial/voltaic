# Open records

`{ name String .. }` is a parameter's type that accepts any record with the fields it
names: the fields the function reads, each with its type, then `..` for every field it
does not. Each field type is an atom, as in a `data` declaration, so a compound one takes
parentheses.

```voltaic
data User
  name String
  age  u32

data Company
  name  String
  staff u32
```

A borrowed record lowers to one generated field-access trait, with one impl per record the
file calls it with, so `greet` is written once and compiled for each record by rustc's
monomorphisation, with no `dyn` and no lookup at run time.

```voltaic
greet : &{ name String .. } -> String
greet r = format! \-> "hello, {r.name}"
```

A record taken by value whose body only reads `Copy` fields goes through the trait too.

```voltaic
adult : { age u32 .. } -> bool
adult r = r.age >= 18
```

A body that moves a field out of a record it owns cannot go through a `&self` accessor, so
`into_name` is copied once per record instead: `__vlt_into_name_user` and
`__vlt_into_name_company`.

```voltaic
into_name : { name String .. } -> String
into_name r = r.name

main : ()
main =
  ada = User {
    name = "Ada".to_string (),
    age = 36,
  }
  acme = Company {
    name = "Acme".to_string (),
    staff = 12,
  }
  println! \-> "{(greet (&ada))}"
  println! \-> "{(greet (&acme))}"
  println! \-> "{(adult (ada.clone ()))}"
  println! \-> "{(into_name ada)} and {(into_name acme)}"
  ()
```
