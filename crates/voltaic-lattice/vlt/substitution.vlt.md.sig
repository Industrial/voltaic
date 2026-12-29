# voltaic interface 1.0 — generated, do not edit
edition 4.0
get : Substitution -> &Variable -> Option<&Ty> ! none @ it shared, v shared
bind : Substitution -> Variable -> Ty -> () @ it unique, v shared, t shared
resolve : Substitution -> &Ty -> Ty ! diverge @ it shared, t shared
len : Substitution -> usize @ it shared
is_empty : Substitution -> bool @ it shared
bound_variables : Substitution -> Vec<Variable> @ it shared
new : Substitution
flatten : Variable -> Vec<Ty> -> &Substitution -> Ty ! diverge @ head owned, applied owned, subst owned
Substitution.bound field
Substitution.get method
Substitution.bind method
Substitution.resolve method
Substitution.len method
Substitution.is_empty method
Substitution.bound_variables method
Substitution.new method
hash vh1:6bed9b7693107962ec34cab84aad9ae52cb2f67adfb2e165b6110df9fdb20259 Substitution
hash vh1:b0500f9153219b1d0bf444c02d84388ed0622e9922749023197a85a316421224 Substitution::get
hash vh1:a2fac8847bdc2b843c90811217d0152d6dabd5c68923c28d669b7c998ca51425 Substitution::bind
hash vh1:c3337442790f9e3c710f72e3f4e01a1fbb2c3a4e21aa6ca8b386d152a94a25ae Substitution::resolve
hash vh1:f2f86132402519a7d846e897e37e8e27ed6334cad1072d2d546ecdac5109b36f Substitution::len
hash vh1:4201226b11e6b0c8f13a968861d741f3227842ec74df526e6c864932bfcc2cbf Substitution::is_empty
hash vh1:3fb98bf3d2c9701f0a574fca9a3d30779ec95957a5f35c2d8f9c4b987fa6fa6b Substitution::bound_variables
hash vh1:a5762bc912dfa0a230fb73ea25a3ad5b13b97ce3874d3c729ba222449ebd3d2c Substitution::new
