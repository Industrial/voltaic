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
hash vh1:d2afe72fc7360463fdd0cf67fe8cc3d882189340eb98466917d38856f585e7e9 MULTI_LINE
hash vh1:0721a9b175e89c6a359edd0d87a22b8aeb85de3f8c5f58f3124587f3da386bcc IN_EXPRESSION
hash vh1:4262b39042ae2ba274ff319144d1b536d5fe73227a6884c4b964fd0ff20a5d7f CASE_ARMS
hash vh1:87ca890e3234ac43e94478964f59bd710debad7d73cfe30d2a160afc7d8eb365 CASE_ARM
hash vh1:de3429419bbc6848552142885651d5b51dbc84465ec69ef8795ee37e201473d4 CASE_LONE
hash vh1:976ada3145ce045b20d39b78113b0af62b017ce27d9cec4e5561080c0a8d9875 CASE_TYPED
hash vh1:0aa932a378324a91237e71613788d8a2050198240ac272e61b4519da92df035d value_ifs
hash vh1:fe8c38deb32bddded0fbfb296724a2470c07f89ef310c83f1410aef81936a265 case_ladders
hash vh1:5c85535fae9c4c57e184c8ca7c8a63850f1aeaf12aa7619abc7c1afd95fd9978 refusals
