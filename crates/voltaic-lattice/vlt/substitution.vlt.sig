# voltaic 2 signature sidecar — generated, do not edit
get : &Variable -> Substitution -> Option<&Ty> ! none @ v shared, it shared
bind : Variable -> Ty -> Substitution -> () @ v shared, t shared, it shared
resolve : &Ty -> Substitution -> Ty @ t shared, it owned
len : Substitution -> usize @ it shared
is_empty : Substitution -> bool @ it shared
bound_variables : Substitution -> Vec<Variable> @ it shared
new : Substitution
flatten : Variable -> Vec<Ty> -> &Substitution -> Ty @ head owned, applied owned, subst owned
Substitution.bound field
Substitution.get method
Substitution.bind method
Substitution.resolve method
Substitution.len method
Substitution.is_empty method
Substitution.bound_variables method
Substitution.new method
