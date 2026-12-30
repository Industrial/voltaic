# voltaic interface 1.0 — generated, do not edit
edition 4.0
newtype_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut first + diverge @ _path shared, text shared
indent_of : &str -> usize @ line shared
declares : &str -> &str -> Option<String> ! none @ line shared, word shared
visibility_of : &str -> String @ trimmed shared
newtype_line : &str -> usize -> Option<Result<Vec<String>, Refusal>> ! none @ line shared, at shared
errors_block : &[&str] -> usize -> usize -> &mut Vec<String> -> usize ! mut at + mut first + diverge @ lines shared, from shared, margin shared, out shared
error_row : &str -> String @ row shared
NEWTYPE : Rewrite
hash vh1:65ecc830c4e1f40421be039dfe6a9f6754e4fb1ac42874e786c259901a05228a NEWTYPE
