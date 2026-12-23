# voltaic 2 signature sidecar — generated, do not edit
is_polymorphic : Scheme -> bool @ it shared
arity : Scheme -> usize @ it shared
monomorphic : Ty -> Scheme @ body owned
generalise : &Ty -> &[Variable] -> Scheme @ t shared, bound_outside shared
instantiate : &Scheme -> &mut Store -> Ty @ scheme shared, store shared
instantiate_with : &Scheme -> &mut Store -> (Ty, Substitution) @ scheme shared, store shared
reads_records : &Program -> bool @ program shared
bounds_a_record : &Item -> bool @ __vlt_a0 shared
generic_functions : &Program -> &[String] -> Vec<(String, Signature)> @ program shared, skipped shared
generic_schemes : &[(String, Signature)] -> &mut Store -> Vec<(String, Scheme, Vec<(String, Ty)>)> ! diverge @ generic shared, store shared
external_schemes : &[(String, Ty, Vec<String>)] -> &mut Store -> Vec<(String, Scheme, Vec<(String, Ty)>)> ! diverge @ imported shared, store shared
quantified : &Ty -> &[(String, Ty)] -> &mut Store -> Ty ! diverge @ t shared, variables shared, store shared
wrapped : &Ty -> &[(String, Ty)] -> &mut Store -> Ty ! diverge @ t owned, variables owned, store owned
applies_hole : &Ty -> bool ! diverge @ __vlt_a0 shared
mentions : &str -> &str -> bool @ text shared, word shared
separates : char -> bool @ c shared
Scheme.quantified field
Scheme.body field
Scheme.is_polymorphic method
Scheme.arity method
Scheme.monomorphic method
