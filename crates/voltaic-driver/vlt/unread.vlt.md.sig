# voltaic 2 signature sidecar — generated, do not edit
unread_listing : &Program -> &Path -> &str -> Vec<String> ! io + mut located + mut paths + mut readable @ program shared, from shared, source shared
unread_site : &Expr -> &UnreadPlan -> () @ e shared, plan shared
unread_names : &Program -> &Path -> Vec<String> ! io + mut located + mut paths + mut readable @ program shared, from shared
line_of : &str -> usize -> usize @ source shared, at shared
UnreadPlan.names field
UnreadPlan.found field
