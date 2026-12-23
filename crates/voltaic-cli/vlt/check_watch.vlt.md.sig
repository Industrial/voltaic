# voltaic 2 signature sidecar — generated, do not edit
check_watch : &Path -> bool -> Result<(), String> ! fail String + io + mut cycle + mut dirty + mut it + diverge @ input shared, plain shared
debounce_ms : u64 ! io
cancel : Cycle -> () ! mut it + diverge @ it unique
advance : Cycle -> Duration -> bool -> () ! io + mut it @ it unique, debounce shared, plain shared
begin : &Path -> bool -> Cycle ! io @ input shared, plain shared
DEBOUNCE_MS : u64
DEBOUNCE_VARIABLE : &str
Cycle.saved field
Cycle.lattice field
Cycle.pending field
Cycle.running field
Cycle.cancel method
Cycle.advance method
Cycle.begin method
