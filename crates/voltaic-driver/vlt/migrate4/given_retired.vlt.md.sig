# voltaic interface 1.0 — generated, do not edit
edition 4.0
given_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut depth + mut i + mut out + mut piece + mut prev + mut quoted + mut spine + diverge @ _path shared, text shared
manual : usize -> String -> Refusal @ at shared, reason shared
given_line : &[&str] -> usize -> Result<String, Refusal> ! fail Refusal + mut depth + mut i + mut out + mut piece + mut prev + mut quoted + mut spine + diverge @ lines shared, at shared
angle_close : &str -> usize -> usize ! mut depth + mut i + diverge @ line shared, open shared
split_given : &str -> Vec<String> ! mut depth + mut piece + mut prev @ list shared
clause_entry : &str -> &str -> usize -> Result<String, Refusal> ! fail Refusal + mut depth + mut i + mut piece + mut prev + diverge @ bound shared, var shared, at shared
paren_close : &str -> usize -> usize ! mut depth + mut i + diverge @ text shared, open shared
renamed : &str -> &[String] -> String ! mut out + mut quoted @ text shared, vars shared
renamed_one : &str -> &str -> &str -> String ! mut quoted @ text shared, from shared, to shared
flush_into : &mut String -> &mut String -> &str -> &str -> bool -> () @ out shared, word shared, from shared, to shared, quoted shared
body_names : &[&str] -> usize -> &[String] -> Option<String> ! none + mut i + mut quoted + diverge @ lines shared, at shared, vars shared
GIVEN : Rewrite
hash vh1:96742ff691aa934e9f8beab630ad13b185dc9f9b138e7e74935b1693d26a5af2 GIVEN
