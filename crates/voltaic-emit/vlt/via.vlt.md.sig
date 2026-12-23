# voltaic 2 signature sidecar — generated, do not edit
delegations : &DataDecl -> Vec<(String, String)> @ d shared
delegated : &DataDecl -> Vec<String> @ d shared
field_of : &DataDecl -> Option<String> ! none @ d shared
method_of : &str -> &str -> &str -> bool -> Option<(String, String)> ! none @ named shared, mine shared, theirs shared, canonical shared
emit_via : &mut Sink<'_> -> &DataDecl -> usize -> () @ out shared, d shared, indent shared
trait_path : &str -> String @ named shared
COMPARISONS : &[&str]
