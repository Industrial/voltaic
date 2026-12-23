# Fallible functions read from source

When a sibling directory has no sidecars to say which of its functions can fail,
`fallible_in` reads its sources directly. It parses each file and lists every public
free function whose written return type is a `Result` or an `Option`, under the name
`@<head>::<function>`, with the shape `written_shape` reads off the type: one for
`Result`, two for `Option`. [doc 112, Dependency Signatures](<../../../docs/112 - 114 - Dependency Signatures.md>) describes how the shapes are used.

```voltaic
import std::path::Path

pub fallible_in : &Path -> &str -> Vec (String, u8)
fallible_in dir head =
  mut found = Vec::new ()
  mut sources : Vec PathBuf = Vec::new ()
  gather dir $ &mut sources
  sources.sort ()
  mut it = sources.into_iter ()
  loop
    Some path = it.next () else break
    Ok raw = std::fs::read_to_string $ &path else continue
    text = crate::literate::voltaic_text (&path) raw
    Ok program = voltaic_parser::parse_source $ &text else continue
    mut it1 = program.items.iter ()
    loop
      Some item = it1.next () else break
      Item::Fn f = item else continue
      | f.visibility == Visibility::Private || f.owner.is_some () || f.member =
        continue
      Some ret = &f.sig.ret else continue
      shape = written_shape $ &ret.text
      | shape != 0 = found.push (format! \-> "@{head}::{f.name.text}", shape)
  found

pub written_shape : &str -> u8
written_shape text =
  first = (text.trim ().split ' ').next ().unwrap_or ""
  head  = (first.split '<').next ().unwrap_or ""
  | head == "Result" = 1
  | head == "Option" = 2
  | _                = 0

gather : &Path -> &mut Vec PathBuf -> ()
gather dir into =
  Ok entries = std::fs::read_dir dir else return ()
  mut it = entries.flatten ()
  loop
    Some found = it.next () else break
    path = found.path ()
    | path.is_dir () =
      gather (&path) into
      continue
    shown = path.to_string_lossy ().to_string ()
    | crate::literate::is_voltaic (&path) && !(PathBuf::from $ format! \-> "{shown}.sig").is_file () = into.push path
  ()

test "a written return type says whether a call can fail or be absent"
  assert_eq! \-> written_shape "Result u16 String" \-> 1
  assert_eq! \-> written_shape "Result<u16, String>" \-> 1
  assert_eq! \-> written_shape "Option u8" \-> 2
  assert_eq! \-> written_shape "ResultSet" \-> 0
  assert_eq! \-> written_shape "u8" \-> 0
```
