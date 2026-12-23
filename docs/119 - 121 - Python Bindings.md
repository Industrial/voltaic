# 119 — Plan 121: Python bindings from signatures

Plan ID: `python-bindings`
Depends on: 94, 100
Status: `done`
Ticket: Industrial/voltaic#159 (doc-89 row 121)

---

## 1. What this plan is

`@voltaic::export <crate>` above a `pub` function writes the PyO3 glue for it, and checks that Python can take and return what the signature says. Voltaic stays a source-to-source compiler: it emits Rust, cargo builds it, and the author runs `maturin`. No binding crate is named by the compiler, and none is in any manifest of this workspace.

## 2. The surface

```
@!voltaic::export pyo3 module = scorer

@voltaic::export pyo3
pub score : f64 -> Vec i64 -> Option String
score weight hits = …
```

The first line is the whole module declaration, written once in the crate-root file (`lib.vlt` or `main.vlt`, or a file with no sibling root). The attribute above a function carries the binding crate's name. The `.vrs` is:

```
#[pyo3::pyfunction]
pub fn score(weight: f64, hits: Vec<i64>) -> Option<String> { … }

#[pyo3::pymodule]
#[pyo3(name = "scorer")]
mod __vlt_python {
    #[pymodule_export]
    use super::score;
}
```

Both attributes are read the way `@voltaic::lowering` is, from attribute trivia, and are dropped from the output. The pass is `crates/voltaic-driver/vlt/python.vlt.md`, run at the end of the analysis.

## 3. Decision table (owner's rulings of 2026-12-12, all accepted)

| # | Question | Decision |
|---|---|---|
| 1 | Who names the crate | The author, in the attribute. The compiler holds PyO3's macro names (`pyfunction`, `pymodule`, `pymodule_export`) and the `name` helper that `pymodule` reads, never a crate path and never a dependency. Another binding target is another shape of the same kind. |
| 2 | Exportable types | Integers `i8`–`i64`, `u8`–`u64`, `isize`, `usize`, `f32`, `f64`, `bool`, `char`, `()`, `String`, `&str`, and `Vec`, `Option` and tuples of those. Refused, naming the parameter: any other reference or slice, a generic still polymorphic after solving, a function or closure, and a user `data` that is not itself exported (§7.1). A function's whole return value may be a `Result` (§7.2); a `Result` anywhere else is refused. |
| 3 | Module | One hygienic `mod __vlt_python` per crate, in the root file. A missing module name is `VLT0904`. An export in another file is gathered by the root from that file's sidecar (§7.3). |
| 4 | Testing | Exact-text fixtures (`crates/voltaic-driver/tests/export.rs`, `tests/export/`) and `tests/ui/export_*`. No `examples/` program, because `examples.rs` would need `pyo3`. |
| 5 | maturin | Not involved. §5 shows the author-side setup. |
| 6 | Visibility | The function must be `pub`; a private one is `VLT0905`, because rustc's error would point inside generated code. |
| 7 | Process | One PR; follow-ups are separate tickets (§6). |

The check runs on Lattice's solved judgement, not on the written signature, so an unsigned definition is checked as well. A hole or an unresolved application in the solved type is "still polymorphic".

## 4. Diagnostics

| Code | Name | When |
|---|---|---|
| `VLT0903` | export type | A parameter or the return value has a type Python has no conversion for. The message names the parameter and the type. |
| `VLT0904` | export shape | The attribute names no crate, a crate has no module name, two module names, a module name that is not an identifier, or exports naming two crates. |
| `VLT0905` | export site | The function is not `pub`, is a member of a type, the attribute is on something other than a free function or a `data`, or a file that is not the crate root writes the module declaration. |
| `VLT0906` | export class | A `data` exported as a class is not `pub`, has type parameters, is not one constructor with named fields (§7.1). |
| `VLT0907` | export error | A returned `Result`'s error is not a named type: a reference, tuple, function or still-generic type (§7.2). |

A file is the crate root when it is `lib.vlt` or `main.vlt`, or when its directory holds neither.

## 5. Author-side setup

The crate's `Cargo.toml` is the author's: `crate-type = ["cdylib"]`, a `pyo3` dependency with the `extension-module` feature, and a `pyproject.toml` with `maturin` as its build backend. `maturin develop` builds the generated `.rs` and installs the module, which Python then imports by the `module =` name.

## 6. Follow-ups

All four follow-ups of the first plan are done, in §7: #572 (`#[pyclass]`), #573 (`Result`), #574 (exports across files) and #575 (the smoke job). What is still left:

- A class is exported only from the file that declares it as a parameter or return type of an exported function in that file. A function in another file taking it is refused as an unexported `data`.
- No `#[pymethods]` beyond the generated `#[new]`: methods on a class are the author's, in Rust terms.
- A module-level constant or a submodule is not exported.

## 7. Follow-ups done

### 7.1 `#[pyclass]` for `data` (#572)

`@voltaic::export pyo3` above a `pub data` with one constructor of named fields and no type parameters writes

```
#[pyo3::pyclass(get_all, set_all)]
pub struct Point { x: f64, y: f64 }

#[pyo3::pymethods]
impl Point {
    #[new]
    fn __vlt_new(x: f64, y: f64) -> Self { Point { x, y } }
}
```

and lists the type in the module (`#[pymodule_export] use super::Point;`). The compiler holds the macro names `pyclass` and `pymethods` and the helper `new`, as it does for `pyfunction`; the binding crate is the author's. Every field must be a type Python can hold (§3 row 2, or another exported class of the file), checked on the written field type. A class must be `Clone` (the derive `data` already writes) to be taken by value, which rustc checks. A shape that cannot be a class is `VLT0906`. Fixtures: `crates/voltaic-driver/tests/export/class.vlt.md` and its `.vrs`, `class_generic.vlt`, `class_field.vlt`.

### 7.2 `Result` and `PyErr` (#573)

A function's whole return value may be `Result T E`: `T` is checked as any return value, and `E` must be a named type (not a reference, tuple, function or generic), otherwise `VLT0907`. PyO3 turns an `Err(e)` into a raised exception when `E: Into<PyErr>`, which is the author's to provide: `E` is `PyErr` itself, a std error PyO3 already converts, or an author type with `impl From<E> for PyErr`. **The compiler names no crate and emits no conversion**; whether the conversion exists is rustc's answer, as with any other trait bound. A `Result` as a parameter, or nested inside `Vec`, `Option` or a tuple, stays `VLT0903`.

### 7.3 Exports across files (#574)

A file that is not the crate root may now carry exports. `voltaic sig --emit` writes one `@export <crate> <name>` line per exported `pub` function or `data` into that file's `.vlt.sig`, and the root file's pass reads the sidecars beside it (the root's own is skipped) and lists each as `super::<module>::<name>`, with `<module>` the file's path relative to the `vlt/` directory. The binding crate must match the root's. The file must be declared a module of the root (`module shapes`), which rustc checks. A stale or missing sidecar silently drops that file's exports, so `voltaic fmt` or `sig --check` is part of the workflow, and `VLT0901` fires when a sidecar disagrees with its source (the `@export` lines are part of what it compares). The module declaration itself stays in the root file (`VLT0905` otherwise). Fixture: `crates/voltaic-driver/tests/export_across/vlt/`.

### 7.4 The smoke job (#575)

`.github/workflows/python-smoke.yml`, run by `workflow_dispatch` and nightly and never gating, builds the fixture crate `tests/python_smoke/` under `nix shell nixpkgs#python3 nixpkgs#maturin` and imports it from real Python. `scripts/python-smoke.sh` is the same thing locally.
