# voltaic interface 1.0 — generated, do not edit
edition 4.0
throughput : &str -> u32 -> Option<(Duration, Duration)> ! none + io @ source shared, runs shared
transpile : &str -> Option<String> ! none @ source shared
hash vh1:2d79951719d166d608d60ea10b6d8b1f26e8f51560bb6928c5f166003803fa0d throughput
hash vh1:584f78a53b8fe5a35d6a16470bb66a0a06856f0e26d5bf57b2fb26b1fbb08fce transpile
