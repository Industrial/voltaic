# voltaic interface 1.0 — generated, do not edit
edition 4.0
value_ifs : &str -> String ! mut at + mut closed + mut depth + mut end + mut i + mut j + mut k + diverge @ source shared
case_ladders : &str -> &mut Vec<(usize, String)> -> String ! mut a + mut arrow + mut at + mut depth + mut end + mut first + mut guard + mut head + mut i + mut j + mut k + mut shallow + diverge @ source shared, refused shared
refusals : &str -> Vec<(usize, String)> ! mut a + mut arrow + mut at + mut depth + mut end + mut first + mut guard + mut head + mut i + mut j + mut k + mut shallow + diverge @ source shared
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
ladder : &mut Vec<String> -> usize -> &(usize, String, String) -> &mut Vec<(usize, String)> -> () ! mut a + mut arrow + mut depth + mut end + mut first + mut guard + mut head + mut i + mut j + mut k + mut shallow + diverge @ lines shared, at shared, head shared, refused shared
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
hash vh1:836a35667c03fa8a237eae0fe90050d716f1d52d6846a1d4c04936c11a0dbb15 MULTI_LINE
hash vh1:0721a9b175e89c6a359edd0d87a22b8aeb85de3f8c5f58f3124587f3da386bcc IN_EXPRESSION
hash vh1:4262b39042ae2ba274ff319144d1b536d5fe73227a6884c4b964fd0ff20a5d7f CASE_ARMS
hash vh1:87ca890e3234ac43e94478964f59bd710debad7d73cfe30d2a160afc7d8eb365 CASE_ARM
hash vh1:de3429419bbc6848552142885651d5b51dbc84465ec69ef8795ee37e201473d4 CASE_LONE
hash vh1:976ada3145ce045b20d39b78113b0af62b017ce27d9cec4e5561080c0a8d9875 CASE_TYPED
hash vh1:d9386a133679692ca51fb16265f856eabb06e0db933e94340a2c61e7aa4b56c3 value_ifs
hash vh1:c2c1f9fda75b982093ebac8b8f319bbf1235d5ff05165b86798c5f484be1e0e5 case_ladders
hash vh1:cf80f839dad10b1cc544e413e4f67993d3e6f4fe96d3fd3848d82fd51e3ff273 refusals
