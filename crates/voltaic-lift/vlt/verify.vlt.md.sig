# voltaic interface 1.0 — generated, do not edit
edition 4.0
build : &str -> &Path -> Result<String, usize> ! fail usize @ text shared, path shared
tokens : &syn::Item -> String @ item shared
is_constructor_import : &str -> bool @ text shared
compare : &syn::File -> &syn::File -> (Vec<usize>, usize) ! mut extra @ original shared, emitted shared
refine : &syn::Item -> &syn::File -> Vec<usize> @ item shared, emitted shared
members : &syn::ItemImpl -> &syn::ItemImpl -> Vec<usize> @ original shared, emitted shared
statements : &syn::Signature -> &syn::Block -> &syn::Signature -> &syn::Block -> Vec<usize> @ a_sig shared, a shared, b_sig shared, b shared
canonical : &str -> &str -> &Path -> Option<String> ! none @ text shared, generated shared, path shared
hash vh1:997d55b2eeba9bf22862adc308a1ae61f65a6d2feed4659fba9317ae7d86620c build
hash vh1:ceebd1a5e4c7bd67aff04d6c8fdf575701a4a9ee73680717f270ccac90e515e5 tokens
hash vh1:68bb3d9376024dee6fcf1a64ef666ceca7e7c6bc0b13f1684128fb399b4b376b is_constructor_import
hash vh1:e6f3d1fa89aec7947e2ac9c4c3811003c4b6e9900329f2d2874a003e1a7ffa07 compare
hash vh1:23aba214fe6c7deefc4aa8449b875a80bba0300ce6662c4decccd5412358f879 refine
hash vh1:9a3cede7f4f178376f1a589279f9e8d0b6f7a5a652c2ac1830d1a39d61740ddb canonical
