# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
statements : u32 -> u32 ! async + mut counter @ n shared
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
instance Container Square
instance Scale<f64> Meters
instance Show Holder<T>
instance Describe T
instance std::fmt::Display Square
instance Display Wrapper
Container.SIDES requires
Container.first requires &self -> Self::Item
Container.describe requires &self -> &'static str
Tally.tally requires &mut self -> u32 -> ()
Scale.scale requires &self -> t -> Self
hash vh1:91ed4cb9f38276232bcea64f84b360a99b00696d1458d2027e1cb331b1206d5f public
hash vh1:2aca84b5609f799cebc52abac27cedf01c55671877f644871a6aa8fcdb4b0c44 in_crate
hash vh1:6b5854203c73df775e6d9219a7b2c55c7fd61880a36ebd6279973fa0617a01a8 to_parent
hash vh1:3aa1bc9e58e8b9b5c3ac5e10aea0dbf2dd3a11bb63bb3877a0c8d8dc4ccd1a78 to_path
hash vh1:bc0c4bccca8cb657c745fda0400b3ac3230755297685fb42693f4bd6f27be6dc Qid
hash vh1:d4c0e457ed5ad622b32fd0d7d1781b2a33239e6c6281a734fe3f88d5636e9268 Depth
hash vh1:45b1adaff90b0b44a7f915dd2b786322c201954a13f88fb54ac44fed83ad0d32 ORIGIN
hash vh1:52d37c8bec5703a6d5552fa53c3afbd2fcd75b510a44618ff207dd3bbe706790 Square::CORNERS
hash vh1:b4dae939724634f470c18bb5810c81377d4b66fac64b8ff4fd1d4de39d99a3e4 perimeter
