# voltaic interface 1.0 — generated, do not edit
edition 4.0
clamp : u64 -> u64 -> u64 @ n owned, limit owned
clamp ensures result <= n
clamp ensures result <= limit
