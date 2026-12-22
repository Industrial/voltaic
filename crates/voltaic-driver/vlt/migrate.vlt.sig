# voltaic 2 signature sidecar — generated, do not edit
transpile : &Path -> &str -> Result<String, Vec<Diagnostic>> ! fail Vec<Diagnostic> @ path owned, text owned
passed : Gate -> bool @ it shared
original_unreadable : Gate -> bool @ it shared
explain : Gate -> String @ it shared
gate : &Path -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ path owned, original owned, migrated owned
gate_with : bool -> &Path -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ strict shared, path shared, original shared, migrated shared
gate_recorded : &Path -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ path owned, recorded owned, migrated owned
gate_recorded_with : bool -> &Path -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ strict shared, path shared, recorded shared, migrated shared
compare_with : bool -> &str -> &str -> Gate ! mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ strict shared, before owned, after owned
kept_lines : &str -> Vec<(usize, String)> @ text shared
surviving_difference : &str -> &str -> Option<(usize, String, String)> ! none + mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ before shared, after shared
normalised : &str -> String ! mut current + mut depth + mut escaped + mut quoted + diverge @ text shared
ends_in_move : &[char] -> bool @ rest shared
close_paren : &mut Vec<char> -> &mut Vec<usize> -> () @ rest shared, stack shared
use_paths : &str -> Vec<String> ! mut current + mut depth + diverge @ text shared
split_top : &str -> Vec<String> ! mut current + mut depth @ text shared
compare : &str -> &str -> Gate ! mut i + diverge @ before shared, after shared
first_difference : &str -> &str -> Option<(usize, String, String)> ! none + mut i + diverge @ before shared, after shared
apply : &Path -> &str -> Result<Gate, String> ! fail String + io + mut current + mut depth + mut escaped + mut i + mut quoted + diverge @ path shared, migrated shared
Gate.line field
Gate.was field
Gate.now field
Gate.side field
Gate.problems field
Gate.passed method
Gate.original_unreadable method
Gate.explain method
