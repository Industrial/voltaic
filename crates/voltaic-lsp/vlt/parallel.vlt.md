# The `par` hint and its action

The compiler never writes `par`, but where `par` would be safe the language server says so:
a hint, `VLT1007`, on a sequential list comprehension the driver finds eligible, and a code
action on the same range that inserts `par ` before its `[`
([doc 141 §8](<../../../docs/141 - Names, Records and Declarations.md#8-528--par-as-a-hint-and-a-code-action>)).
The lint is `allow` by default, so a build never prints it; the editor shows it as a
`Hint`, the faintest severity, beside the other diagnostics. Both read
`voltaic_driver::par_hints`, so they cannot disagree, and the action is offered only where
the hint is.

```voltaic
import lsp_types::{CodeAction, CodeActionKind, CodeActionOrCommand, Diagnostic, DiagnosticSeverity, NumberOrString, Range, TextEdit, Uri, WorkspaceEdit}

import crate::serve::{offset_of, path_of, position_of, range_of}
```

`spans_in` asks the driver for the eligible comprehensions of a document. The text the
server holds for a literate page is already its Voltaic text (`Documents`), whose code
lines keep their line index, so a position found in it is the same position in the page.
`hints` is the diagnostic for each, coded `VLT1007` with the `Hint` severity.

```voltaic
spans_in : &Uri -> &str -> Vec (usize, usize)
spans_in uri source = voltaic_driver::par_hints (&path_of uri) source

pub(crate) hints : &Uri -> &str -> Vec Diagnostic
hints uri source =
  found     = spans_in uri source
  code_text = (voltaic_diag::DiagnosticCode::from voltaic_diag::Code::ParallelEligible).text ()
  said      = voltaic_driver::PAR_HINT_MESSAGE
  help      = voltaic_driver::PAR_HINT_HELP
  (found.iter ().map (\span -> Diagnostic {
    range = range_of source (*span),
    severity = Some DiagnosticSeverity::HINT,
    code = Some $ NumberOrString::String $ code_text.clone (),
    code_description = None,
    source = Some $ "voltaic".to_string (),
    message = format! \-> "{said}\nhelp: {help}",
    related_information = None,
    tags = None,
    r#data = None,
  })).collect ()
```

`actions` offers, for each eligible comprehension the requested range touches, the edit
that inserts `par ` at its start. The title says *may* run faster, as the ruling does: the
compiler can prove the change safe, not that it is faster.

```voltaic
@allow(clippy::mutable_key_type, reason = "WorkspaceEdit's changes are keyed by Uri, the type lsp-types itself uses for that map")
pub(crate) actions : &str -> &Uri -> Range -> Vec CodeActionOrCommand
actions source uri within =
  found   = spans_in uri source
  low     = offset_of source within.start
  high    = offset_of source within.end
  mut out = Vec::new ()
  mut it = found.iter ()
  loop
    Some span = it.next () else break
    | high < span.0 || low > span.1 =
      continue
    at = position_of source span.0
    edit = TextEdit {
      range = Range {
        start = at,
        end = at,
      },
      new_text = "par ".to_string (),
    }
    mut changes = HashMap::new ()
    changes.insert (uri.clone ()) (vec! \-> edit)
    out.push (CodeActionOrCommand::CodeAction (CodeAction {
      title = "Run in parallel with `par` (may run faster for large inputs)".to_string (),
      kind = Some CodeActionKind::REFACTOR_REWRITE,
      diagnostics = None,
      edit = Some (WorkspaceEdit {
        changes = Some changes,
        document_changes = None,
        change_annotations = None,
      }),
      command = None,
      is_preferred = None,
      disabled = None,
      r#data = None,
    }))
  out
```
