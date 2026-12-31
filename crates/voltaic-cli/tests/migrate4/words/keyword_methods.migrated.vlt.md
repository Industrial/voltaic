# Methods named after keywords

A `!` glued after a keyword is a call of a method that keyword names, as
`tests/probes/gaps/g19_keyword_methods.vlt.md` writes it, not a negation: `s.with!` stays,
where `words` once wrote `s.withnot`. The `&&` beside it is still a conjunction.

```voltaic
rust """
  pub struct S;
  impl S {{
      pub fn catch(&self) -> u32 {{ 1 }}
      pub fn with(&self) -> u32 {{ 2 }}
      pub fn union(&self) -> u32 {{ 3 }}
  }}
"""

pub total : S -> u32
total s = s.catch! + s.with! + s.union!

pub both : S -> bool
both s = s.with! > 1 and s.union! > 2
```
