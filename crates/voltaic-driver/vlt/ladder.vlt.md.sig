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
hash vh1:e1b9a7d48e8bbac6d4ade67b6d298989ffe82accb2f64a0bdad9a92dc1cae1de MULTI_LINE
hash vh1:38c983a2803db097b4410f29f4b78cb3d8f0f9b654a8f3b754ddd5dc9c23f3b1 IN_EXPRESSION
hash vh1:71b75e78e1a0c6c4f5aec3dce778753329bdbaceb694f935e92f30d88107b3d0 CASE_ARMS
hash vh1:d41853ad29c132ed6bcc48c817eb13ef8628c72cf01a56c5b147fc403251e5d5 CASE_ARM
hash vh1:f7c3821bc6859ec4edb55cc202593f961df1873cbe84f16756929bc7435f1207 CASE_LONE
hash vh1:1f4b886b8a81686794375ab56dc3c96c1033e313bcde43af31c9efc179352494 CASE_TYPED
hash vh1:5f987e2644a9516724ea3fc2331e63949893ad1741d6e8680884ba50270c4498 value_ifs
hash vh1:81b1fe3b09d57a7868b63281646c6eee21698474de06f4c8ece95b35e3b2c12f case_ladders
hash vh1:ada2e11521ec81926e9d4f7810f0f531ca92beafacf65ffe823659f284954324 refusals
