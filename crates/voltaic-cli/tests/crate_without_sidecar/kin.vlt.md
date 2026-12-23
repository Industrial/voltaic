# kin

#579: a crate another crate of the workspace calls into, with no `.vlt.sig`
beside it. Its written return types are all the caller needs to know that
`port` can fail and `first` can be absent.

```voltaic
pub port : &str -> Result u16 String
port text = text.parse ().map_err (\_ -> "not a port".to_string ())

pub first : &str -> Option char
first text = text.chars ().next ()

pub length : &str -> usize
length text = text.len ()
```
