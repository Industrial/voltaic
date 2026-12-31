# voltaic interface 1.0 — generated, do not edit
edition 4.0
segments_at : &str -> usize -> Option<(Vec<(String, (usize, usize))>, usize)> ! none + mut at + mut end + mut start + diverge @ source shared, offset shared
word_start : &str -> usize -> &str -> Option<usize> ! none + mut at + diverge @ source shared, offset shared, word shared
before_is_word : &str -> usize -> bool @ source shared, at shared
step_back : &str -> usize -> Option<(String, (usize, usize))> ! none @ source shared, start shared
step_on : &str -> usize -> Option<(String, (usize, usize))> ! none @ source shared, end shared
is_word : char -> bool @ c shared
item_at : &[Item] -> &[(String, (usize, usize))] -> usize -> Option<&Item> ! none + mut at + mut list + mut owner + diverge @ items shared, chain shared, index shared
owned_by : &Item -> &str -> &str -> bool @ __vlt_a0 shared, owner shared, name shared
dotted_definition : &[Item] -> &str -> usize -> Option<(usize, usize)> ! none + mut at + mut end + mut list + mut owner + mut start + diverge @ items shared, source shared, offset shared
dotted_hover : &[Item] -> &str -> usize -> Option<Hover> ! none + mut at + mut end + mut list + mut owner + mut start + diverge @ items shared, source owned, offset shared
hash vh1:0e004280079ee5078b905927b1a8131bb6c7dd9b4d8bd9742ad8a4d4445ee8a7 Chain
hash vh1:fbd032147c07e5794152b7ed6adb1e0a83a41f599a38c7833f4a9a7f8bf03a1f segments_at
hash vh1:011454a15e4dc54194d76d62638945a19e457ccbf81b21187634175e02dfb27d item_at
hash vh1:c6e7011b50ac50a8da031b4e7d765db8207007a58bd9ab6c8e342045d8843167 dotted_definition
hash vh1:2910d9827369c49b154930a582ae195e9d30f0d6a44c04a19f9b052c501d9890 dotted_hover
