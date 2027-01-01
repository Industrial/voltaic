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
hash vh1:955737b74991cbc5c5d62a67724fbfbc344e6196f1429ee307a3f8933e956aaa segments_at
hash vh1:700c230bb7227825789c7aa5bea140f98d0dfbdbda88e0c6d2188fdf39b8277b item_at
hash vh1:9037aec0b5b393b5e970ab166c6b8d0a7888210a61e9b54d8494ccc676ff86d0 dotted_definition
hash vh1:78fcace61260b68741de0b4636836d0856867ed5463f92c21806005a6cbc9448 dotted_hover
