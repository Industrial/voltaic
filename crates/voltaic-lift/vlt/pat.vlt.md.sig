# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_pat : &syn::Pat -> Result<String, String> ! fail String + diverge @ pat shared
pats : Vec<&syn::Pat> -> Result<Vec<String>, String> ! fail String + diverge @ items shared
member : &syn::Member -> Result<String, String> ! fail String @ m shared
hash vh1:5440ef2e760d8f77f2fe211c02f6b5042ae48e61a4c1c9f229d579a1430f2150 lift_pat
hash vh1:1b1cfd52dc06d32a286af37d7f9a1b440a42b9b736067a1c5f1837994f2ef868 member
