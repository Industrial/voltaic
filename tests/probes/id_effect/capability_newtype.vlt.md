# An `Arc<dyn Trait>` capability newtype

An `Arc<dyn Trait>` capability newtype, checked under rustc.

```voltaic
-- leaf: v9
-- gap: G7
import std.sync.Arc

pub class Clock
  now : &Self -> u64

@repr transparent
pub data ClockCap (Arc<dyn Clock + Send + Sync>)

pub read_clock : &ClockCap -> u64
read_clock cap = cap.0.now!
```
