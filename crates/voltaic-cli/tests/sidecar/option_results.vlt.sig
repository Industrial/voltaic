# voltaic 2 signature sidecar — generated, do not edit
wrap : ?1 -> Option<?1> @ x owned
keep : u32 -> Option<u32> ! none @ x owned
nothing : ?9 -> Option<?11> @ x shared
double : u32 -> u32 @ x shared
boxed : u32 -> Boxed<u32> @ x owned
listed : u32 -> Vec<u32> @ x owned
made : u32 -> Vec<u32> @ x shared
both : u32 -> Option<Boxed<Vec<u32>>> @ x owned
Boxed.0 field
