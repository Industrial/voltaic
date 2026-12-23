# voltaic 2 signature sidecar — generated, do not edit
refinements : &[(String, String)] -> &Path -> Result<Refinements, String> ! fail String + io + mut out @ corpus shared, cache shared
added : Queries -> Queries -> Queries @ left shared, right shared
hit_rate : Queries -> f64 @ queries shared
EDIT_FROM : &str
EDIT_TO : &str
Refinements.files field
Refinements.transpile field
Refinements.cold field
Refinements.warm field
Refinements.cold_queries field
Refinements.warm_queries field
Refinements.edited_queries field
