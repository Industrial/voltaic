# receiver_by_type

A caller's receiver is raised to its callee's by the callee's type, not by its name (#652). `Stack.push` takes `&mut Self` and `Log.push` takes `&Self`. `Report.note` calls the second on a field, so it stays `&Self`, and `measure`, which holds only a `&Report`, builds: read by name, `note` was raised to `&mut Self` and `measure` was refused. `Report.add` and `Report.reset` call `Stack`'s, one with an inferred receiver and one with a written `&mut Self`, and both are `&mut Self`.

```voltaic
data Stack
  items (Vec u32)

  push =
    items.push 7
    ()

  clear : &mut Self -> ()
  clear = items.clear ()

data Log
  lines (Vec String)

  push : &Self -> usize
  push = lines.len ()

  clear : &Self -> usize
  clear = 0

data Report
  log   Log
  stack Stack

  note : usize
  note = log.push () + log.clear ()

  add =
    stack.push ()
    ()

  reset =
    stack.clear ()
    ()

measure : &Report -> usize
measure r = r.note ()

main : ()
main =
  mut r = Report {
    log = Log {
      lines = Vec::new (),
    },
    stack = Stack {
      items = Vec::new (),
    },
  }
  r.add ()
  r.add ()
  held = r.stack.items.len ()
  r.reset ()
  print "{measure (&r)} {held} {r.stack.items.len ()}"
  ()
```
