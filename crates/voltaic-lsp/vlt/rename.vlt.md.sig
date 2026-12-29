# voltaic 2 signature sidecar — generated, do not edit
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
