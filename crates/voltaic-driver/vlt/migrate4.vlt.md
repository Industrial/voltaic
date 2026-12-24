# The 4.0 rewrites, in order

`voltaic migrate` with no pass flag, on a 3.x file, runs every rewrite in `DEFAULT_PASS`,
in this order, each gated against the text before it. The order is the one
[doc 142 §3.1](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#31-the-default-pass>)
fixes, and each rewrite is a page of its own under `migrate4/`, written by its ticket and
registered here by the integrator. `OUTSIDE_THE_PASS` holds the rewrites that run only
when `--only` names them: the ones doc 142 keeps out of the default pass, and the probe the
framework's own tests exercise it with. [`page`](migrate4/page.vlt.md) is the framework
itself: the rewrite's interface, the page layer, the gate shapes and the run.

```voltaic
pub module page

module probe
module shadow_rename

import crate::migrate4::page::Rewrite

pub const DEFAULT_PASS : &[Rewrite] = &[shadow_rename::SHADOW_RENAME]
pub const OUTSIDE_THE_PASS : &[Rewrite] = &[probe::PROBE_RENAME]
```
