# A template naming an unpublished helper

A template is copied into the file that calls it, where every name in its body is looked
up again. `tagged` calls `tag`, which lives beside it in `escaped/home.vlt.md` and is not
published, so its copy here would call this file's `tag` instead, or nothing. The import
is refused.

```voltaic
import crate::escaped::home::tagged

tag : u8 -> u8
tag n = n * 100

main : ()
main =
  println! \-> "{(tagged (Some 1)) | ?}"
  ()
```
