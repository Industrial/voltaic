# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:657e52cc03f20811421b4f3dd0c8b5ee5ee33c53334bc73ce8d178ed78b0a1a9 Cursor
hash vh1:cdc21e36ae1359628c89e25d2e8c45326528c7ff7b9f110aebb9d4f603fff8f2 Cursor::column
hash vh1:8a91e43fbc29aa59194f20d245f3752fc0900e597ab829a14f2cfcc076351a3e Cursor::pos
hash vh1:2c7cebbee1ab3e2cccd1de32c48c4b870c1d0014a4a9ca1f15e38fce9876fdf8 Cursor::is_eof
hash vh1:449ddd3f9c379b9744ae80b398868587facee48dbaa0e8012e3c83ce41ff53fb Cursor::peek
hash vh1:53ba9b9b805719477075e9d6346e421ccd6adee8ab4140aab2aba513248d3b9d Cursor::peek_at
hash vh1:74d6d5a455f0e13ac6065f21365f3e738a695efe221279434d4e58bf3561308b Cursor::starts_with
hash vh1:65ef91248131c8b022d0ca5b3f314f17c56f5ddfb04355aa3f52f512d5f85126 Cursor::rest
hash vh1:41aae684559123b4f67536a8896fbcd358d46f075f812369d930abcb852fe822 Cursor::bump
hash vh1:9712a0b3a18b94109a78cc744480925dceda0b883bac5305fde1cf481908f110 Cursor::eat
hash vh1:979469115fac0180005ac84b5e905f33b53e962ff47634f88d99d94456866b66 Cursor::eat_while
hash vh1:94a3319d8f6373103dc364c153d5acc9838d7113ade718a1a458120c97fd2552 Cursor::eat_spaces
hash vh1:cfc4e0ee21fdf2106a6fe53c9501f529b696e815d474d0a8f5d11b66a45197d2 Cursor::slice
hash vh1:5590c2226ca2d99abd519e423488adac2215c710a16cbd3976603d4979ef865a Cursor::reset_to
hash vh1:178c7ec0726032ad431321a1b98884c640f10e26205107c1071dcd0eaae3a20e Cursor::mark
hash vh1:1d47857656543644e43f030727573c427cdbb3fab6a71a925e1b451375248608 Cursor::new
