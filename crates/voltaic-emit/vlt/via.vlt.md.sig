# voltaic interface 1.0 — generated, do not edit
edition 4.0
delegations : &DataDecl -> Vec<(String, String)> @ d shared
delegated : &DataDecl -> Vec<String> @ d shared
field_of : &DataDecl -> Option<String> ! none @ d shared
method_of : &str -> &str -> &str -> bool -> Option<(String, String)> ! none @ named shared, mine shared, theirs shared, canonical shared
emit_via : &mut Sink<'_> -> &DataDecl -> usize -> () @ out shared, d shared, indent shared
trait_path : &str -> String @ named shared
COMPARISONS : &[&str]
hash vh1:f306272f11f2ff8173d84fb25b7359b7cbf7fd89f7045335b4b6d4eb4fb1467d COMPARISONS
hash vh1:e5c41149d55b680714cd49b1d2069bc928a1b49aa7fa7155ab184292609b246b delegations
hash vh1:2cf786485d8212007bb5d808b3f0192eb1a056fc55ad4db244871d5add7fdaf9 delegated
hash vh1:3776436fc04e5e3694dbb6c6fa7785d992be70c6afeb6af8a4e1061bd966964c emit_via
