# The pairs under comparison

A pair is a Voltaic source and a hand-written Rust file of the same stem under
`benchmarks/pairs/`. The zero-cost test compiles both and compares one function,
and this module finds the pairs and the function's name.

A `Pair` holds the stem the two files share, the name of the function compared, and
the two paths.

`pairs` lists `benchmarks/pairs/` under the repository root and answers one `Pair`
per Voltaic source that has a `.rs` beside it, in sorted order. The source is the
plain `.vlt` when there is one and the `.vlt.md` otherwise. A pair whose Rust file
is missing, or declares no public function, is left out. A missing directory is an
empty list.

```voltaic
import std::path::{Path, PathBuf}

@derive Debug Clone
pub data Pair
  pub stem     String
  pub function String
  pub vlt      PathBuf
  pub r#rust   PathBuf

pub pairs : &Path -> Vec Pair
pairs root =
  dir = root.join "benchmarks/pairs"
  entries =
    | (std::fs::read_dir $ &dir) is Ok e  = e
    | (std::fs::read_dir $ &dir) is Err _ =
      return Vec::new ()
  mut stems : Vec String = ((((entries.filter_map Result::ok).map (\entry -> entry.path ())).filter (\path -> voltaic_driver::is_voltaic path)).filter_map (\path -> voltaic_driver::source_stem $ &path)).collect ()
  stems.sort ()

  mut found = Vec::new ()
  mut it = stems.into_iter ()
  loop
    Some stem = it.next () else break
    plain = dir.join (format! \-> "{stem}.vlt")
    vlt_path =
      | plain.is_file () = plain
      | _                = dir.join (format! \-> "{stem}.vlt.md")
    rust_path = dir.join (format! \-> "{stem}.rs")
    | !rust_path.is_file () =
      continue
    read = (std::fs::read_to_string $ &rust_path).ok ()
    function =
      | read.and_then (\text -> first_public_function $ &text) is Some f = f
      | read.and_then (\text -> first_public_function $ &text) is None   =
        continue
    found.push (Pair {
      stem,
      function,
      vlt = vlt_path,
      r#rust = rust_path,
    })
  found
```

`first_public_function` answers the name after the first `pub fn` in a Rust source,
which is the function the pair is compared on.

```voltaic
pub(crate) first_public_function : &str -> Option String
first_public_function text =
  mut it = text.lines ()
  loop
    Some line = it.next () else break
    rest =
      | line.trim_start ().strip_prefix "pub fn " is Some r = r
      | line.trim_start ().strip_prefix "pub fn " is None   =
        continue
    name : String = (rest.chars ().take_while (\c -> c.is_alphanumeric () || *c == '_')).collect ()
    | !name.is_empty () =
      return Some name
  None
```
