# Diagnostics

`voltaic-diag` is the crate every stage of the compiler reports through. It holds the
catalogue of diagnostic codes ([`code`](code.vlt.md)), the diagnostic itself
([`diagnostic`](diagnostic.vlt.md)), the two ways of printing one to a terminal
([`render`](render.vlt.md)), the flat record `--json` writes ([`wire`](wire.vlt.md)), and
the source map that carries a line of generated Rust back to the `.vlt` it came from
([`source`](source.vlt.md)). This file declares the modules and re-exports what the other
crates use, so they name `voltaic_diag::Diagnostic` rather than a module path.
[Doc 10](<../../../docs/10 - 05 - Diagnostics.md>) and
[doc 11](<../../../docs/11 - 06 - Source Map.md>) are the designs.

```voltaic
@!voltaic::propagate

module code
module diagnostic
module render
module source
module wire

pub import code.{Code, DiagnosticCode, Lint}
pub import diagnostic.{Diagnostic, Severity}
pub import render.{line_col, render}
pub import source.VERSION as MAP_VERSION
pub import source.{Origin, SourceMap, Span, parse_map, render_map}
pub import wire.{WIRE_FIELDS, WIRE_SCHEMA, Wire, wire}
```
