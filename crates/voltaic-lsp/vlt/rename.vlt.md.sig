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
hash vh1:af5f5bc1a27f2285a58f51a9dbae363f99203cd51019997abc52051344d195af uses_at
hash vh1:247a37ef33d4df6f31900b8e18383ab8d930479866954b712293d999c30e0971 binder_of
hash vh1:959655d7fda0adc3b262cd8a82533eea1bcc90ea2d76b6c6c43429825753a763 references
hash vh1:037499db728096c12b96d37b043ab9c7f2c10d76c7bceb1c2055a9711b2f4726 rename
hash vh1:424658ca522495dbaf7c9e4d358d194c8d7107ceb03c9d1289e145718d18f791 Renaming
hash vh1:822f21867adeb696f98afbeaf3b1fc86a84694eaf77562ae844a69f403b49615 renaming_at
hash vh1:4bc2aa2cfac6a198ebb3aec31ec698fc9a3b61204f3408f3c39dc1e4fe4a6881 refusal
hash vh1:462dec1987f8b2603cf90f284b3e819c2774c8d7b1cd5b12d1db23d6b6a21d70 refused
hash vh1:191912739668a856969cefea8a44452f1939458e919d3413d1c75eb252e3b2cd REQUEST_FAILED
hash vh1:adcd3bdff79af497a20969f1ed889d7e0585f94e3800cce8a66480c3206d8e46 answered
