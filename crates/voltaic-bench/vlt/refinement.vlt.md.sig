# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:31bb9ec1f4116ad83e81ea03b71cdbddd4b2f0f39dae7384f763793323ca56c8 EDIT_FROM
hash vh1:8ab21e0907b0fe327a86301b4cae4b83a52ecd3b1528e7e5e6b2d7e340341441 EDIT_TO
hash vh1:3a5855efca8de245726e6f7bab6e5e5bd688981ca589de56998b13b0aafae6c5 Refinements
hash vh1:2be8fefac4858bc9768b72f2d8856bf8e5f337a0c4802729b13586c383333bc9 refinements
hash vh1:4c910300e5cd30b42e168044d31942d9119345e9e187c576206bb01570a5a759 hit_rate
