# voltaic interface 1.0 — generated, do not edit
edition 4.0
check_watch : &Path -> bool -> voltaic_driver::Skip -> Result<(), String> ! fail String + io + mut cycle + mut dirty + mut it + diverge @ input shared, plain shared, skip shared
debounce_ms : u64 ! io
cancel : Cycle -> () ! mut it @ it unique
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
hash vh1:153d638953c6f61f783cc07d2a26ea49a82c4c19f0a5e0d05eaf3db7fedef04c DEBOUNCE_MS
hash vh1:89d35d07ad4b0a86134c4bed76417b2f4f36815f91615c9ec5c4c383415a331d DEBOUNCE_VARIABLE
hash vh1:e005c64320ac5cc43907273f9e9f106cb6740b7cca47dfa42d11579d2842db5a check_watch
hash vh1:09aca78516b975ed07bba14033a023ba0820de0188ef9a0d886ff79d4a6e04f5 debounce_ms
