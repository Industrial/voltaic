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
respelled : &str -> &str -> &Path -> String ! mut out @ text shared, generated shared, path shared
no_sidecar : &Path -> &str -> Result<String, String> ! fail String @ __vlt_a0 shared, __vlt_a1 shared
POST_PASS : &[&str]
hash vh1:be1f8c727743f2cd2360e267757be7d113c35e1339fffe0cd5646f325da033f4 build
hash vh1:ceebd1a5e4c7bd67aff04d6c8fdf575701a4a9ee73680717f270ccac90e515e5 tokens
hash vh1:68bb3d9376024dee6fcf1a64ef666ceca7e7c6bc0b13f1684128fb399b4b376b is_constructor_import
hash vh1:d7b4da90a10a3b369d0a9e93d72d07435b8164873763006e23914313795fa995 compare
hash vh1:c45c4c6fc48cb1c4ae9aa423bafc6f1fc8687190fa0868277764a0a04c08457d refine
hash vh1:9009d8af35c57a7a694390c53b16ecc6fa021369e00c7f5c0910d0c52a02ec4e canonical
hash vh1:1b7545602b1dd6eaff6d1fd84bc29e236438f797fca64d8cdd948a68ca0b5da1 POST_PASS
hash vh1:bbe556996a5388bfa32d6b21e0241c8f01c3881eed80661caa53ab79eeafe7a5 respelled
