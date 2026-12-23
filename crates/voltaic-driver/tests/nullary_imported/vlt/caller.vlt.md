# Callers of an imported nullary binding

`doubled` passes `modules` as a value and `called` applies it to `()`. `nullary_imported.rs` checks each is emitted as the sidecar says.

```voltaic
import crate::registry::{modules, twice}

pub doubled : u8
doubled = twice modules

pub called : u8
called = modules ()

pub sum : u8
sum = modules + 1
```
