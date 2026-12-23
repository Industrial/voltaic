# The server binary

`main` answers `--version` (or `-V`) with the crate's version and exits. Otherwise it
opens a connection over standard input and output, sends the
[capabilities](capabilities.vlt.md) as the answer to `initialize`, checks that the
client's parameters parse as `InitializeParams`, and passes the raw parameters to
`serve_with`, which reads the client's options from them. When the session ends it
drops the connection and joins the threads that read and write the pipes.

```voltaic
@!voltaic::propagate

import lsp_server::Connection
import lsp_types::InitializeParams

main : Result () String
main =
  wants_version = ((std::env::args ()).skip 1).any (\arg -> arg == "--version" || arg == "-V")
  | wants_version =
    version = env! \-> "CARGO_PKG_VERSION"
    println! \-> "voltaic-lsp {version}"
    return Ok ()

  stdio = Connection::stdio ()
  connection = stdio.0
  threads    = stdio.1

  advertised = (serde_json::to_value $ voltaic_lsp::capabilities ()).map_err (\e -> e.to_string ())
  params = (connection.initialize advertised).map_err (\e -> e.to_string ())
  _settings : InitializeParams = (serde_json::from_value $ params.clone ()).map_err (\e -> e.to_string ())

  (voltaic_lsp::serve_with (&connection) (&params))?
  drop connection
  ~threads.join ().map_err (\e -> e.to_string ())
```
