# voltaic interface 1.0 — generated, do not edit
edition 4.0
unread_listing : &Program -> &Path -> &str -> Vec<String> ! io + mut located + mut paths + mut readable @ program shared, from shared, source shared
unread_site : &Expr -> &UnreadPlan -> () @ e shared, plan shared
unread_names : &Program -> &Path -> Vec<String> ! io + mut located + mut paths + mut readable @ program shared, from shared
line_of : &str -> usize -> usize @ source shared, at shared
UnreadPlan.names field
UnreadPlan.found field
hash vh1:83d9bbffa76297a0eae896e462983c6a61fa9c7226f4e5a9f0b0ac358d4e04d4 unread_listing
hash vh1:8519037e55055cb196321a60b2a246a4cecdd1c687d74b40fb491d4f16d38984 unread_site
hash vh1:ba5e74545433b555731616b9d509367e9d201bedb3a5a33397305368aefe5548 UnreadPlan
