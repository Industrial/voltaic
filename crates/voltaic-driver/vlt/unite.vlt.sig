# voltaic 2 signature sidecar — generated, do not edit
fallible_unions : &[ErrorUnion] -> &mut Declarations -> () @ unions shared, known shared
unite : &mut Program -> &[ErrorUnion] -> () @ program shared, unions shared
unsigned : &Item -> &str -> bool @ __vlt_a0 shared, name shared
variant : &(String, voltaic_lattice::Ty) -> voltaic_ast::Span -> ErrorVariant @ member shared, span owned
