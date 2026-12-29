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
hash vh1:65e7d5c7054234a94a7b68d215e0be8ff770a719342bedddbef168549bbf57ad holes_in
hash vh1:89e7a794418c880a67856fdbe1148825127b58abf42bd377b3bc36e07eb49067 holes_in_at
hash vh1:06761a87d9cad9dae93e7a77a736c3d6e44819ad33f12684cc9c712d4e2450bd candidates
hash vh1:37a963171172fe7bac5190a38688917e37a72ed5cc4ec5e3619003c3b4d6e770 candidates_at
hash vh1:8b45a9d411d08f263e86d24fc519fe919aa396aa13dddab4fa0c9d0a2f979d84 actions
