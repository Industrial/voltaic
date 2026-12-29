# The debug adapter proxy

`voltaic dap` sits between an editor and a debug adapter such as `lldb-dap`. Both
speak the Debug Adapter Protocol about the generated Rust; this crate rewrites the
messages in both directions so the editor sees Voltaic files, lines and locals.

Four modules do it, and each depends only on the ones above it in this list:

- [`wire`](wire.vlt.md) reads and writes one framed message;
- [`maps`](maps.vlt.md) finds the source map of a file and answers line questions from it;
- [`proxy`](proxy.vlt.md) holds the session's state and translates one message at a time;
- [`serve`](serve.vlt.md) starts the adapter and moves messages between the three parties.

Why the proxy has this shape, and what it deliberately leaves to the adapter, is
[doc 127 §3](<../../../docs/127 - 129 - Source Debugging.md#3-shape>) and
[§5](<../../../docs/127 - 129 - Source Debugging.md#5-the-crate>).

```voltaic
@!voltaic::propagate

module maps
module proxy
module serve
module wire

pub import maps.{Mapped, Maps}
pub import proxy.{Outgoing, Proxy, refusal}
pub import serve.{dap_command, serve_with}
pub import wire.{read_message, write_message}
```
