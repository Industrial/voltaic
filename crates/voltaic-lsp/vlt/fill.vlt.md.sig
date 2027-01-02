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
hash vh1:1c9475d54c979077e9dc9f33c50fa2c7928155986b8e82b08af50b76505ba80a BUDGET_MS
hash vh1:694f15edd5b9fdbddb77f61aa7b7193c51913babb7367e9b9d84f008834b6f45 OFFERED
hash vh1:8d7a8574d26bec6c20b0bd1b06bb6fa9af27de35225c31879110006212521e91 Candidate
hash vh1:d0002b97804d038c571120c1897abb2347ff50d97351eb295819ad334b5c0007 Hole
hash vh1:832147f63e4dd12da44a91d398bbaebfdd6bebf86afc14227ef2eceb8422fbda holes_in
hash vh1:9b5b83144caead49fede6b3535624d054bd1a678e4dcaf8460deab8aa7ab4b23 holes_in_at
hash vh1:0e8a210df35ce572298caa312d10b94dcbe97d269ff8930d49031ecfe7051a5e candidates
hash vh1:3209ca65189ab8beaf00f05aa3ca217e5ad7a6170a2787861fa426b5ad8ea4b3 candidates_at
hash vh1:fa99afa2c1cc4524f12dd6f9c4046df163dcce24c6ad770710c950fa68a839be actions
