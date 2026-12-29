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
renaming_of : Uses -> Renaming @ found shared
renaming_at : &str -> &Path -> usize -> &str -> Result<Renaming, String> ! fail String + io + mut depth + mut dotted + mut i + diverge @ source shared, path shared, offset owned, wanted shared
refusal : &Uses -> &str -> Option<(Code, String)> ! none @ found shared, wanted shared
refusal_here : &Uses -> &str -> Option<(Code, String)> ! none @ found shared, wanted shared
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
Uses.defined field
Renaming.name field
Renaming.spans field
Renaming.elsewhere field
Renaming.defined field
hash vh1:82c83d249b8a2ed66eafc203678354f39a539153995b208bf8210fd24a49adbc GENERATED
hash vh1:8309314882c9b8f6383d803de47fd6a77d848a788aaebaf5d6720adcbbb09ee6 Uses
hash vh1:100082faab196c696050a1aa47ea028f3c69890d8ca13a43d3945ca6cbb8bfef uses_at
hash vh1:aeb63e4b671c44e09d3ce59c6bbc15e724ac873dc82c310514899cf5863aada1 binder_of
hash vh1:7d982eff120f5ce18b760df87cf49b28b2dd689fafe7dd6c780096d149ed7fda references
hash vh1:870e07a5d3ccea73e165008914cbce53946e5799b91021abbf27baaea9641df0 rename
hash vh1:424658ca522495dbaf7c9e4d358d194c8d7107ceb03c9d1289e145718d18f791 Renaming
hash vh1:e22f7db3a3ea02b3618cbd4ce5adbe7ab44d66eecdabe37c5f89dcfbffbfc3d8 renaming_at
hash vh1:7bd02040ac214dc15c77a3806ef0388680d28d577ab5378777fe7ee74f5dd1d2 refusal
hash vh1:462dec1987f8b2603cf90f284b3e819c2774c8d7b1cd5b12d1db23d6b6a21d70 refused
hash vh1:191912739668a856969cefea8a44452f1939458e919d3413d1c75eb252e3b2cd REQUEST_FAILED
hash vh1:adcd3bdff79af497a20969f1ed889d7e0585f94e3800cce8a66480c3206d8e46 answered
