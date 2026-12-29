# voltaic interface 1.0 — generated, do not edit
edition 4.0
withdraw : u64 -> u64 -> u64 @ balance shared, amount shared
get : &[i64] -> usize -> i64 @ xs shared, i shared
withdraw requires amount <= balance
withdraw ensures result <= balance
get requires i < len xs
get requires i >= 0
hash vh1:b01e275f00c265a1cd62b896683a89d1e2230bf02c3ff2d82c23c55fdef54b1b withdraw
hash vh1:2e647cae86411f5ead4733a150eadfa0d8edb673ff2638941ee7adced881148b get
