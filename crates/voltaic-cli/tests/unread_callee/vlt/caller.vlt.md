# caller

Under `@!voltaic::propagate`, `load` and `twice` call `fetch` and `known` from `helper.vlt.md`. `fetch` has no signature, so the caller cannot know whether it fails.

```voltaic
@!voltaic::propagate

import crate::helper::fetch
import crate::helper::known

pub load : u8 -> u8
load n = fetch n

pub twice : u8 -> u8
twice n = known $ fetch n
```
