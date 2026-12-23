# voltaic 2 signature sidecar — generated, do not edit
lift_pat : &syn::Pat -> Result<String, String> ! fail String + diverge @ pat shared
pats : Vec<&syn::Pat> -> Result<Vec<String>, String> ! fail String + diverge @ items shared
member : &syn::Member -> Result<String, String> ! fail String @ m shared
