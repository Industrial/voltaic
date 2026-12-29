# voltaic interface 1.0 — generated, do not edit
edition 4.0
fallible_unions : &[ErrorUnion] -> &mut Declarations -> () @ unions shared, known shared
unite : &mut Program -> &[ErrorUnion] -> () @ program shared, unions shared
unsigned : &Item -> &str -> bool @ __vlt_a0 shared, name shared
variant : &(String, voltaic_lattice::Ty) -> voltaic_ast::Span -> ErrorVariant @ member shared, span owned
hash vh1:d7f5e919f0935d2eb3ab94f67cd8ad3de251eff07188c97668a148bf4e43ef4e fallible_unions
hash vh1:2bfdbecc86214b2e21aac156605367dc7b19266fb1afece2c6bfab7176e055f1 unite
