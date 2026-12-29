# voltaic interface 1.0 — generated, do not edit
edition 4.0
clamp : u64 -> u64 -> u64 @ n owned, limit owned
clamp ensures result <= n
clamp ensures result <= limit
hash vh1:3ecb6dcbaf3587d9180b36ef4c948a9fb1606d7d910bf2d99da6c207983a6cac clamp
