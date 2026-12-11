# voltaic 2 signature sidecar — generated, do not edit
join : &Row -> Row -> Row @ other shared, it shared
without : &Effect -> Row -> Row @ effect shared, it shared
discharge_fallible : Row -> Row @ it shared
is_empty : Row -> bool @ it shared
len : Row -> usize @ it shared
holds : &Effect -> Row -> bool @ effect owned, it shared
effects : Row -> Vec<&Effect> @ it shared
variables : Row -> Vec<&EffectVariable> @ it shared
labels : Row -> Vec<String> @ it shared
is_subrow_of : &Row -> Row -> bool @ other shared, it shared
instantiated : &str -> &[Row] -> Row -> Row ! mut found @ owner shared, arguments shared, it shared
fallible : Row -> Vec<&Effect> @ it shared
empty : Row
single : Effect -> Row @ effect shared
variable : EffectVariable -> Row @ held shared
from_effects : Vec<Effect> -> Row @ every shared
fmt : Row -> &mut Formatter<'_> -> Result @ it shared, f shared
Row.effects field
Row.variables field
Row.join method
Row.without method
Row.discharge_fallible method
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
Row.fmt method
