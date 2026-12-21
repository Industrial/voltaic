# voltaic 2 signature sidecar — generated, do not edit
holes_in : &str -> Vec<Hole> ! mut at + mut end + diverge @ source shared
holes_of : &str -> &Query -> Vec<Hole> ! mut at + mut end + diverge @ source shared, query shared
is_name_start : u8 -> bool @ b shared
is_name_byte : u8 -> bool @ b shared
candidates : &str -> usize -> Vec<Candidate> ! io + mut at + mut count + mut end + mut rest + diverge @ source shared, offset shared
ranked : &Query -> &Hole -> Vec<Candidate> ! io + mut at + mut count + mut rest + diverge @ query shared, hole shared
fits : Named -> &Hole -> Option<Candidate> ! none + mut at + mut count + mut rest + diverge @ named shared, hole shared
arrow_parts : &Ty -> Option<(Ty, Ty)> ! none @ ty shared
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> ! io + mut at + mut count + mut end + mut rest + diverge @ source owned, uri shared, within shared
BUDGET_MS : u128
OFFERED : usize
Candidate.text field
Candidate.tier field
Candidate.holes field
Candidate.near field
Hole.name field
Hole.span field
Hole.ty field
