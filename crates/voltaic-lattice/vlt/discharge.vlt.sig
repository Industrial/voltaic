# voltaic 2 signature sidecar — generated, do not edit
removes : &Effect -> Discharge -> bool @ effect shared, self shared
applied : &Row -> Discharge -> Row ! mut found @ subject shared, self shared
lowering : &Row -> &Row -> Discharge -> Option<Lowering> ! none @ subject shared, fallback shared, self shared
Discharge.removes method
Discharge.applied method
Discharge.lowering method
