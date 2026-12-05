# voltaic 2 signature sidecar — generated, do not edit
lean_type : &str -> &Scope -> Result<String, String> ! fail String @ text shared, scope owned
referent : &str -> &Scope -> Result<String, String> ! fail String @ text owned, scope owned
owned : &str -> &Scope -> Result<String, String> ! fail String @ text owned, scope owned
product : &str -> &Scope -> Result<String, String> ! fail String @ inner shared, scope shared
sequence : &str -> &Scope -> Result<String, String> ! fail String @ inner shared, scope shared
generic : &str -> Option<&str> -> &Scope -> Result<String, String> ! fail String @ head shared, inside shared, scope shared
atom : &str -> &Scope -> Result<String, String> ! fail String @ text shared, scope shared
split_top : &str -> Vec<String> @ text shared
