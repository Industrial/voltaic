# A diagnostic in a response

A `Diagnostic` is what a tool returns for each thing the compiler or rustc reported:
the code, the severity, the message, the path, the start and end as 1-based lines and
columns in characters, the notes, and the help when there is one.
`diagnostic_from_voltaic` builds it from the compiler's own diagnostic by way of
`voltaic_diag::wire`, the projection `voltaic check --json` also prints, so the two
outputs cannot drift apart
([doc 44 §1.3](<../../../docs/44 - 50 - MCP Server.md#13-the-json-is-a-projection-of-diagnostic-not-a-serialization-of-it>)).

```voltaic
@derive Debug Clone PartialEq Eq serde::Serialize schemars::JsonSchema
pub data Diagnostic
  pub code       String
  pub severity   String
  pub message    String
  pub path       String
  pub line       usize
  pub column     usize
  pub end_line   usize
  pub end_column usize
  pub notes      (Vec String)
  @serde skip_serializing_if "Option::is_none"
  pub help (Option String)

pub(crate) diagnostic_from_voltaic : &voltaic_diag::Diagnostic -> Diagnostic
diagnostic_from_voltaic diagnostic =
  found = voltaic_diag::wire diagnostic
  Diagnostic {
    code = found.code,
    severity = found.severity,
    message = found.message,
    path = found.path,
    line = found.line,
    column = found.column,
    end_line = found.end_line,
    end_column = found.end_column,
    notes = found.notes,
    help = found.help,
  }
```
