# Writing the benchmark report

The `voltaic-bench` binary measures and writes `benchmarks/REPORT.md`. It transpiles
every example many times for the throughput table, runs the refinement measurements
over `tests/refine/`, and renders both with the machine they were taken on. Nothing
here is asserted
([doc 38 §1.4](<../../../docs/38 - 44 - Zero-cost Benchmarks.md#14-throughput-and-latency-are-reported-not-asserted>));
the measuring itself is in [`throughput`](throughput.vlt.md) and
[`refinement`](refinement.vlt.md).

```voltaic
@!voltaic::propagate

import voltaic_bench::{EDIT_FROM, EDIT_TO, Refinements, hit_rate, refinements, throughput}
```

`RUNS` is how many times each source is transpiled. `root` is the repository root,
two levels above this crate's manifest.

```voltaic
const RUNS : u32 = 200

root : PathBuf
root = .join "../.." $ Path::new $ env! \-> "CARGO_MANIFEST_DIR"
```

`main` reads the examples with `sources`, times each with `throughput`, and keeps a
row of name, size in bytes and mean time, summing the bytes and the means as it goes.
The rows are sorted slowest first. It then reads `tests/refine/`, measures it with
`refinements` against a scratch cache in the temporary directory, renders the report
and writes it, printing the path. A source that does not transpile ends the run with
its name.

```voltaic
main : Result () String
main =
  corpus = sources $ &(root ()).join "examples"
  mut rows : Vec (String, usize, Duration) = Vec::new ()
  mut total_bytes : usize = 0
  mut total_time = Duration::ZERO

  mut it = (&corpus).into_iter ()
  loop
    Some entry = it.next () else break
    name     = &entry.0
    r#text   = &entry.1
    measured = (throughput r#text RUNS).ok_or (format! \-> "{name} does not transpile")
    mean     = measured.1
    total_bytes += r#text.len ()
    total_time += mean
    rows.push (name.clone (), r#text.len (), mean)

  rows.sort_by_key (\r -> std::cmp::Reverse r.2)

  refined_corpus = sources $ &(root ()).join "tests/refine"
  refined = refinements (refined_corpus.as_slice ()) (&(std::env::temp_dir ()).join "voltaic-bench-refine")
  report  = render (&rows) total_bytes total_time (&machine ()) $ &refined
  path    = .join "benchmarks/REPORT.md" $ root ()
  ((std::fs::write (&path) report).map_err (\e -> e.to_string ()))?
  shown = path.canonicalize ().ok ().unwrap_or (path.clone ())
  println! \-> "wrote {(.display shown)}"
  Ok ()
```

`sources` reads every Voltaic source directly in a directory, in sorted order, as
pairs of file name and text. A literate page is translated to plain Voltaic by
`voltaic_driver::voltaic_text`, so a `.vlt` and a `.vlt.md` are measured as the same
language. `lexical.vlt` is skipped because it does not parse.

```voltaic
sources : &Path -> Result (Vec (String, String)) String
sources dir =
  mut found : Vec (String, String) = Vec::new ()
  shown = dir.display ()
  entries = (std::fs::read_dir dir).map_err (\e -> format! \-> "{shown}: {e}")
  mut paths : Vec PathBuf = (((entries.filter_map Result::ok).map (\entry -> entry.path ())).filter (\path -> voltaic_driver::is_voltaic path)).collect ()
  paths.sort ()
  mut it = paths.into_iter ()
  loop
    Some path = it.next () else break
    raw    = (std::fs::read_to_string $ &path).map_err (\e -> e.to_string ())
    r#text = voltaic_driver::voltaic_text (&path) raw
    name   = path.file_name ().unwrap_or_default ().to_string_lossy ().into_owned ()
    | name == "lexical.vlt" =
      continue
    found.push (name, r#text)
  Ok found
```

`machine` describes where the numbers were taken: the CPU's model name, which
`model_name` reads from the first `model name` line of `/proc/cpuinfo`, and whether
this is a debug or a release build.

```voltaic
machine : String
machine =
  read  = (std::fs::read_to_string "/proc/cpuinfo").ok ()
  found = read.and_then (\t -> model_name $ &t)
  cpu   = found.unwrap_or ("unknown CPU".to_string ())
  profile =
    | cfg! \-> debug_assertions = "debug"
    | _                         = "release"
  format! \-> "{cpu}, {profile} build"

model_name : &str -> Option String
model_name body =
  line  = body.lines ().find (\l -> l.starts_with "model name")
  split = line.split_once ": "
  Some $ split.1.trim ().to_string ()
```

`render` builds the report's text. It writes the fixed `HEADER`, the machine, the
methodology, a throughput summary in megabytes per second computed from the total
bytes over the total of the means, one table row per file, the refinement section,
and the fixed `CLOSER`.

```voltaic
render : &[(String, usize, Duration)] -> usize -> Duration -> &str -> &Refinements -> String
render rows total_bytes total_time machine_text refined =
  mut out = String::new ()
  out.push_str HEADER
  out.push_str (&format! \-> "## Machine\n\n{machine_text}\n\n")
  out.push_str (&format! \-> "## Methodology\n\n- Each source is transpiled **{RUNS} times**, after one discarded warm run.\n- *Transpile* means parse, analyse and emit, as `voltaic build` does, with the refinement stage left out (the Refinements section times it on its own). The analysis is placed at `/`, outside any workspace, so it reads no sibling sidecars and the figure does not depend on the directory the bench is run from (#455) — not `voltaic build`, which also writes a file and consults a cache, so timing it would time the filesystem.\n- The figure per file is the **mean**; the total is the sum of the means.\n- Timed with `std::time::Instant`. §1.1 measured that neither `hyperfine` nor `criterion` is available or pinned, and §6 declines to add one: a number reported to three significant figures does not need a statistics library.\n- `examples/lexical.vlt` is excluded, and only here — it does not parse, so transpiling it measures the error path. Every other sweep in the repository includes it deliberately.\n\n")

  bytes_f = ((u32::try_from total_bytes).ok ().map f64::from).unwrap_or 0.0
  per_byte =
    | bytes_f > 0.0 = total_time.as_secs_f64 () / bytes_f
    | _             = 0.0
  rate =
    | per_byte > 0.0 = 1.0 / per_byte / 1000000.0
    | _              = 0.0
  count = rows.len ()
  ms    = total_time.as_secs_f64 () * 1000.0
  out.push_str (&format! \-> "## Throughput\n\n{count} files, {total_bytes} bytes, {ms | .3} ms total — **{rate | .1} MB/s**.\n\n")

  out.push_str "| File | Bytes | Mean |\n|---|---:|---:|\n"
  mut it = rows.into_iter ()
  loop
    Some row = it.next () else break
    name  = &row.0
    bytes = row.1
    us    = row.2.as_secs_f64 () * 1000000.0
    out.push_str (&format! \-> "| `{name}` | {bytes} | {us | .1} µs |\n")

  out.push_str (&refinement_section refined)
  out.push_str CLOSER
  out
```

`refinement_section` writes the refinement table from a `Refinements`: the transpile
time, the cold and warm solve times and their ratios to it, and the cache's hit rate
on a warm rebuild and after one literal is edited. The thresholds it prints beside
the measures are the design's, stated for the reader and not checked here.

```voltaic
refinement_section : &Refinements -> String
refinement_section refined =
  transpile_ms = refined.transpile.as_secs_f64 () * 1000.0
  cold_ms      = refined.cold.as_secs_f64 () * 1000.0
  warm_ms      = refined.warm.as_secs_f64 () * 1000.0
  ratio =
    | transpile_ms > 0.0 = cold_ms / transpile_ms
    | _                  = 0.0
  warm_ratio =
    | transpile_ms > 0.0 = warm_ms / transpile_ms
    | _                  = 0.0
  edited       = hit_rate refined.edited_queries * 100.0
  warm_rate    = hit_rate refined.warm_queries * 100.0
  asked        = refined.cold_queries.asked
  edited_asked = refined.edited_queries.asked
  files        = refined.files
  format! \-> "\n## Refinements\n\nPlan 97 (`docs/95 - 97 - Refinements.md`) leaf 3, and doc 88 §4.2's two thresholds, over the {files} programs in `tests/refine/` with the pinned solver (`docs/COMPILER.md` §6). Reported, not asserted. The compiler's own crates and `examples/` hold no refinement, so for them the stage asks nothing and costs nothing.\n\n| Measure | Value | Threshold |\n|---|---:|---|\n| transpile, sum of means | {transpile_ms | .3} ms | |\n| cold solve ({asked} queries, empty cache) | {cold_ms | .1} ms | |\n| cold solve / transpile | **{ratio | .0}×** | 10× is a design failure |\n| warm solve (all remembered) | {warm_ms | .3} ms, {warm_ratio | .1}× transpile | |\n| hit rate, warm rebuild | {warm_rate | .0}% | |\n| hit rate after editing one literal (`{EDIT_FROM}` to `{EDIT_TO}`), {edited_asked} asked | **{edited | .0}%** | below 80% means the context hash is too fine |\n\nEvery query of a build goes to one Z3 process, each between `(push)` and `(pop)` (#247), so a build pays Z3's startup (`docs/COMPILER.md` §6) once rather than once per query; doc 95 §10.12 records the measurement.\n"
```

`HEADER` and `CLOSER` are the report's opening and closing sections, which do not
depend on a measurement: what the report holds and what it leaves to the gate, and
why watch latency is not measured.

```voltaic
const HEADER : &str = "# Benchmarks\n\nPlan 44 (`docs/38 - 44 - Zero-cost Benchmarks.md`) leaf 2. Regenerate with:\n\n```bash\ncargo run -p voltaic-bench\n```\n\n## What is here, and what is not\n\n**The zero-cost claim is not in this document.** It is asserted in the gate, as identical optimised LLVM IR, by `crates/voltaic-bench/tests/zero_cost.rs`. §1.2 explains why it is not a timing: a timing assertion is a flaky gate, and three rows of this project have already written *unexplained* into their results because a gate failed for a load-dependent reason.\n\nWhat *is* here is the measurement that cannot be made exact — how fast transpiling is. It is **reported, not asserted**, for the same reason, and because a threshold would encode one machine's speed into the repository.\n\n"
const CLOSER : &str = "\n## Watch latency\n\n**Not measured, and the reason is worth more than a number would be.**\n\nPlan 09's watcher rebuilds on a filesystem event, so its latency is `notify`'s delivery plus a transpile plus a write. The transpile is the column above — tens of microseconds — and the other two are the filesystem's, which is not Voltaic's claim to make.\n\nMeasuring the whole thing would produce a number dominated by `notify`'s debounce and the page cache, reported as though it described the compiler. That is the failure mode plan 44 §1.4's *losses reported* discipline exists to prevent, so this section reports the loss instead: **the row did not measure what its register cell asked for**, because the measurement would have been misleading. The successor is whoever wants an end-to-end figure and is willing to name the filesystem in it.\n"
```
