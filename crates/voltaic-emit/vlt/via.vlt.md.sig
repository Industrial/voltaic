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
hash vh1:49e983b985164fc8a5a0673630e2328c9c46f3f0000c4be020db8c7685d6a443 delegations
hash vh1:3a25713f06ec1bb1cc63315f232079ada451ccb93e91d9f430cc7eb25d0ddb2e delegated
hash vh1:aa5e0ef6d8333a433d3b2eb2367a162a0b637505c403a0a9cb3b679ed7da25c3 emit_via
