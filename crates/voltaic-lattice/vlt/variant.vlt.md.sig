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
hash vh1:4076d00276bf47d3a218fd43a5079c3d696aa1ab69145c094cace83c4aefcd9d Variant::instantiate
hash vh1:a8f7c2e363d528ba1c5b3d09302dc4e63ee5e66b13b2c2fd129d0837949c11ec variants_of
hash vh1:c83f22706ff25c9f0fa6f7bd4269f917addab8f52801a0b298a0503978be12e9 constructor_schemes
hash vh1:13ccc67cdcf8764c0465953e76f89958c7a1d393223cfd1ad25ab704dd283e0d variant_of
hash vh1:ac6178e68a2d66e1c015ec762101e834236d57efdfbeef437f307053a9459526 record_of
hash vh1:b1ea3d8a6bf0aafd0dc21ecc80061dbc66f042af8fe99e0e1dd7c612453a1528 declares_constructor
