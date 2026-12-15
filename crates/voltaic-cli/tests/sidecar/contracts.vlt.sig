# voltaic 2 signature sidecar — generated, do not edit
withdraw : u64 -> u64 -> u64 @ balance shared, amount shared
get : &[i64] -> usize -> i64 @ xs shared, i shared
withdraw requires amount <= balance
withdraw ensures result <= balance
get requires i < len xs
get requires i >= 0
