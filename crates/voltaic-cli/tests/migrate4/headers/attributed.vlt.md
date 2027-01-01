# An attributed `given` instance of a class this file declares

A `given` header cannot stand at the top level without the word, so `Ledger`'s instance
would move under `data Ledger a`. It is an instance of `Describe`, a class this file
declares, and it carries an attribute, and the parser refuses an attributed block of a
class this file declares under its type (`VLT0148`), so the rewrite refuses the file as
manual. The same instance with a plain header loses the word where it stands, attribute
and all (`attributed_foreign.vlt.md`). The rewrites before it, `macro_call` and `dotted`,
have already changed it by then.

```voltaic
import std::fmt::Display

class Describe
  describe : &Self -> String

data Ledger a

@cfg test
instance given <A: Display> Describe (Ledger A)
  describe it = format! \-> "{} on {}" \-> it.0 \-> std::env::consts::OS
```
