# The Rust emitter

`voltaic-emit` writes the Rust a program means. It walks the syntax tree once and writes
ordinary Rust text into a [`Sink`](sink.vlt.md), which also records, for every line it
writes, the line of the `.vlt` it came from, so the result is a `.vrs` and its source map.
[`emit`](emit.vlt.md) and [`expr`](expr.vlt.md) hold the entry points;
[`item`](item.vlt.md) writes declarations and functions, [`datatype`](datatype.vlt.md)
`data`, classes and instances, [`control`](control.vlt.md) statements and control flow,
[`binding`](binding.vlt.md) bindings and `do`, and [`pattern`](pattern.vlt.md) patterns.
[`int_range`](int_range.vlt.md), [`typestate`](typestate.vlt.md),
[`unit`](unit.vlt.md) and [`via`](via.vlt.md) write the code a ranged integer, a
state-indexed type, a unit of measure and a `via` derive expand to, and
[`method`](method.vlt.md) knows which names are methods. The output is deterministic and
names nothing outside `core`, `alloc` and `std` beyond what the program itself imports
([doc 09](<../../../docs/09 - 04 - Emitter Determinism.md>)).

```voltaic
@!voltaic::propagate

module binding
module control
module datatype
module emit
module expr
module int_range
module item
module method
module pattern
module sink
module typestate
module unit
module via

pub import binding::sequenced
pub import datatype::is_copy
pub import emit::emit
pub import expr.{emit_expr, emit_with_map}
pub import item.{async_param_type, curried_arrow, voltaic_arrow}
pub import method.{MethodScope, MethodTable, STD_METHODS}
```
