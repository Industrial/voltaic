# The diagnostic

A `Diagnostic` is one finding: its code, whether it is fatal, a message, the byte span it
points at, related spans with their labels, notes, an optional help line, and the path and
text of the file it is about. Carrying the source text means a diagnostic can be rendered
anywhere without going back to the file. [`render`](render.vlt.md) prints it and
[`wire`](wire.vlt.md) flattens it for `--json`.

```voltaic
import std::error::Error
import std::fmt::{Display, Formatter, Result}
```

`Severity` is an error or a warning. Only an error is fatal, which is what decides whether
a build stops. `to_miette` gives the matching severity for the graphical renderer.

```voltaic
@derive Debug Clone Copy PartialEq Eq Default
pub data Severity
  @default
  = Error
  | Warning

  pub is_fatal : Self -> bool
  is_fatal =
    | it is Severity::Error = true
    | _                       = false

  pub to_miette : Self -> miette::Severity
  to_miette =
    | it is Severity::Error   = miette::Severity::Error
    | it is Severity::Warning = miette::Severity::Warning
```

`Diagnostic` displays as its message and is a standard `Error`, so a stage can return one
through `?`.

```voltaic
@derive Debug Clone
pub data Diagnostic
  pub code     DiagnosticCode
  pub severity Severity
  pub message  String
  pub span     Span
  pub related  (Vec (Span, String))
  pub notes    (Vec String)
  pub help     (Option String)
  pub path     String
  pub source   String

instance Display Diagnostic
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f = write! \-> f \-> "{it.message}"

instance Error Diagnostic
```
