# Compiling a tree

The seed takes two arguments, a source directory and an output directory, and compiles
every directory under the first into the matching directory under the second. `run`
drives it, `arguments` reads the command line, `walk` pairs each source directory with
its output directory, `report` prints what was written and `tidy` removes the cache
the driver leaves behind.

```voltaic
@!voltaic::propagate

import voltaic_diag::render
import voltaic_driver::compile_dir_with
```

`run` returns the process's exit status. It answers `2` with a usage line when the
arguments are not exactly two paths. Otherwise it compiles each pair `walk` found with
`voltaic_driver::compile_dir_with`, counting the files written and collecting the
diagnostics of every directory that failed, and tidies each output directory as it
goes. It answers `1` after rendering the diagnostics when any directory failed, and
`1` again when nothing at all was written, since a run that compiled no file is a
wrong path and not a success
([doc 66 §11.7](<../../../docs/66 - 72 - The Seed Compiler.md#117-the-seed-exited-0-having-written-nothing>)).
`0` is every directory compiled and at least one file written.

```voltaic
pub(crate) run : i32
run =
  Some paths = arguments () else
    eprintln! \-> "usage: voltaic-seed <src-dir> <out-dir>"
    return 2
  src = paths.0
  out = paths.1
  mut diagnostics = Vec::new ()
  mut failed = false
  mut written : usize = 0
  mut it = (walk (&src) $ &out).into_iter ()
  loop
    Some pair = it.next () else break
    from = pair.0
    into = pair.1
    | compile_dir_with (&from) (&into) (&Silent) is Ok compiled =
      written += compiled.outputs.len ()
      report $ &compiled
    | compile_dir_with (&from) (&into) (&Silent) is Err found   =
      failed := true
      diagnostics.extend found
    tidy $ &into
  | failed =
    rendered = render (&diagnostics) true
    eprintln! \-> "{rendered}"
    return 1

  | written == 0 =
    shown = src.display ()
    eprintln! \-> "error: no .vlt found under {shown}, so nothing was written. If this is a WASI run, the path must be relative to the directory preopened with --dir."
    return 1
  0
```

`arguments` reads the two paths after the program's name and answers `None` when
there are more than two. Its test calls it under the test harness's own arguments.

```voltaic
pub(crate) arguments : Option (PathBuf, PathBuf)
arguments =
  mut args = (std::env::args_os ()).skip 1
  src      = args.next ()
  out      = args.next ()
  | args.next ().is_some () =
    return None
  Some (PathBuf::from src, PathBuf::from out)

test "it does not panic on the harness arguments"
  _dropped = arguments ()
```

`report` prints the path of every file one compilation wrote, one a line, which is
what `bootstrap.sh` shows. `tidy` deletes the `.voltaic-cache` directory the driver
writes into an output directory, so the generated tree holds only Rust.

```voltaic
pub(crate) report : &Compiled -> ()
report compiled =
  mut it = (&compiled.outputs).into_iter ()
  loop
    Some path = it.next () else break
    shown = path.display ()
    println! \-> "{shown}"
  ()

pub(crate) tidy : &Path -> ()
tidy dir =
  _dropped = std::fs::remove_dir_all $ dir.join ".voltaic-cache"
  ()
```

`walk` lists the source root and every directory beneath it, each paired with the
directory of the same relative path under the output root. It is breadth-first over a
growing list, and the children of a directory are sorted, so the order is the same on
every run. `compile_dir_with` compiles one directory and does not descend, which is
why the seed walks
([doc 66 §11.2](<../../../docs/66 - 72 - The Seed Compiler.md#112-compile_dir-does-not-descend-and-plan-09s-cargo-path-has-the-same-hole>)).
The test builds a nested tree and checks that each level is mirrored.

```voltaic
pub(crate) walk : &Path -> &Path -> Vec (PathBuf, PathBuf)
walk src out =
  mut pairs = vec! \-> (src.to_path_buf (), out.to_path_buf ())
  mut at    = 0
  loop
    | !(at < pairs.len ()) =
      break
    pair = pairs[at].clone ()
    from = pair.0
    into = pair.1
    at += 1
    Ok entries = std::fs::read_dir $ &from else continue
    mut children : Vec PathBuf = ((entries.flatten ().map (\e -> e.path ())).filter (\p -> p.is_dir ())).collect ()
    children.sort ()
    mut it = children.into_iter ()
    loop
      Some child = it.next () else break
      Some name = child.file_name () else continue
      target = into.join name
      pairs.push (child, target)
  pairs

test "it mirrors a nested tree"
  pid  = std::process::id ()
  root = (std::env::temp_dir ()).join (format! \-> "voltaic-seed-walk-{pid}")
  .expect "should create" $ std::fs::create_dir_all $ root.join "inner/deeper"

  pairs = walk (&root) $ std::path::Path::new "/out"
  _dropped = (std::fs::remove_dir_all $ &root).ok ()

  assert_eq! \-> pairs.len () \-> 3 \-> "the root plus the two directories beneath it, got {pairs | ?}"
  shown = pairs[1].1.display ()
  assert! \-> pairs[1].1.starts_with "/out" \-> "every output directory mirrors under the root it was given, got {shown}"
  assert! \-> pairs[2].1.ends_with "deeper" \-> "the deepest directory is reached, got {pairs | ?}"
```
