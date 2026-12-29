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
hash vh1:52bc995f2b5826cb82108bc684dba5fc8fc057aceda28a90ad5fc12a1f1ac3c0 EDIT_FROM
hash vh1:8ef4505e83ebbdb020a7d4a119b4ba852700d8b54143322d4bcce909405d184b EDIT_TO
hash vh1:3a5855efca8de245726e6f7bab6e5e5bd688981ca589de56998b13b0aafae6c5 Refinements
hash vh1:3d744f9fe5ff013a7016ca698496485e3e7f5ef213f7b2afbe432b596b0c2d59 refinements
hash vh1:18b8a9cd11db6c7d8f481e3790cfb5c9d696c3b75abb4e1a3ab69a31fa83703b hit_rate
