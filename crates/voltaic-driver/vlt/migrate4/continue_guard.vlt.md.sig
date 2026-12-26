# voltaic 2 signature sidecar — generated, do not edit
continue_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut cursor + mut depth + mut end + mut first + mut i + mut lines + mut quoted + diverge @ _path shared, text shared
last_site : &[String] -> usize -> Option<usize> ! none + mut at + diverge @ lines shared, before shared
names_continue : &str -> bool @ line shared
rewritten_site : &mut Vec<String> -> usize -> bool ! mut at + mut depth + mut end + mut first + mut i + mut lines + mut quoted + diverge @ lines owned, at owned
loop_body_indent : &[String] -> usize -> Option<usize> ! none + mut i + diverge @ lines shared, at shared
rest_of : &[String] -> usize -> usize -> (usize, usize) ! mut end + mut i + diverge @ lines shared, from owned, depth shared
guard_indent_of : &str -> usize @ line shared
deeper : &[String] -> usize -> Vec<String> @ lines shared, by shared
deepened : &String -> &str -> String @ line shared, pad shared
guard_site : &mut Vec<String> -> usize -> bool ! mut depth + mut end + mut i + mut quoted + diverge @ lines shared, at shared
guard_binding : &str -> Option<(String, String)> ! none + mut depth + mut i + mut quoted + diverge @ line shared
top_level_equals : &str -> Option<usize> ! none + mut depth + mut i + mut quoted + diverge @ text shared
balanced : &str -> bool @ text shared
tested : &str -> String @ value shared
opens_bracket : char -> bool @ c shared
closes_bracket : char -> bool @ c shared
ladder_site : &mut Vec<String> -> usize -> bool ! mut at + mut end + mut first + mut i + mut lines + diverge @ lines unique, at shared
row_of : &[String] -> usize -> Option<usize> ! none + mut i + diverge @ lines shared, at owned
ladder_rows : &[String] -> usize -> usize -> Vec<Row> ! mut at + mut end + mut first + mut i + diverge @ lines shared, head shared, depth shared
is_row : &str -> usize -> bool @ line shared, depth shared
next_code : &[String] -> usize -> usize ! mut at + diverge @ lines shared, from shared
ends_in_exit : &[String] -> &Row -> bool @ lines shared, row shared
catches_all : &str -> bool @ head shared
unit_for : &str -> String @ line shared
CONTINUE_GUARD : Rewrite
Row.head field
Row.last field
