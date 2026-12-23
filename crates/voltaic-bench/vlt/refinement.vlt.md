# Timing the refinement stage

`refinements` measures what discharging refinements costs over a corpus of programs:
the solver's time with an empty cache and with a full one, and how much of the cache
survives a small edit. The report sets these against the transpile time of the same
programs. The stage itself is
[doc 95](<../../../docs/95 - 97 - Refinements.md>).

```voltaic
@!voltaic::propagate

import voltaic_driver::refine_in

import crate::throughput::throughput
```

`EDIT_FROM` and `EDIT_TO` are the edit made for the last measurement: one literal in
each program that holds it gains an element.

```voltaic
pub const EDIT_FROM : &str = "[4, 5, 6]"
pub const EDIT_TO : &str = "[4, 5, 6, 7]"
```

A `Refinements` is the result: the number of files, the summed transpile time, the
summed cold and warm solve times, and the query counts of the cold run, the warm run
and the run after the edit.

`refinements` empties the cache directory and then makes two passes over the corpus.
The first transpiles each program for its mean time, then refines it twice against
the same cache, timing both: the first call asks the solver everything, the second
should remember everything. The second pass applies the edit to each program and
refines it once more, keeping only the query counts. The cache directory is removed
at the end. A program that does not transpile or parse ends the measurement with its
name.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Refinements
  pub files          usize
  pub transpile      Duration
  pub cold           Duration
  pub warm           Duration
  pub cold_queries   Queries
  pub warm_queries   Queries
  pub edited_queries Queries

pub refinements : &[(String, String)] -> &Path -> Result Refinements String
refinements corpus cache =
  solver = Solver::discover ()
  _      = ~std::fs::remove_dir_all cache
  mut out = Refinements {
    files = corpus.len (),
    transpile = Duration::ZERO,
    cold = Duration::ZERO,
    warm = Duration::ZERO,
    cold_queries = Queries::default (),
    warm_queries = Queries::default (),
    edited_queries = Queries::default (),
  }
  mut it = corpus.iter ()
  loop
    Some entry = it.next () else break
    timed = (throughput (&entry.1) 20).ok_or (format! \-> "{entry.0} does not transpile")
    out.transpile += timed.1
    program = (voltaic_parser::parse_source $ &entry.1).map_err (\_ -> format! \-> "{entry.0} does not parse")
    started = Instant::now ()
    cold    = refine_in (&program) (&solver) (Some $ cache.to_path_buf ())
    out.cold += started.elapsed ()
    again = Instant::now ()
    warm  = refine_in (&program) (&solver) (Some $ cache.to_path_buf ())
    out.warm += again.elapsed ()
    out.cold_queries := added out.cold_queries cold.1
    out.warm_queries := added out.warm_queries warm.1
  mut it = corpus.iter ()
  loop
    Some entry = it.next () else break
    edited  = entry.1.replace EDIT_FROM EDIT_TO
    program = (voltaic_parser::parse_source $ &edited).map_err (\_ -> format! \-> "{entry.0} does not parse once edited")
    after   = refine_in (&program) (&solver) (Some $ cache.to_path_buf ())
    out.edited_queries := added out.edited_queries after.1
  _ = ~std::fs::remove_dir_all cache
  Ok out
```

`added` sums two query counts. `hit_rate` is the share of queries that were
remembered and not asked, and is `1.0` when there were none.

```voltaic
added : Queries -> Queries -> Queries
added left right = Queries {
  asked = left.asked + right.asked,
  remembered = left.remembered + right.remembered,
}

pub hit_rate : Queries -> f64
hit_rate queries =
  total = queries.asked + queries.remembered
  | total == 0 =
    return 1.0
  numerator   = f64::from $ (u32::try_from queries.remembered).unwrap_or u32::MAX
  denominator = f64::from $ (u32::try_from total).unwrap_or u32::MAX
  numerator / denominator
```
