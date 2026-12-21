# voltaic 2 signature sidecar — generated, do not edit
lift_type : &syn::Type -> Result<String, String> ! fail String + diverge @ ty shared
type_path : &syn::Path -> Result<String, String> ! fail String + diverge @ path shared
atom : &str -> String @ text shared
