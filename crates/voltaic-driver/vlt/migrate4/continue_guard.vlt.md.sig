# voltaic interface 1.0 — generated, do not edit
edition 4.0
continue_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut blank + mut cursor + mut depth + mut end + mut first + mut i + mut lines + mut pos + mut quoted + diverge @ _path shared, text shared
sites_left : &[String] -> &[String] -> Vec<Refusal> ! mut at + diverge @ held shared, lines shared
LEFT : &str
REBINDS : &str
last_site : &[String] -> usize -> Option<usize> ! none + mut at + diverge @ lines shared, before shared
names_continue : &str -> bool @ line shared
rewritten_site : &mut Vec<String> -> usize -> bool ! mut at + mut blank + mut depth + mut end + mut first + mut i + mut lines + mut pos + mut quoted + diverge @ lines owned, at owned
loop_body_indent : &[String] -> usize -> Option<usize> ! none + mut i + diverge @ lines shared, at shared
rest_of : &[String] -> usize -> usize -> (usize, usize) ! mut end + mut i + diverge @ lines shared, from owned, depth shared
guard_indent_of : &str -> usize @ line shared
deeper : &[String] -> usize -> Vec<String> @ lines shared, by shared
deepened : &String -> &str -> String @ line shared, pad shared
tail_site : &mut Vec<String> -> usize -> bool ! mut blank + mut lines + mut pos @ lines unique, at shared
in_tail : &[String] -> usize -> bool ! mut blank + mut pos @ lines shared, at shared
ends_its_block : &[String] -> usize -> bool ! mut blank @ lines shared, pos shared
opener_of : &[String] -> usize -> Option<usize> ! none @ lines shared, pos shared
guard_site : &mut Vec<String> -> usize -> bool ! mut at + mut depth + mut end + mut i + mut quoted + diverge @ lines shared, at shared
joined_guard : &[String] -> usize -> Option<String> ! none @ moved shared, base shared
shallower : &[String] -> usize -> Vec<String> @ lines shared, by shared
guard_binding : &str -> Option<(String, String)> ! none + mut depth + mut i + mut quoted + diverge @ line shared
top_level_equals : &str -> Option<usize> ! none + mut depth + mut i + mut quoted + diverge @ text shared
follows_ladder : &[String] -> usize -> usize -> bool ! mut i + diverge @ lines shared, at shared, depth shared
ends_in_unit : &[String] -> usize -> bool ! mut at + mut i + diverge @ lines shared, base shared
trailing_rows : &[String] -> usize -> usize -> Vec<usize> ! mut at + mut i + diverge @ lines shared, end shared, base shared
row_is_unit : &[String] -> bool ! mut at + mut i + diverge @ row shared
unit_value : &str -> bool @ value shared
balanced : &str -> bool @ text shared
tested : &str -> String @ value shared
opens_bracket : char -> bool @ c shared
closes_bracket : char -> bool @ c shared
ladder_site : &mut Vec<String> -> usize -> bool ! mut at + mut end + mut first + mut i + mut lines + diverge @ lines unique, at shared
merged_rows : &[String] -> &[Row] -> &str -> Vec<String> @ lines shared, rows shared, pad shared
flushed : &[String] -> &mut Vec<Row> -> &mut Vec<String> -> &str -> () @ lines shared, run shared, out shared, pad shared
skip_condition : &[String] -> &Row -> Option<String> ! none @ lines shared, row shared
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
hash vh1:444a23b25804886f91960a105a70ebd26f12c8770b48422900b13e3bc7478996 CONTINUE_GUARD
hash vh1:8b53027f16dedc9978e93ed3826a37006d318c17db783d1c3704adc1f605412b Row
