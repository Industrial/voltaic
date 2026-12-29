# voltaic interface 1.0 — generated, do not edit
edition 4.0
wrap : ?1 -> Option<?1> @ x owned
keep : u32 -> Option<u32> ! none @ x owned
nothing : ?9 -> Option<?11> @ x shared
double : u32 -> u32 @ x shared
boxed : u32 -> Boxed<u32> @ x owned
listed : u32 -> Vec<u32> @ x owned
made : u32 -> Vec<u32> @ x shared
both : u32 -> Option<Boxed<Vec<u32>>> @ x owned
Boxed.0 field
hash vh1:d32868c923ed1a716fe5913a4bc8637f156b4f7c613d6748a2bd7f636e512ba6 keep
