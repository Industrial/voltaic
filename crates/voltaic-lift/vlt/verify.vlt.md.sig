# voltaic interface 1.0 — generated, do not edit
edition 4.0
build : &str -> &Path -> Result<String, usize> ! fail usize @ text shared, path shared
tokens : &syn::Item -> String @ item shared
is_constructor_import : &str -> bool @ text shared
compare : &syn::File -> &syn::File -> (Vec<usize>, usize) ! mut extra @ original shared, emitted shared
refine : &syn::Item -> &syn::File -> Vec<usize> @ item shared, emitted shared
same_fn : &syn::Item -> &syn::ItemFn -> bool @ __vlt_a0 shared, f shared
same_impl : &syn::Item -> &str -> bool @ __vlt_a0 shared, wanted shared
members : &syn::ItemImpl -> &syn::ItemImpl -> Vec<usize> @ original shared, emitted shared
member : &syn::ImplItem -> &syn::ImplItem -> Option<Vec<usize>> ! none @ left shared, right shared
statements : &syn::Signature -> &syn::Block -> &syn::Signature -> &syn::Block -> Vec<usize> @ a_sig shared, a shared, b_sig shared, b shared
canonical : &str -> &str -> &Path -> Option<String> ! none @ text shared, generated shared, path shared
respelled : &str -> &str -> &Path -> String ! mut out @ text shared, generated shared, path shared
no_sidecar : &Path -> &str -> Result<String, String> ! fail String @ __vlt_a0 shared, __vlt_a1 shared
POST_PASS : &[&str]
hash vh1:017661dbd4fd357681afe121bfffa4134618125773c4a7642ec28cf9dadfb452 build
hash vh1:ceebd1a5e4c7bd67aff04d6c8fdf575701a4a9ee73680717f270ccac90e515e5 tokens
hash vh1:68bb3d9376024dee6fcf1a64ef666ceca7e7c6bc0b13f1684128fb399b4b376b is_constructor_import
hash vh1:d7b4da90a10a3b369d0a9e93d72d07435b8164873763006e23914313795fa995 compare
hash vh1:f7b03d6f907c4784c36b017f47da233aa4d20d7a0346faa36e4f0a45b79bb8d8 refine
hash vh1:12600d903ef8ef44bb7ead83dacd6a55281776ffc43401dba2d73b571f101a0d canonical
hash vh1:1b7545602b1dd6eaff6d1fd84bc29e236438f797fca64d8cdd948a68ca0b5da1 POST_PASS
hash vh1:99478584c43fcf486ba9e71f6477a94223769084bae66bf85bc4f7097870fbdf respelled
