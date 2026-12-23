# Timing a transpile

`throughput` measures how long one source takes to go from text to Rust in memory,
and `transpile` is the work it times. The refinement stage is left out here and timed
on its own in [`refinement`](refinement.vlt.md).

```voltaic
@!voltaic::propagate

import std::path::Path
import std::time::{Duration, Instant}
```

`NOWHERE` is the directory the analysis is told the source lives in. It is the
filesystem root, which holds no sibling sidecars, so the figure does not depend on
where the benchmark is run from.

`throughput` transpiles the source once and discards the result, so the first-run
costs are not counted, then transpiles it `runs` times against one clock. It answers
the total and the mean, or `None` when the source does not transpile.

```voltaic
const NOWHERE : &str = "/"

pub throughput : &str -> u32 -> Option (Duration, Duration)
throughput source runs =
  _warm = transpile source

  started = Instant::now ()
  mut it = (0..runs).into_iter ()
  loop
    Some _run = it.next () else break
    _dropped = transpile source
  total = started.elapsed ()
  mean  = total / runs.max 1
  Some (total, mean)
```

`transpile` parses, analyses and emits one source and answers the Rust. It answers
`None` when the source does not parse or when analysis leaves something open. It
writes no file and reads no cache, which is the difference from `voltaic build`.

```voltaic
pub transpile : &str -> Option String
transpile source =
  mut program = (voltaic_parser::parse_source source).ok ()
  analysis    = voltaic_driver::analyse_with (&mut program) (Path::new NOWHERE) false
  | !analysis.open.is_empty () =
    return None
  scope   = voltaic_emit::MethodScope::enter $ voltaic_emit::MethodTable::from_spans $ analysis.methods.as_slice ()
  emitted = voltaic_emit::emit $ &program
  drop scope
  Some emitted
```
