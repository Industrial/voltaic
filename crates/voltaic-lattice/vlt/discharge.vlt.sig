# voltaic 2 signature sidecar — generated, do not edit
removes : &Effect -> Discharge -> bool @ effect shared, it shared
applied : &Row -> Discharge -> Row ! mut found @ subject shared, it shared
lowering : &Row -> &Row -> Discharge -> Option<Lowering> ! none @ subject shared, fallback shared, it shared
Discharge.removes method
Discharge.applied method
Discharge.lowering method
