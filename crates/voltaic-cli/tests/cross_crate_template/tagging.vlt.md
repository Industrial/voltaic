# tagging

`tagged` names `tag`, which is not published with it, so its copy here
would call this file's `tag` instead. The import is refused.

```voltaic
import monads::tagged::tagged

tag : u8 -> u8
tag n = n * 100

pub shown : Option u8 -> Option u8
shown x = tagged x
```
