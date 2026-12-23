# The wire format

`--json` reports each diagnostic as a flat record, documented in
[the JSON output reference](<../../../docs/JSON_OUTPUT.md>). This file defines that record.
`WIRE_SCHEMA` is its version and `WIRE_FIELDS` lists its field names in order, which the
reference is checked against.

```voltaic
import crate::diagnostic::Diagnostic
import crate::render::line_col

pub const WIRE_SCHEMA : u64 = 1
pub const WIRE_FIELDS : &[&str] = &["code", "severity", "message", "path", "line", "column", "end_line", "end_column", "notes", "help"]
```

`Wire` is the record: the code as text, the severity as `error` or `warning`, the message,
the path, the start and end of the span as 1-based lines and character columns, the notes
and the help.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Wire
  pub code       String
  pub severity   String
  pub message    String
  pub path       String
  pub line       usize
  pub column     usize
  pub end_line   usize
  pub end_column usize
  pub notes      (Vec String)
  pub help       (Option String)
```

`wire` flattens a `Diagnostic` into a `Wire`, converting the byte span with
[`line_col`](render.vlt.md). Related spans are not part of the record.

```voltaic
pub wire : &Diagnostic -> Wire
wire found =
  start = line_col (&found.source) found.span.0
  end   = line_col (&found.source) found.span.1
  severity =
    | found.severity.is_fatal () = "error"
    | _                          = "warning"
  Wire {
    code = found.code.text (),
    severity = severity.to_string (),
    message = found.message.clone (),
    path = found.path.clone (),
    line = start.0,
    column = start.1,
    end_line = end.0,
    end_column = end.1,
    notes = found.notes.clone (),
    help = found.help.clone (),
  }
```
