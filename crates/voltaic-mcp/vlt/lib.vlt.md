# The MCP server

`voltaic-mcp` offers the compiler to an agent over the Model Context Protocol: checking
a file, building it, formatting it, resolving a line of generated Rust back to its
source, reading a function's skeleton, and reading the language reference.

- [`tools`](tools.vlt.md) is what each tool does, as plain functions from a request to
  a response, with no protocol in them;
- [`server`](server.vlt.md) is the protocol: it registers the tools and runs each
  function off the async runtime;
- [`diagnostic`](diagnostic.vlt.md) is the shape a diagnostic has in a response.

The binary is [`main`](main.vlt.md). The design is
[doc 44](<../../../docs/44 - 50 - MCP Server.md>).

```voltaic
@!voltaic::propagate

module diagnostic
module server
module tools

pub import diagnostic.Diagnostic
pub import server.Server
pub import tools.{BuildRequest, BuildResponse, CheckRequest, CheckResponse, FormatRequest, FormatResponse, ReferenceRequest, ReferenceResponse, SECTIONS, SkeletonRequest, SkeletonResponse, SourceMapRequest, SourceMapResponse, build, check, format, reference, skeleton, source_map, voltaic_binary}
```
