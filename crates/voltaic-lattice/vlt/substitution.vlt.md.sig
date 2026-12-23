# voltaic 2 signature sidecar — generated, do not edit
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
