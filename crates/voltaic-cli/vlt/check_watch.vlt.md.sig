# voltaic interface 1.0 — generated, do not edit
edition 4.0
check_watch : &Path -> bool -> voltaic_driver::Skip -> Result<(), String> ! fail String + io + mut cycle + mut dirty + mut it + diverge @ input shared, plain shared, skip shared
debounce_ms : u64 ! io
cancel : Cycle -> () ! mut it + diverge @ it unique
advance : Cycle -> Duration -> bool -> voltaic_driver::Skip -> () ! io + mut it @ it unique, debounce shared, plain shared, skip shared
begin : &Path -> bool -> Cycle ! io @ input shared, plain shared
DEBOUNCE_MS : u64
DEBOUNCE_VARIABLE : &str
Cycle.path field
Cycle.saved field
Cycle.lattice field
Cycle.pending field
Cycle.running field
Cycle.cancel method
Cycle.advance method
Cycle.begin method
hash vh1:e338d135d5c06b39125e6633bb0d80bd72fd7c3ae67bc7f3c6df7311c8b7bbca DEBOUNCE_MS
hash vh1:16b30d1eaabb1b598fdce6e7716acc7dc79ba672c213d2d51127c5c43796cb7a DEBOUNCE_VARIABLE
hash vh1:73fd5fb171ee13c608be30aeec8459679b562d0b18d6c0ebc11ec43946166e97 check_watch
hash vh1:ddaa2425f62a3abb387f9784fa9ca0f9a0a86166fa4f70fa310bd0f6caf8bc0c debounce_ms
