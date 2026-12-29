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
hash vh1:ab82eb18d3ebfa799854d4a753044d0cc94364eeb2994fd6420a96e8f34e8005 refinements
hash vh1:9bd1b0a9e9ba35693e53d31a86d7b0446f0af412c666e4431fb1402d16244523 hit_rate
