# voltaic 2 signature sidecar — generated, do not edit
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
