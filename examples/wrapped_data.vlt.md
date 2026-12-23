# A data type over a type constructor

`f` is applied to one argument in every field, so `User` has kind `(* -> *) -> *`, and each
use of it is a plain struct named by joining the two names: `User Option` is `UserOption`
and `User Vec` is `UserVec`. Rust never sees a higher kind.
[Doc 115 §5](<../docs/115 - 117 - Kinds Beyond One Argument.md>) is the design.

```voltaic
data User
  name  (f String)
  email (f String)
```

There is no built-in identity wrapper. A synonym stands in for one, and `User Id` is
`UserId`, whose fields are plain `String`s.

```voltaic
type Id a = a
```

The draft has every field optional; the final record has every field set.

```voltaic
finalise : User Option -> Option (User Id)
finalise draft =
  | draft.name.clone () is Some name && draft.email.clone () is Some email = Some $ User {
    name,
    email,
  }
  | _                                                                      = None
```

The same fields, collected.

```voltaic
entries : User Vec -> usize
entries many = many.name.len () + many.email.len ()

main : ()
main =
  draft : User Option = User {
    name = Some $ "Ada".to_string (),
    email = Some $ "ada@example.org".to_string (),
  }
  println! \-> "{(finalise draft) | ?}"

  partial : User Option = User {
    name = Some $ "Grace".to_string (),
    email = None,
  }
  println! \-> "{(finalise partial) | ?}"

  many : User Vec = User {
    name = ["Ada".to_string (), "Grace".to_string ()].to_vec (),
    email = Vec::new (),
  }
  println! \-> "{(entries many)}"
  ()
```
