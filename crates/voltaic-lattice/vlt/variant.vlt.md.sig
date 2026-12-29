# voltaic interface 1.0 — generated, do not edit
edition 4.0
instantiate : Variant -> &mut crate::store::Store -> (Ty, Vec<(String, Ty)>) @ it shared, store shared
variants_of : &Program -> Vec<Variant> @ program shared
constructor_schemes : &[Variant] -> &mut crate::store::Store -> Vec<crate::scheme::Generic> @ variants shared, store shared
variant_of : &[Variant] -> &str -> usize -> Option<Variant> ! none @ variants shared, path shared, count shared
record_of : &[Variant] -> &str -> Option<Variant> ! none @ variants shared, path shared
named_by : &[Variant] -> &str -> bool -> Option<Variant> ! none @ variants shared, path shared, record shared
declares_constructor : &Program -> &str -> bool @ program shared, name shared
Variant.name field
Variant.owner field
Variant.generics field
Variant.fields field
Variant.labels field
Variant.instantiate method
hash vh1:c3a693924c062aafd8dff18c9829e612b9b5302413e4c05088836fa3112954d0 Variant
hash vh1:d0dda1845042f862ea1e0025ae64e74dce25457beac1c820f5e18e4ebcc8547b Variant::instantiate
hash vh1:2adedf719369b5cb6f0f6c9d47040ec4c9c2d8f95c434b41377aceb3824149a5 variants_of
hash vh1:595ed59695dfc08e91a0791faa56affb05c738089104e4e511f38f0f3271ed2f constructor_schemes
hash vh1:671402189d8f038aab7e6c55da72e17d720415367dc11ac37a615a008c2c129e variant_of
hash vh1:2541e4324b4ccad3a88f8b72e2c039a0ad32c7bb19644b8572b5fac044debdfd record_of
hash vh1:b1ea3d8a6bf0aafd0dc21ecc80061dbc66f042af8fe99e0e1dd7c612453a1528 declares_constructor
