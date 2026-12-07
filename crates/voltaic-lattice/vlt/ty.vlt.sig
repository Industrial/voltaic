# voltaic 2 signature sidecar — generated, do not edit
hole : Variable -> Ty @ v owned
drawn : Ty -> Option<Ty> ! none @ self shared
named : &str -> Ty @ name shared
applied : &str -> Vec<Ty> -> Ty @ name shared, args owned
apply : Variable -> Vec<Ty> -> Ty @ head owned, args owned
arrow : Ty -> Ty -> Ty @ from shared, to shared
tuple : Vec<Ty> -> Ty @ items owned
unit : Ty
is_arrow : Ty -> bool @ self shared
is_resolved : Ty -> bool @ self shared
holes : Ty -> Vec<Variable> @ self shared
collect_holes : &mut Vec<Variable> -> Ty -> () @ out shared, self shared
congruent : &Ty -> &Ty -> bool @ left shared, right shared
same_name : &str -> &str -> bool @ left shared, right shared
fmt : Ty -> &mut Formatter<'_> -> Result @ self shared, f shared
ARROW : &str
TUPLE : &str
DRAWN : &[&str]
Ty.0 field
Ty.name field
Ty.args field
Ty.head field
Ty.hole method
Ty.drawn method
Ty.named method
Ty.applied method
Ty.apply method
Ty.arrow method
Ty.tuple method
Ty.unit method
Ty.is_arrow method
Ty.is_resolved method
Ty.holes method
Ty.collect_holes method
Ty.fmt method
