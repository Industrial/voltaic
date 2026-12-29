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
member_call : usize -> &Ty -> &Ty -> &[Ty] -> &crate::declarations::Declarations -> &Substitution -> usize -> Option<(Substitution, Option<Ty>)> ! none + mut ? + mut at1 + mut rest + diverge @ at shared, scheme shared, receiver shared, args shared, known shared, subst shared, depth shared
unquantified : &Ty -> bool @ t shared
copied : &Ty -> usize -> usize -> Ty ! diverge @ t shared, at owned, depth owned
unprojected : &Ty -> usize -> usize -> &mut u32 -> Ty ! mut ? + diverge @ t shared, at owned, depth owned, opened shared
numbered : usize -> usize -> u32 -> Variable @ at shared, depth shared, index shared
letter_of : &str -> Option<u32> ! none @ name shared
peeled : &Ty -> usize -> Option<(Ty, Vec<Ty>, Ty)> ! none + mut rest + diverge @ t shared, count shared
stripped : &Ty -> Ty ! diverge @ t shared
projected : &Ty -> usize -> &crate::declarations::Declarations -> &Substitution -> &Substitution -> usize -> Option<Ty> ! none + mut ? + mut at1 + mut rest + diverge @ t shared, at shared, known shared, subst shared, local shared, depth shared
item_of : &Ty -> usize -> &crate::declarations::Declarations -> &Substitution -> usize -> Option<Ty> ! none + mut ? + mut at1 + mut rest + diverge @ t shared, at shared, known shared, subst shared, depth shared
into_iter_of : &Ty -> &crate::declarations::Declarations -> Option<Ty> ! none @ t shared, known shared
pointee : &Ty -> Option<Ty> ! none @ t shared
payload : &Ty -> Option<Ty> ! none @ t shared
PROJECTION : &str
POINTEE : &str
INTO_ITER : &str
SCHEME_BASE : u32
Scheme.quantified field
Scheme.body field
Scheme.is_polymorphic method
Scheme.arity method
Scheme.monomorphic method
