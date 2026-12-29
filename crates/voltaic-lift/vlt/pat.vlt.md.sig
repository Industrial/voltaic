# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_pat : &syn::Pat -> Result<String, String> ! fail String + diverge @ pat shared
pats : Vec<&syn::Pat> -> Result<Vec<String>, String> ! fail String + diverge @ items shared
member : &syn::Member -> Result<String, String> ! fail String @ m shared
hash vh1:e18a860ff83047d92858eeed0f489c407061a5c4411b39e04ec9e7409ba0094a lift_pat
hash vh1:1b1cfd52dc06d32a286af37d7f9a1b440a42b9b736067a1c5f1837994f2ef868 member
