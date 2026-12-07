# voltaic 2 signature sidecar — generated, do not edit
transpile : &Path -> &str -> Result<String, Vec<Diagnostic>> ! fail Vec<Diagnostic> @ path owned, text owned
gate : &Path -> &str -> &str -> Gate ! mut i @ path shared, original shared, migrated shared
gate_recorded : &Path -> &str -> &str -> Gate ! mut i @ path shared, recorded owned, migrated shared
compare : &str -> &str -> Gate ! mut i @ before shared, after shared
first_difference : &str -> &str -> Option<(usize, String, String)> ! none + mut i @ before shared, after shared
passed : Gate -> bool @ self shared
original_unreadable : Gate -> bool @ self shared
explain : Gate -> String @ self shared
apply : &Path -> &str -> Result<Gate, String> ! fail String + io + mut i @ path shared, migrated shared
Gate.line field
Gate.was field
Gate.now field
Gate.side field
Gate.problems field
Gate.passed method
Gate.original_unreadable method
Gate.explain method
