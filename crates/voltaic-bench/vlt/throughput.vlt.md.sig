# voltaic interface 1.0 — generated, do not edit
edition 4.0
throughput : &str -> u32 -> Option<(Duration, Duration)> ! none + io @ source shared, runs shared
transpile : &str -> Option<String> ! none @ source shared
hash vh1:20b44ad9d3fd84adaca3a53e0d5efbfc06caeec85e1d7d9dd133f95240d71a3c throughput
hash vh1:57e9055c21383b94d691741dffc5c9bfe41388f261f5e175453e51cd4fb6f40a transpile
