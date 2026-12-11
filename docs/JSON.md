# Diagnostics as JSON

One versioned document reports diagnostics to a program rather than a person.
`voltaic build`, `check`, `fmt --check`, `gen --check` and `cargo-check` print
it with `--json`, and the MCP tools (`voltaic_build`, `voltaic_check`,
`voltaic_fmt`) return the same diagnostic records. The type is
`voltaic_diag::Report`; this page is its documentation, and
`crates/voltaic-cli/tests/json/*.json` are its fixtures (Industrial/voltaic#38).

```json
{
  "schema": 1,
  "ok": false,
  "diagnostics": [
    {
      "code": "VLT0102",
      "severity": "error",
      "message": "expected an expression",
      "file": "src/main.vlt",
      "line": 5,
      "column": 3,
      "end_line": 5,
      "end_column": 4,
      "notes": [],
      "help": "..."
    }
  ],
  "out_of_date": ["src/lib.vlt"]
}
```

| Field | Meaning |
|---|---|
| `schema` | The shape's version, `1`. A change that removes or renames a field raises it; adding an optional field does not. |
| `ok` | Whether the command passed. The exit code agrees: `0` exactly when `ok` is true (`cargo-check` exits with cargo's own code). |
| `diagnostics` | Every diagnostic, warnings included, in the order the command found them. Always present, possibly empty. |
| `out_of_date` | `fmt --check`: the files that are not formatted. `gen --check`: the generated paths that differ, as `gen --check` names them. Left out when empty. |

A diagnostic record:

| Field | Meaning |
|---|---|
| `code` | `VLTnnnn` for Voltaic's own codes (the table is in the `voltaic_reference` MCP tool's reference), or rustc's code (`E0308`) unrenumbered, or the lint level for an uncoded rustc lint. |
| `severity` | `error` or `warning`. |
| `message` | One line. |
| `file` | The `.vlt` as the command was given it, never the generated `.rs`. |
| `line`, `column` | The start, 1-based; the column counts characters, not bytes. |
| `end_line`, `end_column` | The end of the span, exclusive, on the same scale. |
| `notes` | Further lines, possibly empty. |
| `help` | A suggested fix, left out when there is none. |

## What stays text

stdout carries the document and nothing else. Three things are not diagnostics
and still go to stderr as text: an argument the command refuses (`fmt --json`
without `--check`, an unknown flag), a file that cannot be read or written, and
the lines cargo itself prints for `cargo-check`. A consumer reads stdout as one
document when the command printed one, and stderr otherwise.

`voltaic sig --json` predates this schema and prints a different document, the
judgements Lattice inferred, tagged `"format": "voltaic-sig/1"`
(`crates/voltaic-cli/tests/sig_json.rs`). It lists definitions rather than
diagnostics, so it keeps its own shape.

`voltaic watch` streams and `voltaic lean` writes a file; neither takes `--json`.
