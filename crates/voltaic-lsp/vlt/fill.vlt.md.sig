# voltaic interface 1.0 — generated, do not edit
edition 4.0
holes_in : &str -> Vec<Hole> ! mut at + mut end + diverge @ source shared
holes_in_at : &str -> &std::path::Path -> Vec<Hole> ! mut at + mut end + diverge @ source shared, path shared
query_of : &str -> &std::path::Path -> Option<Query> ! none @ source shared, path shared
holes_of : &str -> &Query -> Vec<Hole> ! mut at + mut end + diverge @ source shared, query shared
is_name_start : u8 -> bool @ b shared
is_name_byte : u8 -> bool @ b shared
candidates : &str -> usize -> Vec<Candidate> ! io + mut at + mut count + mut end + mut holes + mut rest + diverge @ source shared, offset shared
candidates_at : &str -> usize -> &std::path::Path -> Vec<Candidate> ! io + mut at + mut count + mut end + mut holes + mut rest + diverge @ source shared, offset shared, path shared
ranked : &Query -> &Hole -> Vec<Candidate> ! io + mut count + mut holes + mut rest + diverge @ query shared, hole shared
is_atom : &Named -> &Hole -> bool @ named shared, hole shared
nearest : &[Named] -> &str -> Option<String> ! none @ atoms shared, wanted shared
shortest : &[(String, Ty, Vec<String>)] -> Vec<(String, Ty, Vec<String>)> @ all shared
fits : Named -> &Hole -> &[Named] -> Option<Candidate> ! none + mut count + mut holes + mut rest + diverge @ named shared, hole owned, atoms owned
applied : &str -> &Ty -> usize -> usize -> &Hole -> &[Named] -> Option<Candidate> ! none + mut count + mut holes + mut rest + diverge @ name shared, body shared, tier owned, near owned, hole shared, atoms shared
arrow_parts : &Ty -> Option<(Ty, Ty)> ! none @ ty shared
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> ! io + mut at + mut count + mut end + mut holes + mut rest + diverge @ source owned, uri shared, within shared
BUDGET_MS : u128
OFFERED : usize
Candidate.text field
Candidate.tier field
Candidate.holes field
Candidate.near field
Hole.name field
Hole.span field
Hole.ty field
hash vh1:8533696c54caf3b2596c41e9e6dfdcc00013aa674934cc72a9dacb159dafca01 BUDGET_MS
hash vh1:77b0fbeb9f935a367c34828dbff7e94b3b504752d5017743e29a6779baa0a07e OFFERED
hash vh1:8d7a8574d26bec6c20b0bd1b06bb6fa9af27de35225c31879110006212521e91 Candidate
hash vh1:d0002b97804d038c571120c1897abb2347ff50d97351eb295819ad334b5c0007 Hole
hash vh1:bf4fccee8b6a48940d3d8860498a0f2649a04a2abe8baed29de53b2671626bc6 holes_in
hash vh1:1cc08f9c7668185b28a50a4b111b361a8daa015fc0fdebf70a4ad234b97ae3c9 holes_in_at
hash vh1:f566d856518a14970db735538acc20b85f50f0e92ffc016f5bf7bd9f98e6a8a0 candidates
hash vh1:a4b951080a48d7e8983d7483b18cc032ffd32e715ef4681325a800c23b81f5e2 candidates_at
hash vh1:e902aa1bb11def016734a1fec554794fef47d3faeeba8d1e344dc33870680d12 actions
