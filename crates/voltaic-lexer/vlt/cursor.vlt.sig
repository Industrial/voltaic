# voltaic 2 signature sidecar — generated, do not edit
column : Cursor -> usize @ it shared
pos : Cursor -> usize @ it shared
is_eof : Cursor -> bool @ it shared
peek : Cursor -> Option<char> ! none @ it shared
peek_at : Cursor -> usize -> Option<char> ! none @ it shared, n owned
starts_with : Cursor -> &str -> bool ! diverge @ it shared, s owned
rest : Cursor -> &str @ it shared
bump : Cursor -> Option<char> ! none + mut it @ it unique
eat : Cursor -> &str -> bool ! none + mut it + diverge @ it unique, s shared
eat_while : Cursor -> (char -> bool ! e) -> Span ! none + mut it + diverge + e @ it unique, pred shared
eat_spaces : Cursor -> usize ! none + mut n + mut it + diverge @ it unique
slice : Cursor -> Span -> &str @ it shared, span shared
reset_to : Cursor -> usize -> () ! mut it @ it unique, at shared
mark : Cursor -> usize @ it shared
new : &str -> Cursor @ src owned
Cursor.src field
Cursor.pos field
Cursor.column method
Cursor.pos method
Cursor.is_eof method
Cursor.peek method
Cursor.peek_at method
Cursor.starts_with method
Cursor.rest method
Cursor.bump method
Cursor.eat method
Cursor.eat_while method
Cursor.eat_spaces method
Cursor.slice method
Cursor.reset_to method
Cursor.mark method
Cursor.new method
