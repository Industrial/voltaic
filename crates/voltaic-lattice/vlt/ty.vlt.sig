# voltaic 2 signature sidecar — generated, do not edit
drawn : Ty -> Option<Ty> ! none + diverge @ it shared
is_arrow : Ty -> bool @ it shared
is_resolved : Ty -> bool ! diverge @ it shared
spelled : Ty -> String ! diverge @ it shared
argument : Ty -> String ! diverge @ it shared
holes : Ty -> Vec<Variable> ! diverge @ it shared
collect_holes : Ty -> &mut Vec<Variable> -> () ! diverge @ it shared, out shared
hole : Variable -> Ty @ v owned
named : &str -> Ty @ name shared
applied : &str -> Vec<Ty> -> Ty @ name shared, args owned
apply : Variable -> Vec<Ty> -> Ty @ head owned, args owned
arrow : Ty -> Ty -> Ty @ from shared, to shared
tuple : Vec<Ty> -> Ty @ items owned
unit : Ty
congruent : &Ty -> &Ty -> bool ! diverge @ left shared, right shared
same_name : &str -> &str -> bool @ left shared, right shared
fmt : Ty -> &mut Formatter<'_> -> Result @ it shared, f shared
ARROW : &str
TUPLE : &str
DRAWN : &[&str]
Ty.0 field
Ty.name field
Ty.args field
Ty.head field
Ty.drawn method
Ty.is_arrow method
Ty.is_resolved method
Ty.spelled method
Ty.argument method
Ty.holes method
Ty.collect_holes method
Ty.hole method
Ty.named method
Ty.applied method
Ty.apply method
Ty.arrow method
Ty.tuple method
Ty.unit method
Ty.fmt method
