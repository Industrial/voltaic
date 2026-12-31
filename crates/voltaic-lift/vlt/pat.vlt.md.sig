# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_pat : &syn::Pat -> Result<String, String> ! fail String + diverge @ pat shared
pats : Vec<&syn::Pat> -> Result<Vec<String>, String> ! fail String + diverge @ items shared
member : &syn::Member -> Result<String, String> ! fail String @ m shared
hash vh1:15973556cd62b6c12c951b2e7630a986ddb41804083647a79b78076303474706 lift_pat
hash vh1:1b1cfd52dc06d32a286af37d7f9a1b440a42b9b736067a1c5f1837994f2ef868 member
