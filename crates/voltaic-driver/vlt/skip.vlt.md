# Skipping rustc

`voltaic check` does not run rustc when nothing rustc reads has changed since its last
clean run (Industrial/voltaic#538). The key is not the definitions' content hashes: those
survive renaming a local, which rustc's lints do not, so a skip keyed on them could report
green for a build that is red. It is the **token stream** of the Rust rustc is given, with
`//` and `/* */` comments and layout removed and doc comments kept, because rustc reads
those, together with everything else that can change rustc's answer.
[Doc 143 §5](<../../../docs/143 - The Workspace and the Freeze.md#5-538--skipping-rustc>)
is the design, and §5.3 the list of what invalidates a skip.

A `Skip` is what a run may do: skip on a hit (`Allowed`), never skip (`Never`, from
`--no-skip` or `VOLTAIC_NO_SKIP=1`), or run rustc on a hit as well and fail loudly if
rustc disagrees (`Verified`, from `--verify-skip`). `SKIP_ENVIRONMENT` lists the variables
that change what rustc or cargo does, beside every `CARGO_CFG_*` and `CARGO_FEATURE_*`.

```voltaic
import std.process.Command

pub NO_SKIP_VARIABLE : &str = "VOLTAIC_NO_SKIP"
pub SKIP_STORE_VARIABLE : &str = "VOLTAIC_CHECK_STORE"
pub SKIP_ENVIRONMENT : &[&str] = &["RUSTFLAGS", "CARGO_ENCODED_RUSTFLAGS", "RUSTC_WRAPPER", "RUSTC_WORKSPACE_WRAPPER", "CARGO_TARGET_DIR", "CARGO_BUILD_TARGET", "CARGO_PROFILE", "VOLTAIC_CHECK_CARGO"]

@derive Debug Clone Copy PartialEq Eq
pub data Skip
  = Allowed
  | Never
  | Verified

pub Skip.from_env : Self
Skip.from_env =
  | std.env.var NO_SKIP_VARIABLE is Ok value and not value.is_empty! and value != "0" = Skip.Never
  | _                                                                                 = Skip.Allowed
```

`rust_tokens` is the normalised token stream of a Rust file: string, character and raw
string literals kept whole, a lifetime told from a character by what follows it, `//` and
`/* */` comments dropped (block comments nest), `///`, `//!`, `/** */` and `/*! */` kept,
and every run of layout written as one space.

```voltaic
pub rust_tokens : &str -> String
rust_tokens text =
  chars : Vec char = text.chars!.collect!
  out = String.new!
  spaced = false
  at = 0
  loop
    | not (at < chars.len!) =
      break
    c    = chars[at]
    next = (chars.get (at + 1)).copied!.unwrap_or ' '
    end =
      | c.is_whitespace!                                          = at + 1
      | c == '/' and next == '/'                                  = line_comment_end chars.as_slice! at
      | c == '/' and next == '*'                                  = block_comment_end chars.as_slice! at
      | c == '"' or c == '\'' and character_at chars.as_slice! at = quoted_end chars.as_slice! at
      | raw_string_end chars.as_slice! at is Some stop            = stop
      | _                                                         = at + 1
    stop           = end.min chars.len!
    piece : String = chars[at..stop].iter!.collect!
    dropped        = c.is_whitespace! or c == '/' and (next == '/' or next == '*') and not is_doc_comment (&piece)
    | dropped =
      spaced = true
      ()
    | _       =
      | spaced and not out.is_empty! = out.push ' '
      spaced = false
      out.push_str (&piece)
    at = stop
  out

is_doc_comment : &str -> bool
is_doc_comment piece =
  | piece.starts_with "//!" or piece.starts_with "/*!" = true
  | piece.starts_with "///"                            = not piece.starts_with "////"
  | piece.starts_with "/**"                            = not piece.starts_with "/***" and piece != "/**/"
  | _                                                  = false

line_comment_end : &[char] -> usize -> usize
line_comment_end chars start = 'done
  at = start
  loop
    | not (at < chars.len!) or chars[at] == '\n' =
      break 'done at
    at += 1

block_comment_end : &[char] -> usize -> usize
block_comment_end chars start = 'done
  depth = 0
  at    = start
  loop
    | not (at + 1 < chars.len!)                 =
      break 'done chars.len!
    | chars[at] == '/' and chars[at + 1] == '*' =
      depth += 1
      at += 2
    | chars[at] == '*' and chars[at + 1] == '/' =
      depth -= 1
      at += 2
      | depth == 0 =
        break 'done at
    | _                                         =
      at += 1

quoted_end : &[char] -> usize -> usize
quoted_end chars start = 'done
  close = chars[start]
  at    = start + 1
  loop
    | not (at < chars.len!) =
      break 'done at
    | chars[at] == '\\'     =
      at += 2
    | chars[at] == close    =
      break 'done at + 1
    | _                     =
      at += 1

character_at : &[char] -> usize -> bool
character_at chars start =
  | chars.get (start + 1) == Some (&'\\') = true
  | _                                     = chars.get (start + 2) == Some (&'\'')

raw_string_end : &[char] -> usize -> Option usize
raw_string_end chars start = 'done
  | start > 0 and (chars[start - 1].is_alphanumeric! or chars[start - 1] == '_') = None
  | _                                                                            =
    at = start
    | chars[at] == 'b' or chars[at] == 'c' =
      at += 1
    | chars.get at != Some (&'r')          =
      break 'done None
    at += 1
    hashes = 0
    loop
      | chars.get at != Some (&'#') =
        break
      hashes += 1
      at += 1
    | chars.get at != Some (&'"') = None
    | _                           =
      at += 1
      loop
        | not (at < chars.len!)                             =
          break 'done Some at
        | chars[at] == '"' and closes chars (at + 1) hashes =
          break 'done Some $ at + 1 + hashes
        at += 1

closes : &[char] -> usize -> usize -> bool
closes chars from hashes = (0..hashes).all (k -> chars.get (from + k) == Some (&'#'))
```

`skip_key` is the key for one check of one file: the token stream of its Rust; for a
Cargo project, every file of the package and of its path dependencies, and the lockfile,
by content; the compiler's identity; `rustc --version --verbose`; the mode and its
arguments; and the environment `SKIP_ENVIRONMENT` names. Each field is hashed with its
length, as [`cache`](cache.vlt.md)'s key is.

`compiler_identity` is the running binary's path, size and modification time, as cargo
identifies a compiler, and not `Fingerprint.current`'s hash of its bytes: a debug
`voltaic` is over 100 MB, and hashing it cost more than the rustc pass a hit saves.
Replacing the binary changes its time and almost always its size.

```voltaic
pub skip_key : &str -> &Path -> Option (&Path) -> String
skip_key emitted source project =
  hasher = blake3.Hasher.new!
  put (&mut hasher) b"voltaic check skip 1"
  put (&mut hasher) (rust_tokens emitted).as_bytes!
  | project is Some root =
    put (&mut hasher) b"cargo check --message-format=short --color=never --quiet"
    it = (package_files root source).into_iter!
    loop
      Some path = it.next! else break
      put (&mut hasher) (path.display!.to_string!.as_bytes!)
      put (&mut hasher) $ &(std.fs.read (&path)).unwrap_or_default!
  | project is None      = put (&mut hasher) b"rustc --edition 2024 --error-format=short --emit=metadata"
  identity = compiler_identity!
  verbose  = rustc_verbose!
  put (&mut hasher) identity.as_bytes!
  put (&mut hasher) verbose.as_bytes!
  it = std.env.vars!
  loop
    Some pair = it.next! else break
    | SKIP_ENVIRONMENT.contains (&pair.0.as_str!) or pair.0.starts_with "CARGO_CFG_" or pair.0.starts_with "CARGO_FEATURE_" =
      put (&mut hasher) pair.0.as_bytes!
      put (&mut hasher) pair.1.as_bytes!
  hasher.finalize!.to_string!

put : &mut blake3.Hasher -> &[u8] -> ()
put hasher bytes =
  length = .unwrap_or u64.MAX $ u64.try_from $ bytes.len!
  hasher.update (&length.to_le_bytes!)
  hasher.update bytes

compiler_identity : String
compiler_identity =
  | std.env.current_exe! is Ok exe =
    | std.fs.metadata (&exe) is Ok meta =
      stamp = (meta.modified!.ok!.and_then (t -> (t.duration_since std.time.UNIX_EPOCH).ok!)).map_or 0 (d -> d.as_nanos!)
      format "{(exe.display!)} {(meta.len!)} {stamp}"
    | _                                 = exe.display!.to_string!
  | _                              = String.new!

rustc_verbose : String
rustc_verbose =
  | crate.check.rustc_path! is Some rustc =
    mut command = Command.new (&rustc)
    command.args (["--version", "--verbose"])
    | command.output! is Ok out = (String.from_utf8_lossy (&out.stdout)).to_string!
    | _                         = String.new!
  | _                                     = String.new!
```

`package_files` lists every file cargo may read for a package, sorted: the package's own,
outside `target/` and hidden directories and leaving out the source being checked, whose
Rust is already in the key; the files of each path dependency its `Cargo.toml` names,
recursively; and the nearest `Cargo.lock`.

```voltaic
pub(crate) package_files : &Path -> &Path -> Vec PathBuf
package_files root source =
  own = source.canonicalize!.unwrap_or_else (_ -> source.to_path_buf!)
  found : Vec PathBuf = Vec.new!
  roots : Vec PathBuf = vec $ root.canonicalize!.unwrap_or_else (_ -> root.to_path_buf!)
  index = 0
  loop
    | not (index < roots.len!) =
      break
    here = roots[index].clone!
    walk_package (&here) $ found
    it = (path_dependencies $ &here).into_iter!
    loop
      Some dep = it.next! else break
      | not roots.contains (&dep) = roots.push dep
    index += 1
  | crate.dependency.lock_root root is Some locked = found.push (locked.join "Cargo.lock")
  found.retain (p -> p != &own)
  found.sort!
  found.dedup!
  found

walk_package : &Path -> &mut Vec PathBuf -> ()
walk_package dir into =
  | std.fs.read_dir dir is Ok entries =
    it = entries.flatten!
    loop
      Some entry = it.next! else break
      path = entry.path!
      name = entry.file_name!.to_string_lossy!.to_string!
      | name.starts_with '.' or name == "target" = ()
      | path.is_dir!                             = walk_package (&path) into
      | _                                        = into.push (path.canonicalize!.unwrap_or path)
    ()
  | _                                 = ()

path_dependencies : &Path -> Vec PathBuf
path_dependencies root =
  found : Vec PathBuf = Vec.new!
  | std.fs.read_to_string (root.join "Cargo.toml") is Ok manifest =
    it = manifest.lines!
    loop
      Some line = it.next! else break
      | line.find "path" is Some at =
        rest = line[at + 4..line.len!].trim_start!
        | rest.strip_prefix '=' is Some value =
          quoted = value.trim_start!
          | quoted.strip_prefix '"' is Some inner and inner.find '"' is Some close =
            dep = root.join (&inner[0..close])
            | (dep.join "Cargo.toml").is_file! = found.push (dep.canonicalize!.unwrap_or dep)
    found
  | _                                                             = found
```

The store is one small file per checked source under `target/voltaic/check/`, named for
the source's path and holding the key of its last **clean** rustc run; a run with any
diagnostic is never recorded, since its positions would point at old lines after an edit.
`VOLTAIC_CHECK_STORE` moves the store. `is_recorded` is a hit, and `record` writes the key
through a temporary file, so a concurrent reader never sees half of one.

```voltaic
pub skip_store : &Path -> PathBuf
skip_store source =
  | std.env.var_os SKIP_STORE_VARIABLE is Some dir = PathBuf.from dir
  | crate.dependency.lock_root source is Some root = ((root.join "target").join "voltaic").join "check"
  | std.env.var_os "XDG_CACHE_HOME" is Some dir    = (PathBuf.from dir).join "voltaic/check"
  | std.env.var_os "HOME" is Some home             = (PathBuf.from home).join ".cache/voltaic/check"
  | _                                              = std.env.temp_dir!.join "voltaic-check"

record_path : &Path -> PathBuf
record_path source =
  own  = source.canonicalize!.unwrap_or_else (_ -> source.to_path_buf!)
  name = blake3.hash (own.display!.to_string!.as_bytes!)
  (skip_store source).join (format "{name}.key")

pub is_recorded : &Path -> &str -> bool
is_recorded source key = (std.fs.read_to_string $ record_path source).is_ok_and (held -> held.trim! == key)

pub record : &Path -> &str -> ()
record source key =
  target = record_path source
  | target.parent! is Some dir =
    | std.fs.create_dir_all dir is Ok _ =
      scratch = target.with_extension (format "{(std.process.id!)}.tmp")
      | (std.fs.write (&scratch) key).is_ok! =
        _renamed = (std.fs.rename (&scratch) (&target)).ok!
        ()
      ()
    | _                                 = ()
    ()
  | _                          = ()

test "a comment and layout do not reach the token stream, and a doc comment does"
  plain = "fn main() {{\n    let x = 1; // one\n}}\n"
  moved = "fn main() {{ /* nothing */ let x = 1;\n\n}}"
  assert_eq (rust_tokens plain) (rust_tokens moved)
  assert_ne (rust_tokens "/// one\nfn f() {{}}\n") (rust_tokens "/// two\nfn f() {{}}\n") "rustc reads a doc comment"
  assert_ne (rust_tokens "fn f() -> u8 {{ 1 }}\n") (rust_tokens "fn f() -> u8 {{ 2 }}\n") "a literal is a token"

test "a literal keeps what looks like a comment inside it"
  assert_ne (rust_tokens "let s = \"// a\";\n") (rust_tokens "let s = \"// b\";\n")
  assert_ne (rust_tokens "let s = r#\"/* a */\"#;\n") (rust_tokens "let s = r#\"/* b */\"#;\n")
  assert_eq (rust_tokens "fn f<'a>(x: &'a str) -> char {{ '/' }} // c\n") "fn f<'a>(x: &'a str) -> char {{ '/' }}"

test "block comments nest"
  assert_eq (rust_tokens "a /* one /* two */ still */ b") "a b"

test "layout is one space, and none where there was none"
  assert_ne (rust_tokens "a b") (rust_tokens "ab")
  assert_eq (rust_tokens "a\n\n   b") (rust_tokens "a b")
```
