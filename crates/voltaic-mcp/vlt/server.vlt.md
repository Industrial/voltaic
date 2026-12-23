# The tools as a protocol server

`Server` is the MCP handler. It holds no state: each tool reads the files it is asked
about and answers. The work is in [`tools`](tools.vlt.md); this module gives each
function a name, a description an agent reads, and a place to run.

```voltaic
@!voltaic::propagate

import rmcp::handler::server::wrapper::Parameters
import rmcp::model::{CallToolResult, Implementation, ServerCapabilities, ServerConfig}
import rmcp::{ErrorData, ServerHandler, tool, tool_handler, tool_router}
import serde::Serialize
```

`Server`'s members are the six tools. Five of them take the request out of its
`Parameters` wrapper and run the matching function of `tools` on a blocking thread,
because those functions read files and may run rustc or the `voltaic` binary;
`voltaic_reference` only looks a section up and runs in place. Each passes the
outcome to `server_content`. The `@tool` description on a member is what the client
is shown, and it names the fields of the response.

```voltaic
@derive Clone Copy Default
pub data Server = Server

@tool_router
instance Server
  @must_use
  pub new : Self
  new = Server

  @tool(description = "Check a .vlt file: transpile it, compile the generated Rust with rustc, and return rustc's diagnostics reported against the .vlt. Returns {{ok, diagnostics}}.")
  voltaic_check : async &Self -> Parameters CheckRequest -> Result CallToolResult ErrorData
  voltaic_check it params =
    request = params.0
    joined <- tokio::task::spawn_blocking $ move \-> crate::tools::check $ &request
    outcome = joined.map_err (\e -> ErrorData::internal_error (e.to_string ()) None)
    ~server_content outcome

  @tool(description = "Transpile a .vlt file to .vrs beside it, with its .vrs.map source-map sidecar. Returns {{ok, output, map, diagnostics}}.")
  voltaic_build : async &Self -> Parameters BuildRequest -> Result CallToolResult ErrorData
  voltaic_build it params =
    request = params.0
    joined <- tokio::task::spawn_blocking $ move \-> crate::tools::build $ &request
    outcome = joined.map_err (\e -> ErrorData::internal_error (e.to_string ()) None)
    ~server_content outcome

  @tool(description = "Return the canonical formatting of a .vlt file. Reads only — the file is never written. Returns {{ok, formatted, changed, diagnostics}}.")
  voltaic_fmt : async &Self -> Parameters FormatRequest -> Result CallToolResult ErrorData
  voltaic_fmt it params =
    request = params.0
    joined <- tokio::task::spawn_blocking $ move \-> crate::tools::format $ &request
    outcome = joined.map_err (\e -> ErrorData::internal_error (e.to_string ()) None)
    ~server_content outcome

  @tool(description = "Which .vlt line is this .vrs line? Resolves a position in generated Rust back to the source, from the .vrs.map sidecar. Returns {{source, line, column}} or {{reason}} when the line is synthetic or out of range.")
  voltaic_source_map : async &Self -> Parameters SourceMapRequest -> Result CallToolResult ErrorData
  voltaic_source_map it params =
    request = params.0
    joined <- tokio::task::spawn_blocking $ move \-> crate::tools::source_map $ &request
    outcome = joined.map_err (\e -> ErrorData::internal_error (e.to_string ()) None)
    ~server_content outcome

  @tool(description = "A function's skeleton: its binds, calls, branches, loops and closures, each with its .vlt span, after specialisation. `path` is a .vlt file or a directory searched for them; `name` is a function, `Type::method`, or the template a copy came from, and leaving it out returns every function. A call names its `callee` (a resolved path, or null when it goes through a value) and `via`. Returns {{skeleton, functions}}, the schema of `voltaic explain --json` (docs/book: The program skeleton).")
  voltaic_skeleton : async &Self -> Parameters SkeletonRequest -> Result CallToolResult ErrorData
  voltaic_skeleton it params =
    request = params.0
    joined <- tokio::task::spawn_blocking $ move \-> crate::tools::skeleton $ &request
    outcome = joined.map_err (\e -> ErrorData::internal_error (e.to_string ()) None)
    ~server_content outcome

  @tool(description = "Learn Voltaic: the language reference, generated from docs/GRAMMAR.md, served in sections that each fit one response. Call it with no arguments first for the index, which lists every section and the constructs it covers; then pass `section` (for example `expressions` or `diagnostic-codes`) for that section's working constructs, the ones a program cannot write, and one example program per construct. Returns {{section, reference}}, Markdown.")
  voltaic_reference : &Self -> Parameters ReferenceRequest -> Result CallToolResult ErrorData
  voltaic_reference it params =
    outcome = ~crate::tools::reference $ &params.0
    ~server_content outcome
```

`get_info` is what the server says about itself when a session opens: that it offers
tools, its name and version, and the instructions that tell an agent how Voltaic's
diagnostics are positioned and where to start reading.

```voltaic
@tool_handler
instance ServerHandler Server
  get_info : &Self -> ServerConfig
  get_info it =
    mut config = ServerConfig::default ()
    config.capabilities := (ServerCapabilities::builder ()).enable_tools ().build ()
    version = env! \-> "CARGO_PKG_VERSION"
    config.server_info := Implementation::new "voltaic-mcp" version
    config.instructions := Some $ "Voltaic transpiles .vlt to .vrs containing ordinary Rust. Diagnostics are reported against the .vlt you wrote, with 1-based line and column in characters. rustc is the authority on types and borrows — Voltaic infers them and writes them down, and has no borrow checker of its own.".to_string ()
    config
```

`server_content` turns a tool's outcome into a protocol result. An `Err` from the
function becomes an internal error with its message, and an `Ok` is serialised as the
structured content of a successful call. The two failures are kept apart: a file that
does not compile is a successful call whose response says `ok: false`, and an error
is the tool being unable to answer at all
([doc 44 §10.5](<../../../docs/44 - 50 - MCP Server.md#105-the-two-kinds-of-failure-are-the-rows-load-bearing-distinction>)).

```voltaic
pub(crate) server_content : Serialize t => Result t String -> Result CallToolResult ErrorData
server_content outcome =
  value   = outcome.map_err (\message -> ErrorData::internal_error message None)
  encoded = ~(serde_json::to_value $ &value).map_err (\e -> ErrorData::internal_error (format! \-> "cannot serialise the result: {e}") None)
  Ok $ CallToolResult::structured encoded?
```
