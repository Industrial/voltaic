# A method call is not a call of a free function

A program for `deny.rs`: a method call names a method of its receiver's type, never a free
function or a member of another type that shares its name. `Cursor.starts_with` calls
`str::starts_with`, which is not a recursive call, and `arity` calls `Option::map`, which is
not the file's own `map`, so neither is refused under `--deny diverge`. `map` recurses with
no part of a parameter and is refused
([#737](https://github.com/Industrial/voltaic/issues/737)).

```voltaic
data Cursor
  src String
  pos usize

  starts_with : &Self -> &str -> bool
  starts_with s = ((src.get (pos..it.src.len!)).unwrap_or "").starts_with s

data Known
  name  String
  arity usize

arity : &[Known] -> &str -> Option usize
arity known name = (known.iter!.find (k -> k.name == name)).map (k -> k.arity)

map : &[Known] -> &str -> usize
map known name =
  | arity known name is Some count = count
  | _                              = map known name
```
