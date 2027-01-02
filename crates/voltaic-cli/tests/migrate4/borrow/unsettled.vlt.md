# A `&` whose deletion would unsettle another argument

The shape of `crates/voltaic-cli/vlt/cargo_check_command.vlt.md`'s `compiler_message` (#505).
`file` is the payload of a call that propagates, settled only after the first solve, and
`resolve $ &file` is written with its `&`. Deleting it, which the inference would write
back, makes the call wait for `file`, so `generated` is a hole when `shown generated` is
read and the borrow the inference wrote there is gone. So `found` keeps its `&`. `count`
holds no such chain, and `size $ &ys` loses its `&` as any other.

```voltaic
import std.path.{Path, PathBuf}

resolve : &str -> PathBuf
resolve name = PathBuf.from name

shown : &Path -> String
shown p = p.display!.to_string!

named : &str -> Option String
named key = Some key.to_string!

found : &str -> Option String
found key =
  file      = named key
  generated = resolve $ &file
  Some $ shown generated

size : &[i64] -> usize
size ys = ys.len!

count : usize
count =
  ys : Vec i64 = Vec.new!
  size $ &ys

main =
  print "{(found "a").unwrap_or_default!} {count}"
```
