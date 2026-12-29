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
hash vh1:ee2c5127d0281c28c686da0ab2b631f97b9909eedfc8b4eaa504be4080c39e0f segments_at
hash vh1:be335414170f366a0e1c07fa735f7cb6b2c73eb3e1ed64827b285d86cca271aa item_at
hash vh1:e546d910630cd6eea2fad220a337c3c6cfd68045a945a4c8ffa36cdffdcebd35 dotted_definition
hash vh1:4b53f51047d633519c3f4a8fc161f8f5035cb1a86e023e8ee475f1bd092f4338 dotted_hover
