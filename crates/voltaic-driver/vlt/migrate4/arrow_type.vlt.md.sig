# voltaic interface 1.0 — generated, do not edit
edition 4.0
arrow_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut depth + mut end + mut i + mut piece + mut ret + diverge @ _path shared, text shared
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
hash vh1:0e86054922b015c8ea8bd6db3ae21fd005e0efaf9f0c2c65818e9d38a3e2baaf ARROW_TYPE
