# voltaic 2 signature sidecar — generated, do not edit
public : u32 -> u32 @ n owned
in_crate : u32 -> u32 @ n owned
to_parent : u32 -> u32 @ n owned
to_path : u32 -> u32 @ n owned
add : u32 -> u32 -> u32 @ a shared, b shared
increment : u32 -> u32 @ n shared
double : i32 -> i32 ! async @ n shared
square : u32 -> u32 @ n shared
raw_double : u32 -> u32 @ n shared
pick : Option<T> -> Option<T> ! none @ o owned
largest : Option<T> -> T @ o shared
first_of : [u8; N] -> u8 @ xs shared
total : I -> u64 @ xs shared
fib : u64 -> u64 ! diverge @ n shared
sign : i32 -> i32 @ n shared
scaled : u32 -> u32 @ n shared
fast : u32 -> u32 @ x owned
first : ?77 -> Self::Item @ it shared
describe : ?79 -> &str @ it shared
tally : ?81 -> u32 -> () @ it unique, __vlt_a1 shared
scale : ?84 -> T -> Self @ it shared, __vlt_a1 shared
first : Square -> Self::Item @ it shared
perimeter : Square -> f64 @ it shared
scale : Meters -> T -> Meters @ it shared, k shared
show : Holder -> &str @ it shared
describe : T -> String @ it shared
fmt : Square -> &mut std::fmt::Formatter<'_> -> std::fmt::Result @ it shared, f shared
fmt : Wrapper -> &mut Formatter<'_> -> Result @ it shared, f owned
expressions : Vec<u32> -> u32 @ xs shared
binary : u32 -> u32 -> bool @ a shared, b shared
application : u32 -> u32 @ n shared
closures : u32 -> u32 @ n owned
pipelines : Vec<u32> -> usize @ xs shared
records : Point -> Point @ base owned
comprehension : Vec<u32> -> Vec<u32> @ xs shared
macros : u32 -> () ! io @ n shared
operators : Point -> Point @ p owned
blocks : u32 -> u32 ! async @ n owned
statements : u32 -> u32 ! async + mut _ + mut counter @ n shared
conditionals : Option<i32> -> &str @ o shared
guarded : Option<i32> -> i32 @ o shared
loops : Vec<i32> -> i32 ! mut sum + diverge @ xs shared
returning : Vec<u32> -> Option<u32> ! none @ xs shared
callbacks : u32 -> u32 @ n shared
describe : Option<u32> -> &str @ o shared
patterns : Shape -> u32 @ __vlt_a0 shared
documented : u32 -> u32 @ n owned
main : () ! io
box_area : &Point -> f64 @ p shared
clamp : i32 -> i32 @ n shared
geometry::area : f64 -> f64 @ r shared
ORIGIN : (i32, i32)
Point.x field
Point.y field
Account.id field
Account.balance field
Account.secret field
Shape.0 field
Shape.1 field
Shape.name field
Shape.side field
Cell.0 field
Handle.fd field
Meters.0 field
Qid.0 field
Bits.i field
Bits.f field
Square.first method
Square.perimeter method
Meters.scale method
T.describe method
Square.fmt method
Wrapper.fmt method
Container.SIDES requires
Container.first requires &self -> Self::Item
Container.describe requires &self -> &'static str
Tally.tally requires &mut self -> u32 -> ()
Scale.scale requires &self -> t -> Self
