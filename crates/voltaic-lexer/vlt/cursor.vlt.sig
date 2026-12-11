# voltaic 2 signature sidecar — generated, do not edit
column : Cursor -> usize @ it shared
pos : Cursor -> usize @ it shared
is_eof : Cursor -> bool @ it shared
peek : Cursor -> Option<char> ! none @ it shared
peek_at : usize -> Cursor -> Option<char> ! none @ n owned, it shared
starts_with : &str -> Cursor -> bool @ s owned, it shared
rest : Cursor -> &str @ it shared
bump : Cursor -> Option<char> ! none + mut it @ it unique
eat : &str -> Cursor -> bool ! none + mut it @ s shared, it unique
eat_while : (char -> bool ! e) -> Cursor -> Span ! none + mut it + e @ pred shared, it unique
eat_spaces : Cursor -> usize ! none + mut n + mut it @ it unique
slice : Span -> Cursor -> &str @ span shared, it shared
reset_to : usize -> Cursor -> () ! mut it @ at shared, it unique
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
