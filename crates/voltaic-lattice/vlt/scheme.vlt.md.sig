# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:9504a4c58519be4987e4ad89fe1e84af3e21088e2bcba0ca5161419c2c133fc6 Scheme
hash vh1:ca355d6141475f0e46e78938f6a803be35eea25f23529b974090f5b0ff95a979 Scheme::is_polymorphic
hash vh1:efa597ac480e5f7749c3c6179e50b3d9023bec81c1320d836ed9e4ef461e7209 Scheme::arity
hash vh1:f3ad0628d8abc729f51bf81fdd056c809d8655ddc10a2587f188444bddbeb6d2 Scheme::monomorphic
hash vh1:d6934414cd8e3a8426cb2eb519079aa5f3d872b2e39e7eafa82415a0d7f0f675 generalise
hash vh1:6b9ef9e19de2db279da4ef5f575baad9422a8f26973a3cb7c5550d12b33342f0 instantiate
hash vh1:2475481a75b6100fc70a217aeb0c5cd5ecfdc67eaa1cdf0cbaa3e244e9c59748 instantiate_with
hash vh1:b0a6d1a42d65504f68dbefbe4138d5c18011ec79d94aba5884475d7e3281612f reads_records
hash vh1:24293628bbd6562aceafc7f3bd1b6ed3513986cdc23db8399ad4ea75d4f2065a generic_functions
hash vh1:7df9eee3868ed9338d1f43f426ceaa32c59984b2b64472b78f5c0f434cac2b09 Generic
hash vh1:ba5b7600114ebf5d17336046b75ec8acc206a4e7db85d444353b7569d5a177eb generic_schemes
hash vh1:874852c57f1845fabc3109f4918af8cacc0e68c607c61c5b639a893aabd798f3 external_schemes
hash vh1:34a600a6831478d0f5702af73609a879198c948ab31f869fb941abc9e711c24b quantified
hash vh1:8b549d4c1bab61a4ce625269dc7d666bb7b36de62e1654e7fb7ed3acb5692511 wrapped
hash vh1:20d36c37569c2f40577445eefa752c6a0a4864e4e516c08aa225a565e4657b43 applies_hole
hash vh1:86d5788c0de6fb9571620a2cb77b6b5c6b034d860b92727fbd04820b40b8ae09 PROJECTION
hash vh1:4ea98043082fdfe61dd5bf873fb3095b32e1b8709020c7918af22d635f25ec3d POINTEE
hash vh1:eea0dc2360fae16704c7f5b28ca2db23fae4aa0ff0fd39a5788df7d75f57c2fe INTO_ITER
hash vh1:ec5f39fe8c44174f5387369fb24a032d05943c5f125c7193a6fe804195e04ba0 SCHEME_BASE
hash vh1:43b20b16b09dae813695cf1a2ad1fc1cdae653d8821d54cb6069772ae0200977 Answered
hash vh1:f88830c825ab9d5d610c0b01e55582f97b3c2f0b91e00aed4fc367aea1a3e968 member_call
hash vh1:7864cb5138b6760ee87bd7a183117f990ef4b91904349f10363ac0d98807514c unquantified
