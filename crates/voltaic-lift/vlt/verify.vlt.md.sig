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
hash vh1:71d03790b570afa0dbdd9ea10d5a02dca50c4811f357339d8adf23b75342abc4 build
hash vh1:ceebd1a5e4c7bd67aff04d6c8fdf575701a4a9ee73680717f270ccac90e515e5 tokens
hash vh1:68bb3d9376024dee6fcf1a64ef666ceca7e7c6bc0b13f1684128fb399b4b376b is_constructor_import
hash vh1:d7b4da90a10a3b369d0a9e93d72d07435b8164873763006e23914313795fa995 compare
hash vh1:4e27b44f22f8ca7c6ed25c38372139471e5386ea7277d4abb9f60019f61aab7e refine
hash vh1:f4a659a949009803756f51c78ec3405797d486e7c8ceeb67a6a4789cffacebac canonical
hash vh1:46f1e7d44dc2c9c4f3fca18271a91b4c3c7da08e2956655ee3bc82c4b87063d7 POST_PASS
hash vh1:eb5f83f7e16ed7cd7c3af77103697f84c196b0600240f989be3a0ff471468763 respelled
