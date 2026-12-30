# voltaic interface 1.0 — generated, do not edit
edition 4.0
factor : ?0 -> u32 @ it shared
factor : Double -> u32 @ it shared
scaled : u32 -> u32 needs Scale @ n shared
doubled : u32 -> u32 @ n owned
Double.factor method
instance Scale Double
Scale.factor requires &self -> u32
hash vh1:6f8ec0826963f36fd520a52aa938f33ab68397bb4cc5a10e1d54c45fae3456df doubled
