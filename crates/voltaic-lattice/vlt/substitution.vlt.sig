# voltaic 2 signature sidecar — generated, do not edit
get : &Variable -> Substitution -> Option<&Ty> ! none @ v shared, self shared
bind : Variable -> Ty -> Substitution -> () @ v shared, t shared, self shared
resolve : &Ty -> Substitution -> Ty @ t shared, self owned
len : Substitution -> usize @ self shared
is_empty : Substitution -> bool @ self shared
bound_variables : Substitution -> Vec<Variable> @ self shared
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
