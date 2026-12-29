# voltaic interface 1.0 — generated, do not edit
edition 4.0
arrow_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut depth + mut end + mut i + mut piece + mut ret + mut start + diverge @ _path shared, text shared
verbatim_spans : &str -> Vec<(usize, usize)> @ text shared
arrowed_line : &str -> String ! mut depth + mut end + mut i + mut piece + mut ret + diverge @ line shared
string_end : &[char] -> usize -> usize ! mut i + diverge @ chars shared, open shared
signature_like : &str -> bool @ line shared
boundary : &[char] -> usize -> bool @ chars shared, at shared
rust_type_at : &[char] -> usize -> Option<Found> ! none + mut depth + mut end + mut i + mut piece + mut ret + diverge @ chars shared, at owned
bracket_close : &[char] -> usize -> usize ! mut depth + mut i + diverge @ chars shared, open shared
result_end : &[char] -> usize -> usize ! mut depth + mut end + mut i + diverge @ chars owned, from owned
trimmed_end : &[char] -> usize -> usize -> usize ! mut end + diverge @ chars shared, from shared, at shared
top_level_split : &str -> char -> Vec<String> ! mut depth + mut piece @ text shared, separator shared
in_spine : &[char] -> usize -> usize -> bool ! mut depth + mut i + diverge @ chars shared, start shared, end shared
depth_at : &[char] -> usize -> i32 ! mut depth + mut i + diverge @ chars shared, upto shared
arrow_of : &Found -> bool -> String @ found shared, whole shared
ARROW_TYPE : Rewrite
Found.start field
Found.end field
Found.family field
Found.args field
Found.ret field
hash vh1:b58c36a2e7be5ef37448efc743d8bc267ff1c4a409fd4d382855c56a7eef84f2 ARROW_TYPE
