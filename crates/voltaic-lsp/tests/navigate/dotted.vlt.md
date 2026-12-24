# Dotted paths for hover and go-to-definition

Each segment of `inner.deeper.deep` names something in this file, and each segment of
`std.fs.read_to_string` names a path outside it (#512).

```voltaic
module inner
  pub module deeper
    pub deep : u32
    deep = 1

read : &std.path.Path -> String
read path = (std.fs.read_to_string path).unwrap_or_default!

main =
  p = std.path.Path.new "x"
  print "{inner.deeper.deep} {(read p).len!}"
