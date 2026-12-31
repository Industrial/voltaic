# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_pat : &syn::Pat -> Result<String, String> ! fail String + diverge @ pat shared
pats : Vec<&syn::Pat> -> Result<Vec<String>, String> ! fail String + diverge @ items shared
member : &syn::Member -> Result<String, String> ! fail String @ m shared
hash vh1:2d12e50fb36f192f512e694a6c808ddb34f3ab5d4ac78a3b8ba0a700033f0d4a lift_pat
hash vh1:1b1cfd52dc06d32a286af37d7f9a1b440a42b9b736067a1c5f1837994f2ef868 member
