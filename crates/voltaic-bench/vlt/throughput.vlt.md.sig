# voltaic interface 1.0 — generated, do not edit
edition 4.0
throughput : &str -> u32 -> Option<(Duration, Duration)> ! none + io @ source shared, runs shared
transpile : &str -> Option<String> ! none @ source shared
hash vh1:5f966072eb046f8c4b2238ae548d5ebbc1e0b22ca30b718bd8f265a56e79103b throughput
hash vh1:78bb5a78448b398c52defe7f880170ae3c48396225d393b54f8d780c4f763bd4 transpile
