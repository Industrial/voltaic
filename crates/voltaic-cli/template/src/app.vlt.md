# The handler

`respond` is the whole program: a request path in, a response body out. It is `pub`
because `main.rs` calls it from outside this module.

```voltaic
pub respond : &str -> String
respond path =
  | path.strip_prefix "/hello/" is Some name = format! \-> "hello, {name}"
  | path.strip_prefix "/hello/" is None      = String::from "not found"
```

Each `test` becomes an ordinary `#[test]` function, so `cargo test` runs these two
with nothing else configured.

```voltaic
test "greets the name in the path"
  assert_eq! \-> respond "/hello/voltaic" \-> "hello, voltaic"

test "answers anything else with not found"
  assert_eq! \-> respond "/elsewhere" \-> "not found"
```
