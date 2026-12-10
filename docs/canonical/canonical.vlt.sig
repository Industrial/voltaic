# voltaic 2 signature sidecar — generated, do not edit
add : u32 -> u32 -> u32 @ a shared, b shared
twice : (u32 -> u32 ! e) -> u32 -> u32 ! e @ f shared, x owned
describe : A -> String @ x shared
sign : i32 -> i32 @ n shared
area : &Point -> i32 @ p shared
clamp : i32 -> i32 @ n shared
label : Event -> &str @ __vlt_a0 shared
corner : &Point -> i32 @ __vlt_a0 shared
perimeter : ?42 -> f64 @ self shared
describe : ?44 -> &str @ self shared
first : ?46 -> Self::Item @ self shared
perimeter : Square -> f64 @ self shared
first : Square -> Self::Item @ self shared
shout : String -> String @ s shared
nested : Vec<u32> -> usize @ xs shared
total : Vec<u32> -> u32 @ xs shared
pipeline : Vec<u32> -> Vec<u32> @ xs shared
evens : Vec<u32> -> Vec<u32> @ xs shared
spread : usize -> Vec<usize> @ n shared
inclusive : usize -> Vec<usize> @ n shared
origin : Point
moved : Point -> Point @ p shared
parse : &str -> u32 @ s shared
lookup : HashMap<String, u32> -> u32 @ m shared
main : () ! io
align_name : u8 -> &str @ other_numbers shared
align_run : i32
Point.x field
Point.y field
Meters.0 field
Celsius.0 field
Event.code field
Event.shift field
Bits.whole field
Bits.half field
Square.side field
Square.perimeter method
Square.first method
AlignedReading.id field
AlignedReading.label field
AlignedReading.mut_flag field
Shape.SIDES requires
Shape.perimeter requires &self -> f64
Shape.describe requires &self -> &'static str
Container.first requires &self -> Self::Item
