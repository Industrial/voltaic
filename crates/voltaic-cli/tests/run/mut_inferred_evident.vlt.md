# mut_inferred_evident

#518, run (doc 141 §4.2 source 5). A binding whose value shows its type is judged without
the standard library's sidecar, which a clean clone's `bootstrap.sh` does not have (#697):
a std collection's constructor (`Vec.new`, `HashMap.new`, `String.with_capacity`), a
`to_vec`, a `to_string`, a `clone` of a value, and this file's own constructor, here of a
type that borrows. The `Stack` is mutated only through `push`, a `&mut self` member
written in this file. `names` is mutated by `writeln`, which calls its first argument's
`write_fmt`.

```voltaic
import std.collections.HashMap
import std.fmt.Write

data Stack
  src  &'a str
  seen (Vec char)

  push : &mut Self -> char -> ()
  push c = seen.push c

Stack.new : &'a str -> Self
Stack.new src = Stack src: src seen: Vec.new!

main =
  xs = Vec.new!
  xs.push 1
  counts = HashMap.new!
  counts.insert "a" 1
  out = String.with_capacity 4
  out.push 'x'
  copied = [1, 2].to_vec!
  copied.push 3
  word = "ab".to_string!
  word.push 'c'
  again = word.clone!
  again.push 'd'
  stack = Stack.new "xy"
  stack.push 'z'
  names = String.new!
  _     = writeln names "{word}"
  print "{xs.len!} {counts.len!} {out} {copied.len!} {word} {again} {stack.src}{stack.seen.len!} {names.trim!}"
```
