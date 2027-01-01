# voltaic interface 1.0 — generated, do not edit
edition 4.0
uses_at : &str -> &Uri -> Position -> Option<Uses> ! none + io + mut depth + mut dotted + mut i + diverge @ source shared, uri shared, at shared
templates_of : &Program -> Vec<String> @ program shared
used_elsewhere : &Path -> &str -> Option<String> ! none + io @ path shared, name shared
importer_in : &Path -> &PathBuf -> &str -> Option<String> ! none + io @ dir shared, own shared, name shared
importer : &PathBuf -> &PathBuf -> &str -> Option<String> ! none + io @ source shared, own shared, name shared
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
hash vh1:ce3a7a0c7549e3903e3d872f189d58f96333636d08aa9255dd1417dc528ba50a GENERATED
hash vh1:8309314882c9b8f6383d803de47fd6a77d848a788aaebaf5d6720adcbbb09ee6 Uses
hash vh1:6143c1f7e4d9300a6b3631be6cabdad67734aec3e4a2af7f6266ee57bbb36af9 uses_at
hash vh1:247a37ef33d4df6f31900b8e18383ab8d930479866954b712293d999c30e0971 binder_of
hash vh1:669bd7d8a4717073981e720f65d00640470e48880289ef0f484801a05db11195 references
hash vh1:973a22490c3c75cd67e2350aaac8a1e22f15aa4577a9f37cdf5b2f01f97ed942 rename
hash vh1:424658ca522495dbaf7c9e4d358d194c8d7107ceb03c9d1289e145718d18f791 Renaming
hash vh1:c7aec2c0a848f648a43cf3801f7b41540c17e5df787790ac6e636b6c944388f9 renaming_at
hash vh1:ef6e4204326e7481ab884f39ef94ee6fdf73f1e5c33ce75fc390d1c19aa9f700 refusal
hash vh1:462dec1987f8b2603cf90f284b3e819c2774c8d7b1cd5b12d1db23d6b6a21d70 refused
hash vh1:e9d16be8761d0b52e4c775749cfda8272c18a5535f0e8f93a261cef932930b0c REQUEST_FAILED
hash vh1:2680b53d4821b3f33a0a74175a6c791286816f837239c7ea67b026e865c3895b answered
