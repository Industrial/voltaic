# voltaic interface 1.0 — generated, do not edit
edition 4.0
delegations : &DataDecl -> Vec<(String, String)> @ d shared
delegated : &DataDecl -> Vec<String> @ d shared
field_of : &DataDecl -> Option<String> ! none @ d shared
method_of : &str -> &str -> &str -> bool -> Option<(String, String)> ! none @ named shared, mine shared, theirs shared, canonical shared
emit_via : &mut Sink<'_> -> &DataDecl -> usize -> () @ out shared, d shared, indent shared
trait_path : &str -> String @ named shared
COMPARISONS : &[&str]
hash vh1:ebbc8aae49dad26db0d3692f449814691181ff45e7d800b46fd801836703342c COMPARISONS
hash vh1:cb38ec5df1f6547b3f36d637668d1cb93f6451388e30913eac63388640b914fa delegations
hash vh1:585223ce56961046fab681da30d00d2f0c98b03575594f1e084925b1a6aa30bc delegated
hash vh1:38eb7c28203d94f06bb6872d48bf2056e67246c87155af784751214a8fe6f7a2 emit_via
