# voltaic interface 1.0 — generated, do not edit
edition 4.0
join : Row -> &Row -> Row @ it shared, other shared
without : Row -> &Effect -> Row @ it shared, effect shared
discharge_fallible : Row -> Row @ it shared
is_empty : Row -> bool @ it shared
len : Row -> usize @ it shared
holds : Row -> &Effect -> bool @ it shared, effect owned
effects : Row -> Vec<&Effect> @ it shared
variables : Row -> Vec<&EffectVariable> @ it shared
labels : Row -> Vec<String> @ it shared
is_subrow_of : Row -> &Row -> bool @ it shared, other shared
instantiated : Row -> &str -> &[Row] -> Row ! mut found @ it shared, owner shared, arguments shared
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
instance Display Row
hash vh1:0970804476d137d403991bf8049b0053201cdb840236463c8ae75a448166ab49 Row
hash vh1:e6785460434da35742be2628ac5b65f215978117f758a4162f4dc9b9cf53efaa Row::join
hash vh1:cb9202b1116750dd38dbc3c228c24ae5ca5ff153a6cb39fa4fd82d62e78b704a Row::without
hash vh1:4739fad8b2401ed1b3d7812385cfcf7086d59ba02f8dc530068857c5cddf453d Row::discharge_fallible
hash vh1:e52c460da420eb917acce240f9c1d11bdd27d4f2e4de1b3ef8d50d7071db9992 Row::is_empty
hash vh1:301cff131b9de36701719d48e43210604388e2f266f66c0a3740708691f5dbeb Row::len
hash vh1:e1d7a1335fd0b95582a6434bf948b1eceb49b545707e490c3aeb24eefe488337 Row::holds
hash vh1:45d75138ce794f43208f897ed81685731368171c6ac9c62983cee0a16c2caebd Row::effects
hash vh1:a1681e0215c667e2d6557d04b12375a15b0ebada07c5447d0a70ae25c17f8619 Row::variables
hash vh1:1cbb3c3619639a22179b9fb9201cffadc1a1549b153b267670956783cd9084fd Row::labels
hash vh1:b0f2bee18f9f9378c083382f7c83f45193c805da242b2c24d3ff0c63478c619f Row::is_subrow_of
hash vh1:485fca34bd263480fbc84dad5ad66a64b166bddcfe7f9288eff6c6eb9616c809 Row::instantiated
hash vh1:f8d2970f58b14f150e46f6c77fb57d124c3bd80add846f71a6ff9371fc80e5ac Row::fallible
hash vh1:535237fbf9858536c39486e7b9010335ad3f0c0fb512c83a0a48bed37ee275c8 Row::empty
hash vh1:788b8cc4eb51f42cb9664f823e888b8b37028fc1961066db05aa4357ce55633c Row::single
hash vh1:d954eef78cc6a239827ca352fa50e8e7145dfe5fe2610d93e00f20728f1394d7 Row::variable
hash vh1:4fec1908d9256b04a9ec29e0b9b08cb3d9a14967f3c3703b13df3fbc95f6f355 Row::from_effects
