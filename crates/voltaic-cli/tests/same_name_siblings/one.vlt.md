# one

`copied` of two parameters. `two` publishes the same name with three, and `top_one`
imports this one, so its `$` fold must use this arity (Industrial/voltaic#671).

```voltaic
pub copied : &i32 -> &i32 -> i32
copied a b = *a + *b
```
