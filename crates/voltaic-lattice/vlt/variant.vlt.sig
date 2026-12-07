# voltaic 2 signature sidecar — generated, do not edit
variants_of : &Program -> Vec<Variant> @ program shared
variant_of : &[Variant] -> &str -> usize -> Option<Variant> ! none @ variants shared, path shared, count shared
declares_constructor : &Program -> &str -> bool @ program shared, name shared
Variant.name field
Variant.owner field
Variant.generics field
Variant.fields field
