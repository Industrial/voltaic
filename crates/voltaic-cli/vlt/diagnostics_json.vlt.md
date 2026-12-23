# JSON output

Every command that takes `--json` answers one JSON document: a `schema` number and a
`diagnostics` array, beside whatever fields the command adds. A diagnostic's fields are
those of `voltaic_diag::Wire`, so the CLI and the MCP server write the same entries. The
format is [`docs/JSON_OUTPUT.md`](<../../../docs/JSON_OUTPUT.md>).

```voltaic
import serde_json::{Map, Value}

pub(crate) const SCHEMA : u64 = voltaic_diag::WIRE_SCHEMA

pub(crate) put : &mut Map String Value -> &str -> Value -> ()
put map key value = map.insert (key.to_string ()) value
```

`diagnostic_json` and `wire_json` write one diagnostic. `document` is the document of a
list of diagnostics, and `document_with` adds one array of strings to it. `answer`
builds a document from entries already written and the command's own fields.

```voltaic
pub(crate) diagnostic_json : &voltaic_diag::Diagnostic -> Value
diagnostic_json found = wire_json $ &voltaic_diag::wire found

pub(crate) wire_json : &voltaic_diag::Wire -> Value
wire_json found =
  mut entry = Map::new ()
  put (&mut entry) "code" $ Value::String $ found.code.clone ()
  put (&mut entry) "severity" $ Value::String $ found.severity.clone ()
  put (&mut entry) "message" $ Value::String $ found.message.clone ()
  put (&mut entry) "path" $ Value::String $ found.path.clone ()
  put (&mut entry) "line" $ Value::from found.line
  put (&mut entry) "column" $ Value::from found.column
  put (&mut entry) "end_line" $ Value::from found.end_line
  put (&mut entry) "end_column" $ Value::from found.end_column
  put (&mut entry) "notes" $ Value::Array $ (found.notes.iter ().map (\n -> Value::String $ n.clone ())).collect ()
  | &found.help is Some help = put (&mut entry) "help" $ Value::String $ help.clone ()
  Value::Object entry

pub(crate) document : &[voltaic_diag::Diagnostic] -> Value
document found =
  mut root = Map::new ()
  put (&mut root) "schema" $ Value::from SCHEMA
  put (&mut root) "diagnostics" $ Value::Array $ (found.iter ().map diagnostic_json).collect ()
  Value::Object root

pub(crate) document_with : &[voltaic_diag::Diagnostic] -> &str -> Vec String -> Value
document_with found key extra =
  mut root = document found
  | root.as_object_mut () is Some map = put map key $ Value::Array $ (extra.into_iter ().map Value::String).collect ()
  root

pub(crate) answer : Vec Value -> Vec (&str, Value) -> Value
answer found extra =
  mut root = Map::new ()
  put (&mut root) "schema" $ Value::from SCHEMA
  put (&mut root) "diagnostics" $ Value::Array found
  mut it = extra.into_iter ()
  loop
    Some pair = it.next () else break
    put (&mut root) pair.0 pair.1
  Value::Object root
```

`located` writes a diagnostic at one position from its parts, `skipped` describes a
declaration a command passed over, and `output` names where a command's text went: the
file it was written to, or the text itself.

```voltaic
pub(crate) located : String -> &str -> String -> &str -> usize -> usize -> Value
located code severity message path line column = wire_json $ &voltaic_diag::Wire {
  code,
  severity = severity.to_string (),
  message,
  path = path.to_string (),
  line,
  column,
  end_line = line,
  end_column = column,
  notes = Vec::new (),
  help = None,
}

pub(crate) skipped : &str -> &str -> &str -> Value
skipped kind name reason =
  mut entry = Map::new ()
  put (&mut entry) "kind" $ Value::String $ kind.to_string ()
  put (&mut entry) "name" $ Value::String $ name.to_string ()
  put (&mut entry) "reason" $ Value::String $ reason.to_string ()
  Value::Object entry

pub(crate) output : &Option PathBuf -> &str -> (&'static str, Value)
output out text =
  | out is Some target = ("out", Value::String $ target.display ().to_string ())
  | out is None        = ("text", Value::String $ text.to_string ())
```

`show` prints a document. `refuse` and `warn` report diagnostics, as a document with
`--json` and rendered otherwise; `refuse` returns the rendered text for the caller's
error, and `warn` prints it.

```voltaic
pub(crate) show : &Value -> ()
show value = println! \-> "{(serde_json::to_string_pretty value).unwrap_or_default ()}"

pub(crate) refuse : &[voltaic_diag::Diagnostic] -> bool -> bool -> String
refuse found plain json =
  | json =
    show $ &document found
    return String::new ()
  voltaic_diag::render found plain

pub(crate) warn : &[voltaic_diag::Diagnostic] -> bool -> bool -> ()
warn found plain json =
  | json =
    show $ &document found
    return ()
  rendered = voltaic_diag::render found plain
  eprint! \-> "{rendered}"
  ()

test "an empty document still names its schema"
  empty : Vec voltaic_diag::Diagnostic = Vec::new ()
  assert_eq! \-> (document $ &empty).to_string () \-> "{{\"diagnostics\":[],\"schema\":1}}"
```
