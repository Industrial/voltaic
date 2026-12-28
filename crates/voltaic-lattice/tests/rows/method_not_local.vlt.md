# A method call is not a call of a free function

A program for `rows.rs`, which solves it with Lattice and checks the case its name gives: a
method call names a method of its receiver's type, never a free function or a member of
another type that shares its name. `Cursor.starts_with` calls `str::starts_with`, which is
not a recursive call, and `arity` calls `Option::map`, which is not the file's own `map`
([#737](https://github.com/Industrial/voltaic/issues/737)). The member is written with its
owner named, because Lattice alone, with no driver to attach a member written inside its
`data`, sees the owner only that way; `crates/voltaic-cli/tests/deny/method_not_local.vlt.md`
is the same program as the compiler's own crates write it.

```voltaic
data Cursor
  src String
  pos usize

Cursor.starts_with : &Cursor -> &str -> bool
Cursor.starts_with c s = ((c.src.get (c.pos..c.src.len!)).unwrap_or "").starts_with s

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
