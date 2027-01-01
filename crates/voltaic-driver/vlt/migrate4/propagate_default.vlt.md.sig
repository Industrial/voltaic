# voltaic interface 1.0 — generated, do not edit
edition 4.0
default_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
deleted : &Path -> &str -> Result<String, Refusal> ! fail Refusal @ path shared, text shared
attribute : &str -> bool @ line shared
gap_is_code : &Path -> &[&str] -> usize -> bool @ path shared, lines shared, at shared
without : &[&str] -> usize -> bool -> String @ lines shared, at shared, gap shared
unsupplied : &Path -> &str -> String ! mut all + mut depth + mut i + mut inside + mut now + mut offset + mut quoted + mut shift + diverge @ path shared, text shared
same : &Path -> &str -> &(String, String) -> bool @ path shared, text shared, was shared
spelled : &str -> usize -> bool -> String ! mut depth + mut i + diverge @ text shared, mark shared, whole shared
opening : &str -> Option<usize> ! none + mut depth + mut i + diverge @ head shared
questions : &str -> Vec<usize> ! mut i + mut inside + mut offset + mut quoted + diverge @ text shared
on_line : &str -> Vec<usize> ! mut i + mut inside + diverge @ line shared
operand_end : u8 -> bool @ b shared
ends_operand : &str -> bool @ rest shared
PROPAGATE_DEFAULT : Rewrite
hash vh1:d4fe5d9558a50035c3429411a8e33a47fe80d88a690eeaf755bc8193f555e4a5 PROPAGATE_DEFAULT
