# The server's entry point

`voltaic-mcp` speaks the protocol on standard input and output. `main` prints the
version and returns when it is given `--version` or `-V`. Otherwise it starts a
[`Server`](server.vlt.md) on the stdio transport and waits until the client closes
the session. A failure to start is written to standard error before it is returned.

```voltaic
@!voltaic::propagate

import rmcp.ServiceExt

@tokio::main
@async
main : Result () (Box (dyn std.error.Error))
main =
  wants_version = (std.env.args ().skip 1).any (arg -> arg == "--version" or arg == "-V")
  | wants_version =
    version = env "CARGO_PKG_VERSION"
    print "voltaic-mcp {version}"
    return Ok ()

  started <- voltaic_mcp.Server.new!.serve (rmcp.transport.stdio ())
  service = (started.inspect_err (e -> eprintln "voltaic-mcp: cannot start: {e}"))?
  closed <- service.waiting!
  closed?
  Ok ()
```
