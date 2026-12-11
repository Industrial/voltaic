# voltaic 2 signature sidecar — generated, do not edit
is_empty : Row -> bool @ self shared
len : Row -> usize @ self shared
holds : &Effect -> Row -> bool @ effect owned, self shared
effects : Row -> Vec<&Effect> @ self shared
variables : Row -> Vec<&EffectVariable> @ self shared
labels : Row -> Vec<String> @ self shared
is_subrow_of : &Row -> Row -> bool @ other shared, self shared
instantiated : &str -> &[Row] -> Row -> Row ! mut found @ owner shared, arguments shared, self shared
fallible : Row -> Vec<&Effect> @ self shared
empty : Row
single : Effect -> Row @ effect shared
variable : EffectVariable -> Row @ held shared
from_effects : Vec<Effect> -> Row @ every shared
join : &Row -> Row -> Row @ other shared, self shared
without : &Effect -> Row -> Row @ effect shared, self shared
discharge_fallible : Row -> Row @ self shared
fmt : Row -> &mut Formatter<'_> -> Result @ self shared, f shared
Row.effects field
Row.variables field
Row.is_empty method
Row.len method
Row.holds method
Row.effects method
Row.variables method
Row.labels method
Row.is_subrow_of method
Row.instantiated method
Row.fallible method
Row.empty method
Row.single method
Row.variable method
Row.from_effects method
Row.join method
Row.without method
Row.discharge_fallible method
Row.fmt method
