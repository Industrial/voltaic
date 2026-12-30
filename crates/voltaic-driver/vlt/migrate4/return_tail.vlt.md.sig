# voltaic interface 1.0 — generated, do not edit
edition 4.0
return_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut cursor + mut depth + mut end + mut first + mut i + mut last + mut lines + mut prior + mut quoted + mut up + diverge @ _path shared, text shared
left_for : &[String] -> &[String] -> usize -> Refusal ! mut depth + mut i + mut prior + mut quoted + mut up + diverge @ held shared, lines owned, at owned
REBINDS : &str
last_site : &[String] -> usize -> Option<usize> ! none + mut at + mut depth + mut i + mut quoted + mut up + diverge @ lines shared, before shared
remaining : &[String] -> Vec<usize> ! none + mut at + mut depth + mut i + mut quoted + mut up + diverge @ lines shared
site_of : &[String] -> usize -> Site ! none + mut depth + mut i + mut quoted + mut up + diverge @ lines shared, at shared
row_site : &str -> Site ! mut depth + mut i + mut quoted + diverge @ row shared
is_return : &str -> bool @ text shared
without_return : &str -> String @ text shared
returns_unit : &str -> bool @ text shared
row_body : &str -> Option<String> ! none + mut depth + mut i + mut quoted + diverge @ row shared
in_rust : &[String] -> usize -> bool ! none + mut i + mut up + diverge @ lines shared, at shared
indent_of : &str -> usize @ line shared
skipped : &str -> bool @ line shared
opener : &[String] -> usize -> Option<usize> ! none + mut i + diverge @ lines shared, at shared
following : &[String] -> usize -> Option<usize> ! none + mut i + diverge @ lines shared, at shared
is_row : &str -> bool @ line shared
sibling : &[String] -> usize -> usize -> bool @ lines shared, next shared, depth shared
last_in_block : &[String] -> usize -> bool ! mut i + mut prior + diverge @ lines shared, at shared
tail_block : &[String] -> Option<usize> -> bool ! mut i + mut prior + diverge @ lines shared, head shared
function_head : &str -> bool @ trimmed shared
member_block : &str -> bool @ trimmed shared
in_loop : &[String] -> usize -> bool ! none + mut i + mut up + diverge @ lines shared, at shared
rewritten_site : &mut Vec<String> -> usize -> bool ! mut at + mut depth + mut end + mut first + mut i + mut last + mut lines + mut prior + mut quoted + mut up + diverge @ lines owned, at owned
statement_return : &mut Vec<String> -> usize -> bool ! mut at + mut depth + mut end + mut first + mut i + mut last + mut lines + mut prior + mut quoted + diverge @ lines owned, at owned
row_return : &mut Vec<String> -> usize -> bool ! mut at + mut depth + mut end + mut first + mut i + mut last + mut lines + mut prior + mut quoted + diverge @ lines owned, at owned
dropped_in_place : &mut [String] -> usize -> bool ! mut depth + mut i + mut lines + mut quoted + diverge @ lines unique, at shared
returned_as_value : &str -> String ! mut depth + mut i + mut quoted + diverge @ line shared
rest_of : &[String] -> usize -> usize -> (usize, usize) ! mut end + mut i + diverge @ lines shared, from owned, depth shared
deeper : &[String] -> usize -> Vec<String> @ lines shared, by shared
deepened : &String -> &str -> String @ line shared, pad shared
unit_tailed : &mut Vec<String> -> usize -> () @ moved shared, depth shared
guard_site : &mut Vec<String> -> usize -> bool ! mut depth + mut end + mut i + mut prior + mut quoted + diverge @ lines shared, at shared
block_guard_site : &mut Vec<String> -> usize -> usize -> bool ! mut depth + mut end + mut i + mut lines + mut quoted + diverge @ lines unique, head shared, exit shared
block_guard_split : &str -> Option<(String, String)> ! none + mut depth + mut i + mut quoted + diverge @ line shared
guard_split : &str -> Option<(String, String, String)> ! none + mut depth + mut i + mut quoted + diverge @ line shared
plain_guard : &str -> &str -> bool @ pattern shared, fallback shared
after_a_ladder : &[String] -> usize -> bool ! mut i + diverge @ lines shared, at shared
top_level_equals : &str -> Option<usize> ! none + mut depth + mut i + mut quoted + diverge @ text shared
balanced : &str -> bool @ text shared
tested : &str -> String @ value shared
opens_bracket : char -> bool @ c shared
closes_bracket : char -> bool @ c shared
ladder_site : &mut Vec<String> -> usize -> bool ! mut at + mut depth + mut end + mut first + mut i + mut last + mut lines + mut quoted + diverge @ lines unique, head shared
ladder_rows : &[String] -> usize -> Vec<Arm> ! mut at + mut depth + mut first + mut i + mut last + mut quoted + diverge @ lines owned, head shared
last_statement : &[String] -> usize -> usize -> usize ! mut at + mut depth + mut i + mut last + mut quoted + diverge @ lines shared, head owned, end shared
body_end : &[String] -> usize -> usize -> usize ! mut at + diverge @ lines shared, head shared, end shared
next_code : &[String] -> usize -> usize ! mut at + diverge @ lines shared, from shared
exit_text : &str -> String ! mut depth + mut i + mut quoted + diverge @ line shared
ends_in_exit : &str -> bool ! mut depth + mut i + mut quoted + diverge @ line shared
catches_all : &str -> bool @ head shared
left_for_hand : &[String] -> usize -> Refusal ! mut depth + mut i + mut prior + mut quoted + mut up + diverge @ lines shared, at shared
class_of : &[String] -> usize -> &str ! none + mut depth + mut i + mut prior + mut quoted + mut up + diverge @ lines shared, at shared
chain_of_rows : &[String] -> usize -> bool ! none + mut depth + mut i + mut quoted + mut up + diverge @ lines shared, at shared
RETURN_TAIL : Rewrite
Arm.head field
Arm.last field
Arm.end field
hash vh1:68b7e8d6b5b1aad139cc093bbc1462a4024af3aba56284b7b7675edcca7fa690 RETURN_TAIL
hash vh1:ab3e1a0b8dcad1f33ede41f5918d9bddf336d80f0d35609e2d7368cd0ec57dc4 Arm
