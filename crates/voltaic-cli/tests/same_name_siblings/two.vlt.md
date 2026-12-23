# two

`copied` of three parameters, the sibling of `one`'s two. `top_two` imports this one,
so its `$` fold must use this arity (Industrial/voltaic#671).

```voltaic
pub copied : &i32 -> &i32 -> &i32 -> i32
copied a b c = *a + *b + *c
```
