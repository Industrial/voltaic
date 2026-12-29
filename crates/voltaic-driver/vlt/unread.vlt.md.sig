# voltaic interface 1.0 — generated, do not edit
edition 4.0
unread_listing : &Program -> &Path -> &str -> Vec<String> ! io + mut located + mut paths + mut readable @ program shared, from shared, source shared
unread_site : &Expr -> &UnreadPlan -> () @ e shared, plan shared
unread_names : &Program -> &Path -> Vec<String> ! io + mut located + mut paths + mut readable @ program shared, from shared
line_of : &str -> usize -> usize @ source shared, at shared
UnreadPlan.names field
UnreadPlan.found field
hash vh1:2a44113a41c1bc19c471a02b9e47644f821298b8ff922df6262b39c11d7fb8e5 unread_listing
hash vh1:4c72ec83f3a4ca9c5d681a18173264cdfacaca06b91f548743047fd3ba4c6b48 unread_site
hash vh1:ba5e74545433b555731616b9d509367e9d201bedb3a5a33397305368aefe5548 UnreadPlan
