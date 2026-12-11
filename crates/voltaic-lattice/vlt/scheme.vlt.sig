# voltaic 2 signature sidecar — generated, do not edit
is_polymorphic : Scheme -> bool @ it shared
arity : Scheme -> usize @ it shared
monomorphic : Ty -> Scheme @ body owned
generalise : &Ty -> &[Variable] -> Scheme @ t shared, bound_outside shared
instantiate : &Scheme -> &mut Store -> Ty @ scheme shared, store shared
instantiate_with : &Scheme -> &mut Store -> (Ty, Substitution) @ scheme shared, store shared
Scheme.quantified field
Scheme.body field
Scheme.is_polymorphic method
Scheme.arity method
Scheme.monomorphic method
