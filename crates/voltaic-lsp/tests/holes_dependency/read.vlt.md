# read

Tier 3: nothing in this file gives an `Option u64`, and the `probe`
dependency's imported signatures (#45) say `probe::parse` does, from the
`&str` the parameter is.

```voltaic
import probe::Point

origin : Point
origin = Point::origin ()

count : &str -> Option u64
count text = ?read
```
