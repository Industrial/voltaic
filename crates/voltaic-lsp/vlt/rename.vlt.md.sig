# voltaic interface 1.0 — generated, do not edit
edition 4.0
uses_at : &str -> &Uri -> Position -> Option<Uses> ! none + io + mut depth + mut dotted + mut i + diverge @ source shared, uri shared, at shared
templates_of : &Program -> Vec<String> @ program shared
used_elsewhere : &Path -> &str -> Option<String> ! none + io @ path shared, name shared
imports : &str -> &str -> bool @ text shared, name shared
unfollowed : &str -> &str -> &[Span] -> &[Span] -> Vec<Span> ! none + mut depth + mut dotted + mut i + diverge @ source shared, name shared, recorded shared, declared shared
is_text : &TokenKind -> bool @ __vlt_a0 shared
is_opaque : &TokenKind -> bool @ __vlt_a0 shared
mentions : &str -> &str -> bool @ text shared, name shared
mentioned_at : &str -> &str -> Vec<usize> @ text shared, name shared
in_hole : &str -> usize -> bool ! mut depth + mut i + diverge @ text shared, at shared
binder_of : &Query -> &str -> usize -> Option<voltaic_lattice::Local> ! none @ query shared, source shared, offset shared
heads : &Program -> &str -> &str -> Vec<Span> @ program shared, source shared, name shared
references : &str -> &Uri -> Position -> bool -> Vec<Location> ! io + mut depth + mut dotted + mut i + diverge @ source owned, uri shared, at shared, declaration shared
rename : &str -> &Uri -> Position -> &str -> Result<WorkspaceEdit, String> ! fail String + io + mut depth + mut dotted + mut i + diverge @ source owned, uri shared, at shared, wanted shared
refusal : &Uses -> &str -> Option<(Code, String)> ! none @ found shared, wanted shared
copies_meet : &str -> &str -> bool @ other shared, wanted shared
refused : Code -> &str -> String @ code shared, reason shared
is_word : &TokenKind -> bool @ __vlt_a0 shared
is_keyword : &TokenKind -> bool @ __vlt_a0 shared
ident_of : &TokenKind -> Option<&str> ! none @ __vlt_a0 shared
spelled : &str -> &Span -> &str -> bool @ source shared, span shared, name shared
answered : RequestId -> Result<WorkspaceEdit, String> -> Response @ id owned, result shared
GENERATED : &str
REQUEST_FAILED : i32
Uses.name field
Uses.declared field
Uses.used field
Uses.scope field
Uses.unseen field
Uses.templates field
Uses.elsewhere field
hash vh1:82c83d249b8a2ed66eafc203678354f39a539153995b208bf8210fd24a49adbc GENERATED
hash vh1:b862b8d600351fa12f4a104cc26a4dfafd8b52623653af0addd0a3753ccb5d1d Uses
hash vh1:f9bc7709f51be736b0bd9cd471dcbd501e4a70da51e185196033be4985f4cd44 uses_at
hash vh1:3bc14187eaee91bf132739780ae25144c0498391c5ee714a592cd69fe460ef58 binder_of
hash vh1:efed5580f91684c4c0410ed1293e14b6a1f6adf13f92c235e05dfd59bc662995 references
hash vh1:8bc54aeefaac5a58f0ddbd83a6d83a8803122d8853be99cdbf4dfca537dc0d98 rename
hash vh1:4d9ded12c78e665bd65069572d33e78e584af2c33b69a7016c677170f9160323 refusal
hash vh1:c3a52159906594ebc46d4736e1446a4ffea4bcf0c7a39d5beb8adaac244eb8cb refused
hash vh1:191912739668a856969cefea8a44452f1939458e919d3413d1c75eb252e3b2cd REQUEST_FAILED
hash vh1:497e89c52d8bd63dac650ac13e61f98611f1223199baf46043bf0a2033a9cf37 answered
