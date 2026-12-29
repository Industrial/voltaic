# voltaic 2 signature sidecar — generated, do not edit
clamp : u64 -> u64 -> u64 @ n owned, limit owned
clamp ensures result <= n
clamp ensures result <= limit
