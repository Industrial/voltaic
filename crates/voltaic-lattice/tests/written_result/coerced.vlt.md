# coerced

Each arm of `label` reads a `String` through a borrowed `Tag`, so the body is a
`&String`. The written result is `&str`, which rustc reaches by a deref
coercion that unification cannot express
([#768](https://github.com/Industrial/voltaic/issues/768)).

```voltaic
pub data Tag
  = Named String
  | Numbered
    name String
    at   u32

pub label : &Tag -> &str
label t =
  | t is Tag.Named n               = n
  | t is Tag.Numbered { name, .. } = name
```
