# The dependant's own `built`

A public function of the same name as the upstream private helper, returning a `Result`.

```voltaic
pub built : &str -> Result String String
built s = Ok s.to_string!
```
