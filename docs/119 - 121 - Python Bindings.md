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

Both attributes are read the way `@voltaic::lowering` is, from attribute trivia, and are dropped from the output. The pass is `crates/voltaic-driver/vlt/python.vlt`, run at the end of the analysis.

## 3. Decision table (owner's rulings of 2026-12-12, all accepted)

| # | Question | Decision |
|---|---|---|
| 1 | Who names the crate | The author, in the attribute. The compiler holds PyO3's macro names (`pyfunction`, `pymodule`, `pymodule_export`) and the `name` helper that `pymodule` reads, never a crate path and never a dependency. Another binding target is another shape of the same kind. |
| 2 | Exportable types | Integers `i8`–`i64`, `u8`–`u64`, `isize`, `usize`, `f32`, `f64`, `bool`, `char`, `()`, `String`, `&str`, and `Vec`, `Option` and tuples of those. Refused, naming the parameter: any other reference or slice, a generic still polymorphic after solving, a function or closure, a user `data`, and `Result`. |
| 3 | Module | One hygienic `mod __vlt_python` per crate, in the root file. A missing module name is `VLT0904`. An export in another file is `VLT0905`, pointing at #33. |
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
| `VLT0905` | export site | The function is not `pub`, is a member of a type, is exported from a file that is not the crate root, or the attribute is on something other than a free function. |

A file is the crate root when it is `lib.vlt` or `main.vlt`, or when its directory holds neither. Cross-file export needs the sidecar to carry exports (#33) and is a follow-up.

## 5. Author-side setup

The crate's `Cargo.toml` is the author's: `crate-type = ["cdylib"]`, a `pyo3` dependency with the `extension-module` feature, and a `pyproject.toml` with `maturin` as its build backend. `maturin develop` builds the generated `.rs` and installs the module, which Python then imports by the `module =` name.

## 6. Follow-ups, not in this plan

- `#[pyclass]` for user `data`.
- `Result` and a raised `PyErr`.
- Exports gathered across files through the sidecar (#33).
- An opt-in CI job that builds a `cdylib` and imports it from real Python.
