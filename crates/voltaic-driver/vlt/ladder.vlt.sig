# voltaic 2 signature sidecar — generated, do not edit
value_ifs : &str -> String ! mut at + mut closed + mut depth + mut end + mut i + mut j + mut k + diverge @ source shared
case_ladders : &str -> &mut Vec<(usize, String)> -> String ! none + mut a + mut arrow + mut at + mut depth + mut end + mut first + mut guard + mut head + mut i + mut j + mut k + mut shallow + diverge @ source shared, refused shared
refusals : &str -> Vec<(usize, String)> ! none + mut a + mut arrow + mut at + mut depth + mut end + mut first + mut guard + mut head + mut i + mut j + mut k + mut shallow + diverge @ source shared
if_refusals : &str -> Vec<(usize, String)> ! mut depth + mut i + mut k + diverge @ source shared
if_inside : &str -> usize -> bool ! mut depth + mut i + mut k + diverge @ line shared, ind shared
value_if_head : &str -> Option<(usize, String, String, String, bool)> ! none + mut depth + mut i + mut k + diverge @ line owned
assigns : &str -> bool @ text shared
lift : &mut Vec<String> -> usize -> &(usize, String, String, String, bool) -> () ! mut closed + mut depth + mut end + mut i + mut j + mut k + diverge @ lines shared, at shared, head shared
first_code : &[String] -> usize -> usize ! mut j + diverge @ lines shared, from shared
row_text : usize -> &str -> &str -> String @ width shared, condition shared, comment shared
else_row : &str -> Option<(String, bool, bool)> ! none + mut depth + mut i + mut k + diverge @ line shared
split_comment : &str -> (String, String, bool) ! mut depth + mut i + mut k + diverge @ text shared
case_head : &str -> Option<(usize, String, String)> ! none + mut depth + mut i + mut k + diverge @ line shared
ladder : &mut Vec<String> -> usize -> &(usize, String, String) -> &mut Vec<(usize, String)> -> () ! none + mut a + mut arrow + mut depth + mut end + mut first + mut guard + mut head + mut i + mut j + mut k + mut shallow + diverge @ lines shared, at shared, head shared, refused shared
after_rows : &[String] -> usize -> usize -> bool ! mut j + diverge @ lines shared, at shared, ind shared
next_filled : &[String] -> usize -> Option<&String> ! none @ region shared, from shared
arm_rows : &str -> &(String, Option<String>, String) -> usize -> Option<Vec<String>> ! none + mut depth + mut i + mut k + diverge @ scrutinee shared, parts shared, width shared
last_name : &str -> Option<String> ! none @ pattern shared
arm_parts : &str -> Option<(String, Option<String>, String)> ! none + mut arrow + mut depth + mut guard + mut head + mut i + mut k + diverge @ text shared
guard_bar : &str -> Option<usize> ! none + mut depth + mut i + mut k + diverge @ head shared
outside : &str -> Vec<(usize, i32)> ! mut depth + mut i + diverge @ text shared
top_at : &str -> &str -> Option<usize> ! none + mut depth + mut i + mut k + diverge @ text shared, needle shared
has_top : &str -> &[&str] -> bool @ text shared, needles shared
contains_outside : &str -> u8 -> bool ! mut depth + mut i + diverge @ text shared, wanted shared
starts_at : &str -> usize -> &str -> bool @ text shared, at shared, needle shared
word_at : &str -> &str -> Option<usize> ! none + mut i + diverge @ text shared, needle shared
is_word_byte : u8 -> bool @ byte shared
indent : &str -> usize @ line shared
dedent : &str -> usize -> String @ line shared, by shared
is_blank_or_comment : &str -> bool @ line shared
is_comment : &str -> bool @ line shared
note : &mut Vec<(usize, String)> -> usize -> &str -> () @ refused shared, at shared, reason shared
MULTI_LINE : &str
IN_EXPRESSION : &str
CASE_ARMS : &str
CASE_ARM : &str
CASE_LONE : &str
CASE_TYPED : &str
